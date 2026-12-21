import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/time/institution_today.dart';
import '../../../core/ui/app_back_button.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/format_date.dart';
import '../../../core/ui/format_number.dart';
import '../../../core/ui/format_percent.dart';
import '../../../core/ui/kpi_card.dart';
import '../../../core/ui/progress_bars.dart';
import '../../../core/ui/select_chip.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/data/institutions_repository.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../../progress/data/progress_repository.dart';
import '../data/roster_errors.dart';
import '../data/roster_repository.dart';
import 'baseline_sheet.dart';
import 'move_class_sheet.dart';
import 'schedule_card.dart';

/// Hizbs in a whole mushaf: the class averages are in hizbs of 60.
const _mushafHizbs = 60;

enum _ClassTab { students, sessions }

/// A class: its average memorization and 30-day attendance, then the students
/// ranked by progress or the sessions of the last 30 days.
class ClassPage extends ConsumerStatefulWidget {
  const ClassPage({super.key, required this.iid, required this.cid});

  final String iid;
  final String cid;

  @override
  ConsumerState<ClassPage> createState() => _ClassPageState();
}

class _ClassPageState extends ConsumerState<ClassPage> {
  _ClassTab _tab = _ClassTab.students;

  String get iid => widget.iid;
  String get cid => widget.cid;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final group = ref
        .watch(classesProvider(iid))
        .value
        ?.where((c) => c.id == cid)
        .firstOrNull;
    final roles = ref.watch(rolesForProvider(iid)).value ?? const <Role>{};
    // The same people the classes page offers «تسجيل حصة» to: staff.
    final mayRecord =
        roles.contains(Role.ADMIN) || roles.contains(Role.TEACHER);
    final students = ref.watch(classStudentsProvider(iid, cid));
    // Progress only ranks and decorates the roster: without it the roster stays.
    final entries =
        ref.watch(classOverviewProvider(iid, cid)).value ??
        const <OverviewEntry>[];
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(group?.name ?? l.classTitle),
        actions: [
          IconButton(
            key: const Key('newStudent'),
            tooltip: l.newStudent,
            icon: const Icon(Icons.person_add),
            onPressed: () => context.push('/i/$iid/classes/$cid/students/new'),
          ),
        ],
      ),
      floatingActionButton: mayRecord
          ? FloatingActionButton.extended(
              key: const Key('classRecord'),
              onPressed: () => context.push('/i/$iid/classes/$cid/record'),
              icon: const Icon(Icons.add),
              label: Text(l.recordSessionFab),
            )
          : null,
      body: students.when(
        loading: () => const SkeletonList(),
        error: (e, _) => LoadError(
          error: e,
          onRetry: () => ref.invalidate(classStudentsProvider(iid, cid)),
        ),
        data: (all) => ListView(
          padding: const EdgeInsets.only(
            top: AppSpace.sm,
            bottom: AppSize.fabClearance,
          ),
          children: [
            _Header(entries: entries),
            if (group != null)
              ScheduleCard(
                iid: iid,
                group: group,
                mayEdit: roles.contains(Role.ADMIN),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
              child: Wrap(
                spacing: AppSpace.sm,
                children: [
                  SelectChip(
                    key: const Key('classTab-students'),
                    label: l.classTabStudents,
                    selected: _tab == _ClassTab.students,
                    onSelected: () => setState(() => _tab = _ClassTab.students),
                  ),
                  SelectChip(
                    key: const Key('classTab-sessions'),
                    label: l.classTabSessions,
                    selected: _tab == _ClassTab.sessions,
                    onSelected: () => setState(() => _tab = _ClassTab.sessions),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            ...switch (_tab) {
              _ClassTab.students => _studentRows(l, all, entries),
              _ClassTab.sessions => [
                _Sessions(iid: iid, cid: cid, mayRecord: mayRecord),
              ],
            },
          ],
        ),
      ),
    );
  }

  /// Active students, best progress first (those without progress last, in
  /// roster order).
  List<Widget> _studentRows(
    AppLocalizations l,
    List<StudentResponse> all,
    List<OverviewEntry> entries,
  ) {
    final byId = {for (final e in entries) e.studentId: e};
    final items = all.where((s) => s.active).toList();
    if (items.isEmpty) {
      return [
        KeyedSubtree(
          key: const Key('studentsEmpty'),
          child: EmptyState(
            icon: Icons.person_add_alt,
            title: l.studentsEmpty,
            actionLabel: l.studentsEmptyAdd,
            actionKey: const Key('emptyNewStudent'),
            onAction: () => context.push('/i/$iid/classes/$cid/students/new'),
          ),
        ),
      ];
    }
    double rank(StudentResponse s) => byId[s.id]?.percent.toDouble() ?? -1;
    final ranked = items.indexed.toList()
      ..sort((a, b) {
        final c = rank(b.$2).compareTo(rank(a.$2));
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    return [
      for (final (_, s) in ranked)
        _StudentTile(iid: iid, cid: cid, student: s, entry: byId[s.id]),
    ];
  }
}

/// «متوسط الحفظ» and «الحضور (30 يومًا)».
class _Header extends StatelessWidget {
  const _Header({required this.entries});

  final List<OverviewEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final average = entries.isEmpty
        ? l.noValue
        : formatHizbCount(
            entries.fold<double>(
                  0,
                  (sum, e) => sum + e.percent.toDouble() * _mushafHizbs,
                ) /
                entries.length,
            l,
          );
    final present = entries.fold<int>(0, (sum, e) => sum + e.presentLast30);
    final counted = entries.fold<int>(
      0,
      (sum, e) => sum + e.presentLast30 + e.absentLast30,
    );
    final attendance = counted == 0
        ? l.noValue
        : formatPercent(present / counted, l, decimals: 0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        0,
        AppSpace.md,
        AppSpace.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: KpiCard(
              key: const Key('classAverage'),
              label: l.classAverageMemorized,
              value: average,
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: KpiCard(
              key: const Key('classAttendance'),
              label: l.classAttendance30,
              value: attendance,
            ),
          ),
        ],
      ),
    );
  }
}

