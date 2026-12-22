import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/grouped_card.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/ui/problem_mapper.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../../roster/data/roster_repository.dart' show isoDate;
import '../data/parent_links_repository.dart';
import 'add_parent_sheet.dart';

class StudentParentsPage extends ConsumerWidget {
  const StudentParentsPage({super.key, required this.iid, required this.sid});

  final String iid;
  final String sid;

  Future<void> _add(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result =
        await showModalBottomSheet<
          ({AddParentResultStatusEnum status, String email})
        >(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => AddParentSheet(iid: iid, sid: sid),
        );
    if (result == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.status == AddParentResultStatusEnum.LINKED
              ? l.parentLinked
              : l.parentInvited(result.email),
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
          TextButton(
            key: const Key('parentRemoveNo'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(no),
          ),
          FilledButton(
            key: const Key('parentRemoveYes'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(yes),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(mapProblem(e, l).general ?? l.genericError)),
      );
    }
  }

  Future<void> _removeLinked(
    BuildContext context,
    WidgetRef ref,
    LinkedParentDto p,
  ) async {
    final l = AppLocalizations.of(context);
    final ok = await _confirm(
      context,
      title: l.parentRemoveTitle,
      body: l.parentRemoveBody(p.displayName),
      no: l.cancel,
      yes: l.parentRemoveYes,
    );
    if (!ok || !context.mounted) return;
    await _run(
      context,
      () => ref
          .read(parentLinksRepositoryProvider)
          .removeLinked(iid, sid, p.userId),
    );
  }

  Future<void> _cancelInvite(
    BuildContext context,
    WidgetRef ref,
    PendingParentDto p,
  ) async {
    final l = AppLocalizations.of(context);
    final ok = await _confirm(
      context,
      body: l.revokeConfirmTitle,
      no: l.revokeConfirmNo,
      yes: l.revokeConfirmYes,
    );
    if (!ok || !context.mounted) return;
    await _run(
      context,
      () => ref
          .read(parentLinksRepositoryProvider)
          .cancelInvitation(iid, sid, p.invitationId),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final secondary = AppType.small.copyWith(
      color: context.colors.inkSoft,
    );
    return LargeTitlePage(
      title: l.parentsTitle,
      back: true,
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addParent'),
        onPressed: () => _add(context),
        icon: const Icon(Icons.person_add),
        label: Text(l.parentAddTitle),
      ),
      slivers: ref
          .watch(studentParentsProvider(iid, sid))
          .when(
            loading: () => const [SliverToBoxAdapter(child: SkeletonList(shrinkWrap: true))],
            error: (e, _) => [
              SliverFillRemaining(
                hasScrollBody: false,
                child: LoadError(
                  error: e,
                  onRetry: () => ref.invalidate(studentParentsProvider(iid, sid)),
                ),
              ),
            ],
            data: (data) {
              if (data.linked.isEmpty && data.pending.isEmpty) {
                return [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.family_restroom,
                      title: l.parentsEmpty,
                      actionLabel: l.parentAddTitle,
                      actionKey: const Key('emptyAddParent'),
                      onAction: () => _add(context),
                    ),
                  ),
                ];
              }
              return [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.lg,
                    0,
                    AppSpace.lg,
                    AppSize.fabClearance,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: GroupedCard(
                      children: [
                        for (final p in data.linked) ...[
                          AppListRow(
                            key: Key('parent-${p.userId}'),
                            avatarText: p.displayName,
                            title: p.displayName,
                            subtitleWidget: Padding(
                              padding: const EdgeInsets.only(top: AppSpace.xs),
                              child: Wrap(
                                spacing: AppSpace.sm,
                                runSpacing: AppSpace.xs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  StatusPill(
                                    label: relationLabel(l, p.relation.name),
                                    tone: PillTone.muted,
                                  ),
                                  Text(
                                    p.email,
                                    textDirection: TextDirection.ltr,
                                    style: secondary,
                                  ),
                                ],
                              ),
                            ),
                            trailing: IconButton(
                              key: Key('removeParent-${p.userId}'),
                              tooltip: l.parentRemoveYes,
                              icon: Icon(
                                Icons.person_remove,
                                color: context.colors.inkSoft,
                              ),
                              onPressed: () => _removeLinked(context, ref, p),
                            ),
                          ),
                        ],
                        for (final p in data.pending) ...[
                          AppListRow(
                            key: Key('pending-${p.invitationId}'),
                            leading: const _PendingAvatar(),
                            title: p.email,
                            subtitleWidget: Padding(
                              padding: const EdgeInsets.only(top: AppSpace.xs),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: AppSpace.sm,
                                    runSpacing: AppSpace.xs,
                                    children: [
                                      StatusPill(
                                        label: relationLabel(l, p.relation.name),
                                        tone: PillTone.muted,
                                      ),
                                      StatusPill(
                                        label: l.parentPending,
                                        tone: PillTone.warn,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpace.xs),
                                  Text(
                                    l.parentExpires(isoDate(p.expiresAt.toLocal())),
                                    style: secondary,
                                  ),
                                ],
                              ),
                            ),
                            trailing: IconButton(
                              key: Key('cancelInvite-${p.invitationId}'),
                              tooltip: l.revokeInvitation,
                              icon: Icon(
                                Icons.close,
                                color: context.colors.inkSoft,
                              ),
                              onPressed: () => _cancelInvite(context, ref, p),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
    );
  }
}

/// An invitation has no name yet: an envelope instead of initials.
class _PendingAvatar extends StatelessWidget {
  const _PendingAvatar();

  @override
  Widget build(BuildContext context) => Container(
    width: AppSize.avatar,
    height: AppSize.avatar,
    decoration: BoxDecoration(
      color: context.colors.warnSoft,
      shape: BoxShape.circle,
    ),
    child: Icon(
      Icons.mail_outline,
      size: AppSize.iconSm,
      color: context.colors.warn,
    ),
  );
}
