import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/format_percent.dart';
import '../../../core/ui/kpi_card.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/time/institution_today.dart';
import '../data/home_repository.dart';
import 'home_layout.dart';
import 'my_children_card.dart';

/// The admin home: institution totals, classes without recent sessions and
/// pending invitations. [compact] is the summary card shown on the teacher
/// home of an admin who also teaches.
///
/// [institutionName] adds the header (full view only); [today] is the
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
  });

  final String iid;
  final AdminHome admin;
  final bool compact;
  final String? institutionName;
  final Date? today;

  List<Widget> _kpis(AppLocalizations l) => [
    KpiCard(label: l.adminKpiStudents, value: '${admin.studentCount}', highlighted: !compact),
    KpiCard(label: l.adminKpiClasses, value: '${admin.classCount}'),
    KpiCard(label: l.adminKpiSessionsWeek, value: '${admin.sessionsLast7Days}'),
    attendanceKpi(l, admin.attendanceRate7d),
  ];

  Future<void> _refresh(WidgetRef ref, bool hasChildren) async {
    ref.invalidate(staffHomeProvider(iid));
    if (hasChildren) ref.invalidate(parentHomeProvider);
    try {
      await ref.read(staffHomeProvider(iid).future);
    } catch (_) {
      // the home shows the error state itself
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    if (compact) return _compact(context, l);
    final now = ref.watch(clockProvider)().toLocal();
    final day = today == null ? DateTime(now.year, now.month, now.day) : dayOf(today!);
    final auth = ref.watch(authControllerProvider).value;
    final hasChildren = auth is SignedIn && auth.me.childrenCount > 0;
    return RefreshIndicator(
      onRefresh: () => _refresh(ref, hasChildren),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, homeBottomPadding),
        children: [
          if (institutionName != null) ...[
            HomeHeader(overline: l.adminRoleLine(institutionName!), title: l.adminOverviewTitle, showOutbox: true),
            const SizedBox(height: AppSpace.lg),
          ],
          KpiGrid(cards: _kpis(l)),
          if (admin.staleClasses.isNotEmpty) ...[
            homeSectionGap,
            SectionHeader(
              title: l.adminClassesSection,
              actionLabel: l.adminManage,
              onAction: () => context.go('/i/$iid/classes'),
            ),
            for (final c in admin.staleClasses) ...[homeRowGap, _StaleClassRow(iid: iid, item: c, today: day)],
          ],
          if (admin.pendingInvitations > 0) ...[
            homeSectionGap,
            SectionHeader(title: l.adminPendingTitle),
            homeRowGap,
            AppListRow(
              key: const Key('pendingInvitationsRow'),
              leading: const _MailAvatar(),
              title: l.adminPendingRow(admin.pendingInvitations),
              trailing: StatusPill(label: l.adminView, tone: PillTone.muted),
              onTap: () => context.go('/i/$iid/members'),
            ),
          ],
          if (hasChildren) const ChildrenCardSlot(),
        ],
      ),
    );
  }

  Widget _compact(BuildContext context, AppLocalizations l) {
    final rate = admin.attendanceRate7d;
    return Card(
      key: const Key('adminSummaryCard'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title: l.adminSummaryTitle),
            const SizedBox(height: AppSpace.sm),
            Wrap(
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
            // Rows only for something to act on: no «0» rows.
            if (admin.staleClasses.isNotEmpty) ...[
              const SizedBox(height: AppSpace.md),
              AppListRow(
                key: const Key('adminSummaryStale'),
                leading: const Icon(Icons.event_busy_outlined, color: AppColors.textSecondary),
                title: l.adminSummaryStale(admin.staleClasses.length),
                onTap: () => context.go('/i/$iid/classes'),
              ),
            ],
            if (admin.pendingInvitations > 0) ...[
              admin.staleClasses.isNotEmpty ? homeRowGap : const SizedBox(height: AppSpace.md),
              AppListRow(
                key: const Key('pendingInvitationsRow'),
                leading: const Icon(Icons.mail_outline, color: AppColors.textSecondary),
                title: l.adminSummaryPending(admin.pendingInvitations),
                onTap: () => context.go('/i/$iid/members'),
              ),
            ],
          ],
        ),
      ),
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
      title: item.name,
      trailing: StatusPill(label: label, tone: last == null ? PillTone.muted : PillTone.bad),
      onTap: () => context.push('/i/$iid/classes/${item.classId}'),
    );
  }
}

class _MailAvatar extends StatelessWidget {
  const _MailAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSize.avatar,
      height: AppSize.avatar,
      decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
      child: const Icon(Icons.mail_outline, size: AppSize.iconSm, color: AppColors.onPrimarySoft),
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
        Text(label, style: AppType.bodySmall.copyWith(color: AppColors.textSecondary)),
        Text(value, style: AppType.titleLarge.copyWith(color: AppColors.textPrimary)),
      ],
    );
  }
}
