import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/time/institution_today.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/format_percent.dart';
import '../../../core/ui/grouped_card.dart';
import '../../../core/ui/kpi_card.dart';
import '../../../core/ui/quick_action.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/tokens.dart';
import '../../../core/ui/topic_disc.dart';
import '../../../l10n/app_localizations.dart';
import '../../roster/presentation/classes_page.dart' show showNewClassDialog;
import '../data/home_repository.dart';
import 'home_actions.dart';
import 'home_layout.dart';
import 'my_children_card.dart';

/// The admin home: the header with the students and the quick actions, the
/// other totals, classes without recent sessions and pending invitations.
/// [compact] is the summary card shown on the teacher home of an admin who
/// also teaches.
///
/// [institutionName] is under the admin's name in the header; [today] is the
/// institution's date from the home response, used to count the days since a
/// stale class's last session (the clock's local date when absent).
class AdminHomeView extends ConsumerWidget {
  const AdminHomeView({
    super.key,
    required this.iid,
    required this.admin,
    this.compact = false,
    this.institutionName,
    this.today,
    this.unread = 0,
  });

  final String iid;
  final AdminHome admin;
  final bool compact;
  final String? institutionName;
  final Date? today;

  /// Unread notifications, on the header's bell.
  final int unread;

  Future<void> _refresh(WidgetRef ref, bool hasChildren) async {
    ref.invalidate(staffHomeProvider(iid));
    if (hasChildren) ref.invalidate(parentHomeProvider);
    try {
      await ref.read(staffHomeProvider(iid).future);
    } catch (_) {
      // the home shows the error state itself
    }
  }

  Future<void> _newClass(BuildContext context, WidgetRef ref) async {
    await showNewClassDialog(context, iid);
    // The counts and the stale classes may have changed.
    ref.invalidate(staffHomeProvider(iid));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    if (compact) return _compact(context, l);
    final now = ref.watch(clockProvider)().toLocal();
    final day = today == null ? DateTime(now.year, now.month, now.day) : dayOf(today!);
    final auth = ref.watch(authControllerProvider).value;
    final me = auth is SignedIn ? auth.me : null;
    final hasChildren = (me?.childrenCount ?? 0) > 0;
    return HomeScroll(
      onRefresh: () => _refresh(ref, hasChildren),
      header: StaffHomeHeader(
        iid: iid,
        name: me?.displayName ?? '',
        subtitle: institutionName == null ? '' : l.adminRoleLine(institutionName!),
        isAdmin: true,
        unread: unread,
        figure: '${admin.studentCount}',
        figureLabel: l.adminKpiStudents,
        actions: [
          QuickAction(
            key: HomeActionKeys.newClass,
            icon: Icons.add,
            label: l.newClass,
            onTap: () => _newClass(context, ref),
          ),
          QuickAction(
            key: HomeActionKeys.members,
            icon: Icons.group_outlined,
            label: l.tabMembers,
            // A tab of the shell: `go`, never `push`.
            onTap: () => context.go('/i/$iid/members'),
          ),
          QuickAction(
            key: HomeActionKeys.settings,
            icon: Icons.settings_outlined,
            label: l.settingsTitle,
            onTap: () => context.push('/i/$iid/settings'),
          ),
          QuickAction(
            key: HomeActionKeys.more,
            icon: Icons.more_horiz,
            label: l.tabMore,
            onTap: () => context.go('/more'),
          ),
        ],
      ),
      children: [
        homeHeaderGap,
        SectionHeader(title: l.adminOverviewTitle),
        KpiRow(
          key: const Key('homeFigures'),
          figures: [
            KpiFigure(label: l.adminKpiClasses, value: '${admin.classCount}'),
            KpiFigure(label: l.adminKpiSessionsWeek, value: '${admin.sessionsLast7Days}'),
            attendanceFigure(l, admin.attendanceRate7d),
          ],
        ),
        if (admin.staleClasses.isNotEmpty) ...[
          homeSectionGap,
          SectionHeader(
            title: l.adminClassesSection,
            actionLabel: l.adminManage,
            onAction: () => context.go('/i/$iid/classes'),
          ),
          GroupedCard(
            children: [for (final c in admin.staleClasses) _StaleClassRow(iid: iid, item: c, today: day)],
          ),
        ],
        if (admin.pendingInvitations > 0) ...[
          homeSectionGap,
          SectionHeader(title: l.adminPendingTitle),
          GroupedCard(
            children: [
              AppListRow(
                key: const Key('pendingInvitationsRow'),
                leading: const TopicDisc(Topic.neutral, Icons.mail_outline),
                title: l.adminPendingRow(admin.pendingInvitations),
                trailing: StatusPill(label: l.adminView, tone: PillTone.muted),
                onTap: () => context.go('/i/$iid/members'),
              ),
            ],
          ),
        ],
        if (hasChildren) const ChildrenCardSlot(),
      ],
    );
  }

  Widget _compact(BuildContext context, AppLocalizations l) {
    final rate = admin.attendanceRate7d;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l.adminSummaryTitle),
        GroupedCard(
          key: const Key('adminSummaryCard'),
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Wrap(
                spacing: AppSpace.lg,
                runSpacing: AppSpace.sm,
                children: [
                  _MiniStat(label: l.adminKpiStudents, value: '${admin.studentCount}'),
                  _MiniStat(label: l.adminKpiClasses, value: '${admin.classCount}'),
                  _MiniStat(label: l.adminKpiSessionsWeek, value: '${admin.sessionsLast7Days}'),
                  _MiniStat(
                    label: l.homeKpiAttendance7d,
                    value: rate == null ? l.noValue : formatPercent(rate.toDouble(), l, decimals: 0),
                  ),
                ],
              ),
            ),
            // Rows only for something to act on: no «0» rows.
            if (admin.staleClasses.isNotEmpty)
              AppListRow(
                key: const Key('adminSummaryStale'),
                leading: const TopicDisc(Topic.classes, Icons.event_busy_outlined),
                title: l.adminSummaryStale(admin.staleClasses.length),
                chevron: true,
                onTap: () => context.go('/i/$iid/classes'),
              ),
            if (admin.pendingInvitations > 0)
              AppListRow(
                key: const Key('pendingInvitationsRow'),
                leading: const TopicDisc(Topic.neutral, Icons.mail_outline),
                title: l.adminSummaryPending(admin.pendingInvitations),
                chevron: true,
                onTap: () => context.go('/i/$iid/members'),
              ),
          ],
        ),
      ],
    );
  }
}

class _StaleClassRow extends StatelessWidget {
  const _StaleClassRow({required this.iid, required this.item, required this.today});

  final String iid;
  final StaleClassDto item;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final last = item.lastSessionDate;
    final label = last == null
        ? l.homeNoSessionsYet
        : l.adminStaleDays(
            DateTime.utc(
              today.year,
              today.month,
              today.day,
            ).difference(DateTime.utc(last.year, last.month, last.day)).inDays,
          );
    return AppListRow(
      key: Key('staleClass-${item.classId}'),
      leading: const TopicDisc(Topic.classes, Icons.event_busy_outlined),
      title: item.name,
      trailing: StatusPill(label: label, tone: last == null ? PillTone.muted : PillTone.bad),
      onTap: () => context.push('/i/$iid/classes/${item.classId}'),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppType.small.copyWith(color: context.colors.inkSoft)),
        Text(value, style: AppType.barTitle.copyWith(color: context.colors.ink)),
      ],
    );
  }
}
