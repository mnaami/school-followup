import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/problem_mapper.dart';
import '../../../core/ui/submit_button.dart';
import '../../children/data/children_repository.dart' show myChildrenProvider;
import '../../home/data/home_repository.dart' show parentHomeProvider;
import '../../institutions/data/institutions_repository.dart' show institutionsProvider;
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_scaffold.dart';
import 'login_page.dart' show withFrom;

part 'accept_invitation_page.g.dart';

@riverpod
Future<InvitationPreview> invitationPreview(Ref ref, String token) async {
  final res = await ref.watch(apiClientProvider).getInvitationsApi().previewInvitation(token: token);
  return res.data!;
}

class AcceptInvitationPage extends ConsumerStatefulWidget {
  const AcceptInvitationPage({super.key, required this.token});

  final String token;

  @override
  ConsumerState<AcceptInvitationPage> createState() => _AcceptInvitationPageState();
}

class _AcceptInvitationPageState extends ConsumerState<AcceptInvitationPage> {
  bool _busy = false;
  String? _error;

  Future<void> _accept() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await ref.read(apiClientProvider).getInvitationsApi().acceptInvitation(token: widget.token);
      if (res.data!.kind == AcceptInvitationResultKindEnum.PARENT) {
        // A parent link: no membership, no institution to select. The new
        // child must show up in `me.childrenCount` and in the children list.
        ref
          ..invalidate(myChildrenProvider)
          ..invalidate(parentHomeProvider);
        await ref.read(authControllerProvider.notifier).refreshMe();
        if (mounted) context.go('/children');
        return;
      }
      final iid = res.data!.institutionId;
      // The new membership must appear in the cached list (and the roles),
      // and in `me.membershipCount`, which the router reads.
      await ref.read(authControllerProvider.notifier).refreshMe();
      ref.invalidate(institutionsProvider);
      await ref.read(currentInstitutionProvider.notifier).select(iid);
      if (mounted) context.go('/i/$iid/classes');
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = mapProblem(e, l, byStatus: {403: l.invitationEmailMismatch, 404: l.invitationInvalid}).general);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final preview = ref.watch(invitationPreviewProvider(widget.token));
    final signedIn = ref.watch(authControllerProvider).value is SignedIn;
    final back = '/invitations/${widget.token}';

    return AuthScaffold(
      title: l.invitationTitle,
      children: [
        preview.when(
          loading: () => const SkeletonList(itemCount: 2, shrinkWrap: true),
          error: (e, _) {
            final msg = mapProblem(e, l, byStatus: {404: l.invitationInvalid, 410: l.invitationInvalid}).general;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(msg ?? l.genericError, key: const Key('previewError')),
                TextButton(
                  onPressed: () => ref.invalidate(invitationPreviewProvider(widget.token)),
                  child: Text(l.retry),
                ),
              ],
            );
          },
          data: (p) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (p.kind == InvitationPreviewKindEnum.PARENT)
                Text(l.invitationParentFor(p.institutionName), style: AppType.barTitle.copyWith(color: context.colors.ink))
              else ...[
                Text(l.invitationFor(p.institutionName), style: AppType.barTitle.copyWith(color: context.colors.ink)),
                const SizedBox(height: AppSpace.sm),
                Text(l.invitationRoleLine(p.role == InvitationPreviewRoleEnum.ADMIN ? l.roleAdmin : l.roleTeacher)),
              ],
              const SizedBox(height: AppSpace.sm),
              Text(l.invitationEmailLine(p.email)),
              const SizedBox(height: AppSpace.xl),
              FormErrorText(_error),
              if (signedIn)
                SubmitButton(key: const Key('accept'), label: l.invitationAccept, loading: _busy, onPressed: _accept)
              else ...[
                FilledButton(
                  key: const Key('signIn'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSize.minTouch)),
                  onPressed: () => context.go(withFrom('/login', back)),
                  child: Text(l.invitationSignIn),
                ),
                const SizedBox(height: AppSpace.md),
                OutlinedButton(
                  key: const Key('register'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSize.minTouch)),
                  onPressed: () => context.go(withFrom('/register', back)),
                  child: Text(l.invitationRegister),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
