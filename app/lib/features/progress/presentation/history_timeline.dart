import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';

import '../../../core/ui/warning_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../roster/data/roster_repository.dart' show isoDate;
import 'rating_pill.dart';

const historyPageSize = 100;

sealed class _Item {
  _Item(this.date);
  final Date date;
}

class _EntryItem extends _Item {
  _EntryItem(this.entry) : super(entry.date);
  final EntryDto entry;
}

class _AttendanceItem extends _Item {
  _AttendanceItem(this.att) : super(att.date);
  final AttendanceDto att;
}

String _day(Date d) => isoDate(d.toDateTime());

/// Entries and attendance merged by date, newest first, 100 at a time.
class HistoryTimeline extends StatefulWidget {
  const HistoryTimeline({
    super.key,
    required this.history,
    required this.levels,
  });

  final HistoryResponse history;
  final List<RatingLevelResponse> levels;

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
    final theme = Theme.of(context);
    final all = _merged();
    if (all.isEmpty) {
      return Text(l.historyEmpty, key: const Key('historyEmpty'));
    }
    final shown = all.take(_shown).toList();
    final children = <Widget>[];
    String? lastDay;
    for (final it in shown) {
      final day = _day(it.date);
      if (day != lastDay) {
        lastDay = day;
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(
              day,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        );
      }
      children.add(switch (it) {
        _EntryItem(:final entry) => _EntryTile(
          entry: entry,
          levels: widget.levels,
        ),
        _AttendanceItem(:final att) => _AttendanceTile(att: att),
      });
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...children,
        if (all.length > shown.length)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Center(
              child: OutlinedButton(
                key: const Key('historyMore'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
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
  const _EntryTile({required this.entry, required this.levels});

  final EntryDto entry;
  final List<RatingLevelResponse> levels;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final kind = switch (entry.kind) {
      EntryDtoKindEnum.NEW => l.kindNew,
      EntryDtoKindEnum.REVISION => l.kindRevision,
      _ => l.kindBaseline,
    };
    final rating = entry.ratingLabel;
    return Card(
      key: Key('historyItem-${entry.id}'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(kind, style: theme.textTheme.labelLarge),
                if (rating != null)
                  RatingPill(
                    label: rating,
                    level: findLevel(
                      levels,
                      id: entry.ratingLevelId,
                      label: rating,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(entry.label),
            if (entry.mistakesNote != null && entry.mistakesNote!.isNotEmpty)
              Text(
                l.noteMistakes(entry.mistakesNote!),
                style: theme.textTheme.bodySmall,
              ),
            if (entry.privateNote != null && entry.privateNote!.isNotEmpty)
              _PrivateNote(id: entry.id, note: entry.privateNote!),
          ],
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
    final theme = Theme.of(context);
    return Row(
      key: Key('staffOnly-$id'),
      children: [
        Tooltip(
          message: l.staffOnly,
          child: Icon(
            Icons.lock_outline,
            size: 16,
            color: theme.colorScheme.tertiary,
            semanticLabel: l.staffOnly,
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(l.notePrivate(note), style: theme.textTheme.bodySmall),
        ),
      ],
    );
  }
}

class _AttendanceTile extends StatelessWidget {
  const _AttendanceTile({required this.att});

  final AttendanceDto att;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (text, icon, color) = switch (att.attendance) {
      AttendanceDtoAttendanceEnum.PRESENT => (
        l.attendancePresent,
        Icons.check_circle_outline,
        theme.colorScheme.primary,
      ),
      AttendanceDtoAttendanceEnum.ABSENT => (
        l.attendanceAbsent,
        Icons.cancel_outlined,
        theme.colorScheme.error,
      ),
      AttendanceDtoAttendanceEnum.LATE => (
        l.attendanceLate,
        Icons.schedule,
        warningStrongColor,
      ),
      _ => (l.attendanceExcused, Icons.info_outline, theme.colorScheme.outline),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                text,
                style: theme.textTheme.labelLarge?.copyWith(color: color),
              ),
            ],
          ),
          if (att.teacherNote != null && att.teacherNote!.isNotEmpty)
            Text(
              l.noteTeacher(att.teacherNote!),
              style: theme.textTheme.bodySmall,
            ),
          if (att.privateNote != null && att.privateNote!.isNotEmpty)
            _PrivateNote(id: att.sessionId, note: att.privateNote!),
        ],
      ),
    );
  }
}
