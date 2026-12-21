import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/format_date.dart';
import '../../../core/ui/format_number.dart';
import '../../../core/ui/format_slot.dart';
import '../../../core/ui/initial_avatar.dart';
import '../../../core/ui/kpi_card.dart';
import '../../../core/ui/quick_action.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/data/institutions_repository.dart';
import '../data/home_repository.dart';
import 'admin_home.dart';
import 'follow_up_labels.dart';
import 'home_actions.dart';
import 'home_layout.dart';
import 'my_children_card.dart';

/// How many flagged students the home lists before «عرض الكل».
const homeFollowUpLimit = 5;

/// The teacher home: the header with today's recordings and the quick
/// actions, the other figures, today's classes, who needs follow-up, plus the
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
    // Decided from what is loaded before this home shows: the home itself and
    // the roles the home kind was chosen from. Nothing pops in later.
    final roles = ref.watch(currentRolesProvider).value ?? const <Role>{};
    final teacher = home.teacher;
    final today = dayOf(home.today);
    final admin = home.admin;
    final classes = teacher?.classes.toList() ?? const <HomeClassDto>[];
    // The server lets teachers and admins add students; a teacher section
    // comes to teachers only.
    final mayAddStudents = teacher != null || roles.contains(Role.TEACHER) || roles.contains(Role.ADMIN);
    final isAdmin = admin != null || roles.contains(Role.ADMIN);
    // A server from before the class schedule sends no expected count: every class counts then.
    final expected = teacher == null ? null : teacher.expectedTodayCount ?? teacher.classCount;

    return HomeScroll(
      onRefresh: () => _refresh(ref, hasChildren),
      header: StaffHomeHeader(
        iid: iid,
        name: me?.displayName ?? '',
        subtitle: home.institutionName,
        isAdmin: isAdmin,
        unread: home.unreadNotifications,
        figure: expected == null
            ? null
            : expected == 0
            ? l.homeKpiNoClassesToday
            : l.countOf(teacher!.recordedTodayCount, expected),
        figureLabel: expected == null || expected == 0 ? null : l.homeKpiRecordedToday,
        actions: [
          if (classes.isNotEmpty)
            QuickAction(
              key: HomeActionKeys.record,
              icon: Icons.add,
              label: l.recordSessionFab,
              onTap: () => recordFromHome(context, iid, classes),
            ),
          if (classes.isNotEmpty && mayAddStudents)
            QuickAction(
              key: HomeActionKeys.newStudent,
              icon: Icons.person_add_alt_outlined,
              label: l.newStudent,
              onTap: () => newStudentFromHome(context, iid, classes),
            ),
          QuickAction(
            key: HomeActionKeys.followUp,
            icon: Icons.outlined_flag,
            label: l.homeActionFollowUp,
            onTap: () => context.push('/i/$iid/follow-up'),
          ),
          QuickAction(
            key: HomeActionKeys.more,
            icon: Icons.more_horiz,
            label: l.tabMore,
            // A tab of the shell: `go`, never `push`.
            onTap: () => context.go('/more'),
          ),
        ],
      ),
      children: [
        homeHeaderGap,
        if (teacher == null || teacher.classCount == 0) ...[
          SectionHeader(title: dayLine(today, l)),
          EmptyState(
            key: const Key('teacherNoClasses'),
            icon: Icons.menu_book_outlined,
            title: l.teacherNoClasses,
            message: l.teacherNoClassesHint,
          ),
        ] else
          ..._teacherSections(context, l, teacher, today),
        if (admin != null) ...[
          homeSectionGap,
          AdminHomeView(iid: iid, admin: admin, compact: true, today: home.today),
        ],
        if (hasChildren) const ChildrenCardSlot(),
      ],
    );
  }

  List<Widget> _teacherSections(BuildContext context, AppLocalizations l, TeacherHome t, DateTime today) {
    final followUp = t.followUp.take(homeFollowUpLimit).toList();
    return [
      KpiRow(
        key: const Key('homeFigures'),
        figures: [
          attendanceFigure(l, t.attendanceRate7d, previous: t.attendanceRatePrevious7d, withDelta: true),
          KpiFigure(label: l.homeKpiNewHizbMonth, value: formatHizb(t.newHizbThisMonth)),
          KpiFigure(label: l.homeFollowUp, value: '${t.followUpCount}'),
        ],
      ),
      homeSectionGap,
      // Also classes not held today: the date is the second line.
      SectionHeader(key: const Key('homeClassesHeader'), title: l.homeMyClasses, subtitle: dayLine(today, l)),
      for (final (i, c) in t.classes.indexed) ...[
        if (i > 0) homeRowGap,
        _ClassRow(iid: iid, item: c, today: today),
      ],
      if (followUp.isNotEmpty) ...[
        homeSectionGap,
        SectionHeader(
          title: l.homeFollowUp,
          actionLabel: t.followUpCount > homeFollowUpLimit ? l.seeAll : null,
          actionKey: const Key('followUpSeeAll'),
          onAction: () => context.push('/i/$iid/follow-up'),
        ),
        for (final (i, f) in followUp.indexed) ...[
          if (i > 0) homeRowGap,
          FollowUpRow(iid: iid, item: f),
        ],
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
    final today = this.today;
    final onToday = item.today.isNotEmpty;
    final next = item.next;
    // The count and the last session: what the row says without a slot line.
    final asBefore = last == null
        ? l.homeClassStudents(item.studentCount)
        : l.homeClassLine(item.studentCount, formatRelativeDate(dayOf(last), today, l));
    final String subtitle;
    if (onToday) {
      final line = occurrenceSummary(item.today.first, today, l);
      final more = item.today.length - 1;
      subtitle = more > 0 ? l.homeSlotMore(line, isolateLtr('+$more')) : line;
    } else if (!item.recordedToday && next != null) {
      subtitle = occurrenceSummary(next, today, l);
    } else {
      subtitle = asBefore;
    }
    // A class with a slot but none today says nothing until it is recorded.
    final hasSchedule = onToday || next != null;
    final (label, tone) = item.recordedToday
        ? (l.homeRecordedToday, PillTone.ok)
        : hasSchedule && !onToday
        ? (null, PillTone.muted)
        : last == null && !onToday
        ? (l.homeNoSessionsYet, PillTone.muted)
        : (l.homeNotRecordedToday, PillTone.warn);
    return AppListRow(
      key: Key('homeClass-${item.classId}'),
      leading: InitialAvatar(classInitial(item.name)),
      title: item.name,
      subtitle: subtitle,
      subtitleMaxLines: hasSchedule ? 2 : 1,
      trailing: label == null ? null : StatusPill(label: label, tone: tone),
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
