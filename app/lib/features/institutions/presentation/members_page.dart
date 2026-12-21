import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/page_width.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/problem_mapper.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/submit_button.dart';
import '../../../core/ui/tokens.dart';
import '../../../core/ui/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_scaffold.dart' show FormErrorText;
import '../data/institution_errors.dart';
import '../data/institutions_repository.dart';
import 'admin_gate.dart';
import 'institutions_page.dart' show RolePill, roleLabel;

class MembersPage extends ConsumerWidget {
  const MembersPage({super.key, required this.iid});

  final String iid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return AdminGate(
      iid: iid,
      title: l.membersTitle,
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(l.membersTitle)),
        body: PageWidth(child: ListView(
          padding: const EdgeInsets.all(AppSpace.lg),
          children: [
            SectionHeader(title: l.membersSection),
            _MembersList(iid: iid),
            const SizedBox(height: AppSpace.xl),
            SectionHeader(title: l.invitationsSection),
            _InvitationsList(iid: iid),
            const SizedBox(height: AppSpace.xl),
            SectionHeader(title: l.inviteTitle),
            _InviteForm(iid: iid),
          ],
        )),
      ),
    );
  }
}

class _MembersList extends ConsumerWidget {
  const _MembersList({required this.iid});

  final String iid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref
        .watch(membersProvider(iid))
        .when(
          loading: () => const SizedBox(
            height: AppSize.errorBlock,
            child: SkeletonList(itemCount: 2),
          ),
          // At least the block's height; taller when its text needs it.
          error: (e, _) => ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.errorBlock),
            child: LoadError(
              error: e,
              onRetry: () => ref.invalidate(membersProvider(iid)),
            ),
          ),
          data: (members) => members.isEmpty
              ? Text(
                  l.membersEmpty,
                  style: AppType.bodyMedium.copyWith(
                    color: context.colors.inkSoft,
                  ),
                )
              : Column(
                  children: [
                    for (final m in members)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.md),
                        child: AppListRow(
                          key: Key('member-${m.membershipId}'),
                          avatarText: m.displayName,
                          title: m.displayName,
                          subtitleWidget: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.bodySmall.copyWith(
                                  color: context.colors.inkSoft,
                                ),
                              ),
                              const SizedBox(height: AppSpace.xs),
                              Wrap(
                                spacing: AppSpace.sm,
                                runSpacing: AppSpace.xs,
                                children: [
                                  for (final r in m.roles) RolePill(r),
                                  StatusPill(
                                    label:
                                        m.status ==
                                            MemberResponseStatusEnum.ACTIVE
                                        ? l.statusActive
                                        : l.statusDisabled,
                                    tone:
                                        m.status ==
                                            MemberResponseStatusEnum.ACTIVE
                                        ? PillTone.ok
                                        : PillTone.bad,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          onTap: () => showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            showDragHandle: true,
                            builder: (_) => _MemberSheet(iid: iid, member: m),
                          ),
                        ),
                      ),
                  ],
                ),
        );
  }
}

class _MemberSheet extends ConsumerStatefulWidget {
  const _MemberSheet({required this.iid, required this.member});

  final String iid;
  final MemberResponse member;

  @override
  ConsumerState<_MemberSheet> createState() => _MemberSheetState();
}

