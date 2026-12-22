import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../core/ui/format_date.dart';
import '../../../core/ui/grouped_card.dart';
import '../../../core/ui/topic_disc.dart';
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
    final today = widget.today;
    // One card per day, under the day's header.
    final days = <(String, Date, List<_Item>)>[];
    for (final it in shown) {
      final day = _isoDay(it.date);
      if (days.isEmpty || days.last.$1 != day) days.add((day, it.date, []));
      days.last.$3.add(it);
    }
    for (final (day, date, items) in days) {
      final header = today == null ? day : formatRelativeDate(date.toDateTime(), today, l);
      children
        ..add(
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.lg, bottom: AppSpace.sm),
            child: Text(
              header,
              style: AppType.label.copyWith(color: context.colors.accent),
            ),
          ),
        )
        ..add(
          GroupedCard(
            children: [
              for (final it in items)
                switch (it) {
                  _EntryItem(:final entry) => _EntryTile(
                    entry: entry,
                    levels: widget.levels,
                    showPrivateNotes: widget.showPrivateNotes,
                  ),
                  _AttendanceItem(:final att) => _AttendanceTile(
                    att: att,
                    showPrivateNotes: widget.showPrivateNotes,
                  ),
                },
            ],
          ),
        );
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

/// A recited part: its topic's disc, the range in the Quran font, the kind,
/// and its rating; notes under them.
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
    final c = context.colors;
    final (kind, disc) = switch (entry.kind) {
      TimelineKind.newPart => (l.kindNew, const TopicDisc(Topic.attendance, Icons.check)),
      TimelineKind.revision => (l.kindRevision, const TopicDisc(Topic.revision, Icons.refresh)),
      TimelineKind.baseline => (l.kindBaseline, const TopicDisc(Topic.neutral, Icons.flag_outlined)),
    };
    final rating = entry.ratingLabel;
    return _TimelineRow(
      key: Key('historyItem-${entry.id}'),
      leading: disc,
      main: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.label,
            style: quranTextStyle(context, color: c.ink).merge(AppType.quranLabel),
          ),
          Text(kind, style: AppType.rowText.copyWith(color: c.inkSoft)),
        ],
      ),
      trailing: rating == null
          ? null
          : RatingPill(
              label: rating,
              level: findLevel(levels, id: entry.ratingLevelId, label: rating),
            ),
      notes: [
        if (entry.mistakesNote != null && entry.mistakesNote!.isNotEmpty)
          Text(
            l.noteMistakes(entry.mistakesNote!),
            style: AppType.rowText.copyWith(color: c.inkSoft),
          ),
        if (showPrivateNotes && entry.privateNote != null && entry.privateNote!.isNotEmpty)
          _PrivateNote(id: entry.id, note: entry.privateNote!),
      ],
    );
  }
}

/// A row of the day's card: a disc, the main lines, an optional tag at the
/// end, then notes under the lines.
class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    super.key,
    required this.leading,
    required this.main,
    this.trailing,
    this.notes = const [],
  });

  final Widget leading;
  final Widget main;
  final Widget? trailing;
  final List<Widget> notes;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        leading,
        const SizedBox(width: AppSpace.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: main),
                  if (trailing != null) ...[
                    const SizedBox(width: AppSpace.sm),
                    // A long rating breaks its line rather than leave no room
                    // for the range.
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width / 3),
                      child: trailing,
                    ),
                  ],
                ],
              ),
              ...notes,
            ],
          ),
        ),
      ],
    ),
  );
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
            style: AppType.rowText.copyWith(color: context.colors.inkSoft),
          ),
        ),
      ],
    );
  }
}

/// A session's attendance: a disc in its tone, the status in words in the
/// same tone, and the notes.
class _AttendanceTile extends StatelessWidget {
  const _AttendanceTile({required this.att, required this.showPrivateNotes});

  final TimelineAttendance att;
  final bool showPrivateNotes;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final (text, icon, color, ground) = switch (att.status) {
      TimelineAttendanceStatus.present => (l.attendancePresent, Icons.check_circle_outline, c.ok, c.okSoft),
      TimelineAttendanceStatus.absent => (l.attendanceAbsent, Icons.cancel_outlined, c.bad, c.badSoft),
      TimelineAttendanceStatus.late => (l.attendanceLate, Icons.schedule, c.warn, c.warnSoft),
      TimelineAttendanceStatus.excused => (l.attendanceExcused, Icons.info_outline, c.inkSoft, c.cardSoft),
    };
    return _TimelineRow(
      leading: ExcludeSemantics(
        child: Container(
          width: AppSize.avatar,
          height: AppSize.avatar,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: ground, shape: BoxShape.circle),
          child: Icon(icon, size: AppSize.iconSm, color: color),
        ),
      ),
      main: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
        child: Text(text, style: AppType.label.copyWith(color: color)),
      ),
      notes: [
        if (att.teacherNote != null && att.teacherNote!.isNotEmpty)
          Text(
            l.noteTeacher(att.teacherNote!),
            style: AppType.rowText.copyWith(color: c.inkSoft),
          ),
        if (showPrivateNotes && att.privateNote != null && att.privateNote!.isNotEmpty)
          _PrivateNote(id: att.sessionId, note: att.privateNote!),
      ],
    );
  }
}
