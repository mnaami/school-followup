import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/format_date.dart';
import '../../../core/ui/format_number.dart';
import '../../../core/ui/kpi_card.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../data/home_repository.dart';
import 'admin_home.dart';
import 'follow_up_labels.dart';
import 'home_layout.dart';
import 'my_children_card.dart';

/// How many flagged students the home lists before «عرض الكل».
const homeFollowUpLimit = 5;

/// The teacher home: today's KPIs, my classes, who needs follow-up, plus the
/// admin card and the children card for users with those roles too.
class TeacherHomeView extends ConsumerWidget {
  const TeacherHomeView({super.key, required this.iid, required this.home});

  final String iid;
  final HomeResponse home;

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
    final auth = ref.watch(authControllerProvider).value;
    final me = auth is SignedIn ? auth.me : null;
    final hasChildren = (me?.childrenCount ?? 0) > 0;
    final teacher = home.teacher;
    final today = dayOf(home.today);
    final admin = home.admin;

    return RefreshIndicator(
      onRefresh: () => _refresh(ref, hasChildren),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, homeBottomPadding),
        children: [
          HomeHeader(
            overline: l.homeDateLine(weekdayName(today, l), today.day, monthName(today, l), home.institutionName),
            title: l.homeGreeting(me?.displayName ?? ''),
          ),
          const SizedBox(height: AppSpace.lg),
          if (teacher == null || teacher.classCount == 0)
            EmptyState(
              key: const Key('teacherNoClasses'),
              icon: Icons.menu_book_outlined,
              title: l.teacherNoClasses,
              message: l.teacherNoClassesHint,
            )
          else
            ..._teacherSections(context, l, teacher, today),
          if (admin != null) ...[
            homeSectionGap,
            AdminHomeView(iid: iid, admin: admin, compact: true, today: home.today),
          ],
          if (hasChildren) const _ChildrenCardSlot(),
        ],
      ),
    );
  }

  List<Widget> _teacherSections(BuildContext context, AppLocalizations l, TeacherHome t, DateTime today) {
    final rate = t.attendanceRate7d;
    final followUp = t.followUp.take(homeFollowUpLimit).toList();
    return [
      KpiGrid(
        cards: [
          KpiCard(
            label: l.homeKpiRecordedToday,
            value: l.countOf(t.recordedTodayCount, t.classCount),
            highlighted: true,
          ),
          attendanceKpi(l, rate, previous: t.attendanceRatePrevious7d, withDelta: true),
          KpiCard(label: l.homeKpiNewHizbMonth, value: formatHizb(t.newHizbThisMonth)),
          KpiCard(label: l.homeFollowUp, value: '${t.followUpCount}'),
        ],
      ),
      homeSectionGap,
      SectionHeader(title: l.homeMyClasses),
      for (final c in t.classes) ...[homeRowGap, _ClassRow(iid: iid, item: c, today: today)],
      if (followUp.isNotEmpty) ...[
        homeSectionGap,
        SectionHeader(
          title: l.homeFollowUp,
          actionLabel: t.followUpCount > homeFollowUpLimit ? l.seeAll : null,
          actionKey: const Key('followUpSeeAll'),
          onAction: () => context.push('/i/$iid/follow-up'),
        ),
        for (final f in followUp) ...[homeRowGap, FollowUpRow(iid: iid, item: f)],
      ],
    ];
  }
}

class _ClassRow extends StatelessWidget {
  const _ClassRow({required this.iid, required this.item, required this.today});

  final String iid;
  final HomeClassDto item;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final last = item.lastSessionDate;
    final (label, tone) = item.recordedToday
        ? (l.homeRecordedToday, PillTone.ok)
        : last == null
        ? (l.homeNoSessionsYet, PillTone.muted)
        : (l.homeNotRecordedToday, PillTone.warn);
    return AppListRow(
      key: Key('homeClass-${item.classId}'),
      title: item.name,
      subtitle: last == null
          ? l.homeClassStudents(item.studentCount)
          : l.homeClassLine(item.studentCount, formatRelativeDate(dayOf(last), today, l)),
      trailing: StatusPill(label: label, tone: tone),
      onTap: () => context.push('/i/$iid/classes/${item.classId}'),
    );
  }
}

/// A flagged student: name, the reason sentence and the reason pill.
class FollowUpRow extends StatelessWidget {
  const FollowUpRow({super.key, required this.iid, required this.item});

  final String iid;
  final FollowUpDto item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = '${item.firstName} ${item.lastName}';
    final pill = followUpPill(item.reason, l);
    return AppListRow(
      key: Key('followUp-${item.studentId}'),
      avatarText: name,
      title: name,
      subtitle: followUpSentence(item.reason, l),
      trailing: StatusPill(label: pill.label, tone: pill.tone),
      onTap: () => context.push('/i/$iid/students/${item.studentId}'),
    );
  }
}

/// The «أبنائي» card, fed by the parent home; nothing while it loads or fails.
class _ChildrenCardSlot extends ConsumerWidget {
  const _ChildrenCardSlot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Hidden while (re)loading, so a previous user's children never show.
    return ref
        .watch(parentHomeProvider)
        .when(
          skipLoadingOnRefresh: false,
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (home) => home.children.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: AppSpace.xl),
                  child: MyChildrenCard(children: home.children.toList()),
                ),
        );
  }
}