class _MemberSheetState extends ConsumerState<_MemberSheet> {
  late final Set<Role> _roles = widget.member.roles.toSet();
  late bool _active = widget.member.status == MemberResponseStatusEnum.ACTIVE;
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(institutionsRepositoryProvider)
          .updateMember(
            widget.iid,
            widget.member.membershipId,
            MemberUpdateRequest(
              (b) => b
                ..roles.replace(_roles)
                ..status = _active
                    ? MemberUpdateRequestStatusEnum.ACTIVE
                    : MemberUpdateRequestStatusEnum.DISABLED,
            ),
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = mapInstitutionProblem(e, l).general);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final noRole = _roles.isEmpty;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.lg,
          0,
          AppSpace.lg,
          AppSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.member.displayName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              l.memberRolesLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            for (final r in [Role.ADMIN, Role.TEACHER])
              CheckboxListTile(
                key: Key('role-${r.name}'),
                value: _roles.contains(r),
                title: Text(roleLabel(l, r)),
                onChanged: (v) => setState(
                  () => v == true ? _roles.add(r) : _roles.remove(r),
                ),
              ),
            if (noRole)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.sm),
                child: Text(
                  l.memberNeedsRole,
                  style: AppType.bodyMedium.copyWith(color: context.colors.bad),
                ),
              ),
            SwitchListTile(
              key: const Key('memberActive'),
              value: _active,
              title: Text(l.memberActiveLabel),
              onChanged: (v) => setState(() => _active = v),
            ),
            const SizedBox(height: AppSpace.sm),
            FormErrorText(_error),
            SubmitButton(
              key: const Key('memberSave'),
              label: l.save,
              loading: _busy,
              onPressed: noRole ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _InvitationsList extends ConsumerWidget {
  const _InvitationsList({required this.iid});

  final String iid;

  Future<void> _revoke(
    BuildContext context,
    WidgetRef ref,
    InvitationResponse inv,
  ) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.revokeConfirmTitle),
        content: Text(l.revokeConfirmBody(inv.email)),
        actions: [
          TextButton(
            key: const Key('revokeNo'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.revokeConfirmNo),
          ),
          FilledButton(
            key: const Key('revokeYes'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.revokeConfirmYes),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(institutionsRepositoryProvider).revoke(iid, inv.id);
    } catch (e) {
      if (!context.mounted) return;
      final msg = mapInstitutionProblem(e, l).general ?? l.genericError;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref
        .watch(invitationsProvider(iid))
        .when(
          loading: () => const SizedBox(
            height: AppSize.errorBlock,
            child: SkeletonList(itemCount: 2),
          ),
          // At least the block's height; taller when its text needs it.
          error: (e, _) => ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.errorBlock),
            child: LoadError(
              error: e,
              onRetry: () => ref.invalidate(invitationsProvider(iid)),
            ),
          ),
          data: (items) => items.isEmpty
              ? Text(
                  l.invitationsEmpty,
                  style: AppType.bodyMedium.copyWith(
                    color: context.colors.inkSoft,
                  ),
                )
              : Column(
                  children: [
                    for (final inv in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.md),
                        child: AppListRow(
                          key: Key('invitation-${inv.id}'),
                          avatarText: inv.email,
                          title: inv.email,
                          subtitleWidget: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Padding(
                              padding: const EdgeInsets.only(top: AppSpace.xs),
                              child: RolePill(
                                inv.role == InvitationResponseRoleEnum.ADMIN
                                    ? Role.ADMIN
                                    : Role.TEACHER,
                              ),
                            ),
                          ),
                          trailing: IconButton(
                            key: Key('revoke-${inv.id}'),
                            tooltip: l.revokeInvitation,
                            icon: const Icon(Icons.close),
                            onPressed: () => _revoke(context, ref, inv),
                          ),
                        ),
                      ),
                  ],
                ),
        );
  }
}

class _InviteForm extends ConsumerStatefulWidget {
  const _InviteForm({required this.iid});

  final String iid;

  @override
  ConsumerState<_InviteForm> createState() => _InviteFormState();
}

class _InviteFormState extends ConsumerState<_InviteForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  var _role = InviteRequestRoleEnum.TEACHER;
  bool _busy = false;
  FormErrors _errors = const FormErrors();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _errors = const FormErrors();
    });
    try {
      await ref
          .read(institutionsRepositoryProvider)
          .invite(
            widget.iid,
            InviteRequest(
              (b) => b
                ..email = _email.text.trim()
                ..role = _role,
            ),
          );
      if (!mounted) return;
      _email.clear();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.inviteSent)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _errors = mapInstitutionProblem(e, l));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: AppRadius.cardAll,
        border: Border.fromBorderSide(context.colors.cardSide),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('inviteEmail'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: l.emailLabel,
                errorText: _errors.fields['email'],
              ),
              validator: (v) => validateEmail(l, v),
            ),
            const SizedBox(height: AppSpace.lg),
            DropdownButtonFormField<InviteRequestRoleEnum>(
              key: const Key('inviteRole'),
              initialValue: _role,
              decoration: InputDecoration(labelText: l.inviteRoleLabel),
              items: [
                DropdownMenuItem(
                  value: InviteRequestRoleEnum.TEACHER,
                  child: Text(l.roleTeacher),
                ),
                DropdownMenuItem(
                  value: InviteRequestRoleEnum.ADMIN,
                  child: Text(l.roleAdmin),
                ),
              ],
              onChanged: (v) => setState(() => _role = v ?? _role),
            ),
            const SizedBox(height: AppSpace.lg),
            FormErrorText(_errors.general),
            SubmitButton(
              key: const Key('inviteSend'),
              label: l.inviteSend,
              loading: _busy,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
