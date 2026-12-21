import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../core/ui/format_date.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../roster/data/roster_repository.dart' show isoDate;
import 'rating_pill.dart';

const historyPageSize = 100;

enum TimelineKind { newPart, revision, baseline }

enum TimelineAttendanceStatus { present, absent, late, excused }

/// One recited part, from the staff or the parent API. [privateNote] is
/// always null for parents (their DTO has no such field).
class TimelineEntry {
  const TimelineEntry({
    required this.id,
    required this.date,
    required this.kind,
    required this.label,
    this.ratingLabel,
    this.ratingLevelId,
    this.mistakesNote,
    this.privateNote,
  });

  factory TimelineEntry.fromStaff(EntryDto e) => TimelineEntry(
    id: e.id,
    date: e.date,
    kind: switch (e.kind) {
      EntryDtoKindEnum.NEW => TimelineKind.newPart,
      EntryDtoKindEnum.REVISION => TimelineKind.revision,
      _ => TimelineKind.baseline,
    },
    label: e.label,
    ratingLabel: e.ratingLabel,
    ratingLevelId: e.ratingLevelId,
    mistakesNote: e.mistakesNote,
    privateNote: e.privateNote,
  );

  factory TimelineEntry.fromParent(ParentEntryDto e) => TimelineEntry(
    id: e.id,
    date: e.date,
    kind: switch (e.kind) {
      ParentEntryDtoKindEnum.NEW => TimelineKind.newPart,
      ParentEntryDtoKindEnum.REVISION => TimelineKind.revision,
      _ => TimelineKind.baseline,
    },
    label: e.label,
    ratingLabel: e.ratingLabel,
    ratingLevelId: e.ratingLevelId,
    mistakesNote: e.mistakesNote,
  );

  final String id;
  final Date date;
  final TimelineKind kind;
  final String label;
  final String? ratingLabel;
  final String? ratingLevelId;
  final String? mistakesNote;
  final String? privateNote;
}

/// One session's attendance, from the staff or the parent API.
class TimelineAttendance {
  const TimelineAttendance({
    required this.sessionId,
    required this.date,
    required this.status,
    this.teacherNote,
    this.privateNote,
  });

  factory TimelineAttendance.fromStaff(AttendanceDto a) => TimelineAttendance(
    sessionId: a.sessionId,
    date: a.date,
    status: switch (a.attendance) {
      AttendanceDtoAttendanceEnum.PRESENT => TimelineAttendanceStatus.present,
      AttendanceDtoAttendanceEnum.ABSENT => TimelineAttendanceStatus.absent,
      AttendanceDtoAttendanceEnum.LATE => TimelineAttendanceStatus.late,
      _ => TimelineAttendanceStatus.excused,
    },
    teacherNote: a.teacherNote,
    privateNote: a.privateNote,
  );

  factory TimelineAttendance.fromParent(ParentAttendanceDto a) =>
      TimelineAttendance(
        sessionId: a.sessionId,
        date: a.date,
        status: switch (a.attendance) {
          ParentAttendanceDtoAttendanceEnum.PRESENT =>
            TimelineAttendanceStatus.present,
          ParentAttendanceDtoAttendanceEnum.ABSENT =>
            TimelineAttendanceStatus.absent,
          ParentAttendanceDtoAttendanceEnum.LATE =>
            TimelineAttendanceStatus.late,
          _ => TimelineAttendanceStatus.excused,
        },
        teacherNote: a.teacherNote,
      );

  final String sessionId;
  final Date date;
  final TimelineAttendanceStatus status;
  final String? teacherNote;
  final String? privateNote;
}

/// A student's entries and attendance, ready for [HistoryTimeline].
class TimelineHistory {
  const TimelineHistory({required this.entries, required this.attendance});

  factory TimelineHistory.fromStaff(HistoryResponse h) => TimelineHistory(
    entries: [for (final e in h.entries) TimelineEntry.fromStaff(e)],
    attendance: [for (final a in h.attendance) TimelineAttendance.fromStaff(a)],
  );

  final List<TimelineEntry> entries;
  final List<TimelineAttendance> attendance;
}

sealed class _Item {
  _Item(this.date);
  final Date date;
}

class _EntryItem extends _Item {
  _EntryItem(this.entry) : super(entry.date);
  final TimelineEntry entry;
}

class _AttendanceItem extends _Item {
  _AttendanceItem(this.att) : super(att.date);
  final TimelineAttendance att;
}

String _isoDay(Date d) => isoDate(d.toDateTime());

/// Entries and attendance merged by date, newest first, 100 at a time.
/// Staff-only private notes are shown only when [showPrivateNotes] is set.
class HistoryTimeline extends StatefulWidget {
  const HistoryTimeline({
    super.key,
    required this.history,
    required this.levels,
    this.showPrivateNotes = false,
    this.today,
  });

  final TimelineHistory history;
  final List<RatingLevelResponse> levels;
  final bool showPrivateNotes;

  /// Today's calendar day, for «اليوم» / «أمس» / weekday headers; until it is
  /// known the headers show the date.
  final DateTime? today;

  @override
  State<HistoryTimeline> createState() => _HistoryTimelineState();
}

class _HistoryTimelineState extends State<HistoryTimeline> {
  int _shown = historyPageSize;