/// The last 30 days' sessions, newest first: date · subject, «n حاضر».
class _Sessions extends ConsumerWidget {
  const _Sessions({
    required this.iid,
    required this.cid,
    required this.mayRecord,
  });

  final String iid;
  final String cid;

  /// Offers «تسجيل حصة» when there is no session yet.
  final bool mayRecord;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final sessions = ref.watch(classSessionsProvider(iid, cid));
    final names = ref.watch(subjectNamesProvider(iid)).value ?? const {};
    final today = ref.watch(institutionTodayProvider(iid)).value;
    return sessions.when(
      loading: () => const SkeletonList(itemCount: 3, shrinkWrap: true),
      error: (e, _) => SizedBox(
        height: AppSize.errorBlock,
        child: LoadError(
          error: e,
          onRetry: () => ref.invalidate(classSessionsProvider(iid, cid)),
        ),
      ),
      data: (list) {
        if (list.isEmpty) {
          return KeyedSubtree(
            key: const Key('classSessionsEmpty'),
            child: EmptyState(
              icon: Icons.event_note_outlined,
              title: l.classSessionsEmpty,
              actionLabel: mayRecord ? l.recordAction : null,
              actionKey: const Key('emptyRecord'),
              onAction: mayRecord
                  ? () => context.push('/i/$iid/classes/$cid/record')
                  : null,
            ),
          );
        }
        return Column(
          children: [
            for (final s in list)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: AppSpace.xs,
                ),
                child: AppListRow(
                  key: Key('session-${s.id}'),
                  title: l.classSessionLine(
                    today == null
                        ? isoDate(s.date.toDateTime())
                        : formatRelativeDate(s.date.toDateTime(), today, l),
                    names[s.subjectId] ?? '',
                  ),
                  trailing: StatusPill(
                    label: l.classSessionPresent(s.presentCount),
                    tone: PillTone.ok,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StudentTile extends ConsumerWidget {
  const _StudentTile({
    required this.iid,
    required this.cid,
    required this.student,
    required this.entry,
  });

  final String iid;
  final String cid;
  final StudentResponse student;

  /// The student's progress, when the overview has it.
  final OverviewEntry? entry;

  Future<void> _deactivate(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final fullName = '${student.firstName} ${student.lastName}';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deactivateTitle),
        content: Text(l.deactivateBody(fullName)),
        actions: [
          TextButton(
            key: const Key('deactivateNo'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('deactivateYes'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.deactivateYes),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref
          .read(rosterRepositoryProvider)
          .deactivateStudent(iid, student.id);
    } catch (e) {
      if (!context.mounted) return;
      final msg = mapRosterProblem(e, l).general ?? l.genericError;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fullName = '${student.firstName} ${student.lastName}';
    final e = entry;
    final followUp = e?.followUp != null;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.xs,
      ),
      child: AppListRow(
        key: Key('student-${student.id}'),
        dense: true,
        avatarText: fullName,
        title: fullName,
        onTap: () => context.push('/i/$iid/students/${student.id}'),
        subtitleWidget: e == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: AppSpace.xs),
                child: AppProgressBar(
                  value: e.percent.toDouble(),
                  color: followUp ? context.colors.warnStrong : context.colors.accent,
                ),
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (e != null)
              followUp
                  ? StatusPill(label: l.followUpPillOther, tone: PillTone.warn)
                  : Text(
                      formatHizb(e.percent.toDouble() * _mushafHizbs),
                      style: AppType.labelLarge.copyWith(
                        color: context.colors.ink,
                      ),
                    ),
            PopupMenuButton<String>(
              key: Key('studentMenu-${student.id}'),
              onSelected: (v) {
                switch (v) {
                  case 'edit':
                    context.push('/i/$iid/students/${student.id}/edit');
                  case 'move':
                    showMoveClassSheet(context, iid: iid, student: student);
                  case 'deactivate':
                    _deactivate(context, ref);
                  case 'baseline':
                    showBaselineSheet(context, iid: iid, student: student);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  key: Key('edit-${student.id}'),
                  child: Text(l.editStudent),
                ),
                PopupMenuItem(
                  value: 'move',
                  key: Key('move-${student.id}'),
                  child: Text(l.moveStudent),
                ),
                PopupMenuItem(
                  value: 'baseline',
                  key: Key('baseline-${student.id}'),
                  child: Text(l.setBaseline),
                ),
                PopupMenuItem(
                  value: 'deactivate',
                  key: Key('deactivate-${student.id}'),
                  child: Text(l.deactivateStudent),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
