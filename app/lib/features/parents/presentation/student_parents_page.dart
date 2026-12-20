import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/problem_mapper.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../../roster/data/roster_repository.dart' show isoDate;
import '../data/parent_links_repository.dart';
import 'add_parent_sheet.dart';
import '../../../core/ui/app_back_button.dart';

class StudentParentsPage extends ConsumerWidget {
  const StudentParentsPage({super.key, required this.iid, required this.sid});

  final String iid;
  final String sid;

  Future<void> _add(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await showModalBottomSheet<({AddParentResultStatusEnum status, String email})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddParentSheet(iid: iid, sid: sid),
    );
    if (result == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.status == AddParentResultStatusEnum.LINKED ? l.parentLinked : l.parentInvited(result.email),
        ),
      ),
    );
  }

  Future<bool> _confirm(
    BuildContext context, {
    String? title,
    required String body,
    required String no,
    required String yes,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: title == null ? null : Text(title),
        content: Text(body),
        actions: [
          TextButton(key: const Key('parentRemoveNo'), onPressed: () => Navigator.pop(ctx, false), child: Text(no)),
          FilledButton(key: const Key('parentRemoveYes'), onPressed: () => Navigator.pop(ctx, true), child: Text(yes)),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(mapProblem(e, l).general ?? l.genericError)));
    }
  }

  Future<void> _removeLinked(BuildContext context, WidgetRef ref, LinkedParentDto p) async {
    final l = AppLocalizations.of(context);
    final ok = await _confirm(
      context,
      title: l.parentRemoveTitle,
      body: l.parentRemoveBody(p.displayName),
      no: l.cancel,
      yes: l.parentRemoveYes,
    );
    if (!ok || !context.mounted) return;
    await _run(context, () => ref.read(parentLinksRepositoryProvider).removeLinked(iid, sid, p.userId));
  }

  Future<void> _cancelInvite(BuildContext context, WidgetRef ref, PendingParentDto p) async {
    final l = AppLocalizations.of(context);
    final ok = await _confirm(
      context,
      body: l.revokeConfirmTitle,
      no: l.revokeConfirmNo,
      yes: l.revokeConfirmYes,
    );
    if (!ok || !context.mounted) return;
    await _run(context, () => ref.read(parentLinksRepositoryProvider).cancelInvitation(iid, sid, p.invitationId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), title: Text(l.parentsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addParent'),
        onPressed: () => _add(context),
        icon: const Icon(Icons.person_add),
        label: Text(l.parentAddTitle),
      ),
      body: ref
          .watch(studentParentsProvider(iid, sid))
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => LoadError(error: e, onRetry: () => ref.invalidate(studentParentsProvider(iid, sid))),
            data: (data) {
              if (data.linked.isEmpty && data.pending.isEmpty) {
                return Center(child: Text(l.parentsEmpty));
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  for (final p in data.linked)
                    ListTile(
                      key: Key('parent-${p.userId}'),
                      title: Text(p.displayName),
                      subtitle: Text(p.email, textDirection: TextDirection.ltr),
                      leading: Chip(label: Text(relationLabel(l, p.relation.name))),
                      trailing: IconButton(
                        key: Key('removeParent-${p.userId}'),
                        tooltip: l.parentRemoveYes,
                        icon: const Icon(Icons.person_remove),
                        onPressed: () => _removeLinked(context, ref, p),
                      ),
                    ),
                  for (final p in data.pending)
                    ListTile(
                      key: Key('pending-${p.invitationId}'),
                      title: Text(p.email, textDirection: TextDirection.ltr),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.parentPending, style: TextStyle(color: theme.colorScheme.tertiary)),
                          Text(l.parentExpires(isoDate(p.expiresAt.toLocal()))),
                        ],
                      ),
                      leading: Chip(label: Text(relationLabel(l, p.relation.name))),
                      trailing: IconButton(
                        key: Key('cancelInvite-${p.invitationId}'),
                        tooltip: l.revokeInvitation,
                        icon: const Icon(Icons.close),
                        onPressed: () => _cancelInvite(context, ref, p),
                      ),
                    ),
                ],
              );
            },
          ),
    );
  }
}