  List<_Item> _merged() {
    final items = <_Item>[
      for (final e in widget.history.entries) _EntryItem(e),
      for (final a in widget.history.attendance) _AttendanceItem(a),
    ];
    // Stable sort: equal dates keep entries before attendance.
    final indexed = items.indexed.toList()
      ..sort((a, b) {
        final c = b.$2.date.compareTo(a.$2.date);
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    return [for (final (_, it) in indexed) it];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final all = _merged();
    if (all.isEmpty) {
      return Text(l.historyEmpty, key: const Key('historyEmpty'));
    }
    final shown = all.take(_shown).toList();
    final children = <Widget>[];
    String? lastDay;
    final today = widget.today;
    for (final it in shown) {
      final day = _isoDay(it.date);
      if (day != lastDay) {
        lastDay = day;
        final header = today == null ? day : formatRelativeDate(it.date.toDateTime(), today, l);
        children.add(
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpace.md,
              bottom: AppSpace.xs,
            ),
            child: Text(
              header,
              style: AppType.labelLarge.copyWith(color: context.colors.accent),
            ),
          ),
        );
      }
      children.add(switch (it) {
        _EntryItem(:final entry) => _EntryTile(
          entry: entry,
          levels: widget.levels,
          showPrivateNotes: widget.showPrivateNotes,
        ),
        _AttendanceItem(:final att) => _AttendanceTile(
          att: att,
          showPrivateNotes: widget.showPrivateNotes,
        ),
      });
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...children,
        if (all.length > shown.length)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.sm),
            child: Center(
              child: OutlinedButton(
                key: const Key('historyMore'),
                onPressed: () => setState(() => _shown += historyPageSize),
                child: Text(l.historyShowMore),
              ),
            ),
          ),
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.levels,
    required this.showPrivateNotes,
  });

  final TimelineEntry entry;
  final List<RatingLevelResponse> levels;
  final bool showPrivateNotes;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kind = switch (entry.kind) {
      TimelineKind.newPart => l.kindNew,
      TimelineKind.revision => l.kindRevision,
      TimelineKind.baseline => l.kindBaseline,
    };
    final rating = entry.ratingLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: DecoratedBox(
        key: Key('historyItem-${entry.id}'),
        decoration: ShapeDecoration(
          color: context.colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.cardAll,
            side: context.colors.cardSide,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.label,
                          style: quranTextStyle(
                            context,
                          ).merge(AppType.quranLabel),
                        ),
                        Text(
                          kind,
                          style: AppType.bodySmall.copyWith(
                            color: context.colors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (rating != null) ...[
                    const SizedBox(width: AppSpace.sm),
                    RatingPill(
                      label: rating,
                      level: findLevel(
                        levels,
                        id: entry.ratingLevelId,
                        label: rating,
                      ),
                    ),
                  ],
                ],
              ),
              if (entry.mistakesNote != null && entry.mistakesNote!.isNotEmpty)
                Text(
                  l.noteMistakes(entry.mistakesNote!),
                  style: AppType.bodySmall.copyWith(
                    color: context.colors.inkSoft,
                  ),
                ),
              if (showPrivateNotes &&
                  entry.privateNote != null &&
                  entry.privateNote!.isNotEmpty)
                _PrivateNote(id: entry.id, note: entry.privateNote!),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivateNote extends StatelessWidget {
  const _PrivateNote({required this.id, required this.note});

  final String id;
  final String note;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      key: Key('staffOnly-$id'),
      children: [
        Tooltip(
          message: l.staffOnly,
          child: Icon(
            Icons.lock_outline,
            size: AppSize.iconSm,
            color: context.colors.warnStrong,
            semanticLabel: l.staffOnly,
          ),
        ),
        const SizedBox(width: AppSpace.xs),
        Expanded(
          child: Text(
            l.notePrivate(note),
            style: AppType.bodySmall.copyWith(color: context.colors.inkSoft),
          ),
        ),
      ],
    );
  }
}

class _AttendanceTile extends StatelessWidget {
  const _AttendanceTile({required this.att, required this.showPrivateNotes});

  final TimelineAttendance att;
  final bool showPrivateNotes;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (text, icon, color) = switch (att.status) {
      TimelineAttendanceStatus.present => (
        l.attendancePresent,
        Icons.check_circle_outline,
        context.colors.ok,
      ),
      TimelineAttendanceStatus.absent => (
        l.attendanceAbsent,
        Icons.cancel_outlined,
        context.colors.bad,
      ),
      TimelineAttendanceStatus.late => (
        l.attendanceLate,
        Icons.schedule,
        context.colors.warn,
      ),
      TimelineAttendanceStatus.excused => (
        l.attendanceExcused,
        Icons.info_outline,
        context.colors.inkSoft,
      ),
    };
    return Padding(
      padding: const EdgeInsets.all(AppSpace.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: AppSize.iconSm, color: color),
              const SizedBox(width: AppSpace.xs),
              Text(text, style: AppType.labelLarge.copyWith(color: color)),
            ],
          ),
          if (att.teacherNote != null && att.teacherNote!.isNotEmpty)
            Text(
              l.noteTeacher(att.teacherNote!),
              style: AppType.bodySmall.copyWith(color: context.colors.inkSoft),
            ),
          if (showPrivateNotes &&
              att.privateNote != null &&
              att.privateNote!.isNotEmpty)
            _PrivateNote(id: att.sessionId, note: att.privateNote!),
        ],
      ),
    );
  }
}
