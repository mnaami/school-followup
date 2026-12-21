import 'dart:async';

import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/quran/quran_repository.dart';
import '../../../core/quran/quran_structure.dart';
import '../../../core/quran/range_formatter.dart';
import '../../../core/quran/range_picker.dart';
import '../../../core/theme.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/recording_draft.dart';
import 'rating_chips.dart';
import 'record_session_controller.dart';

/// The server's limit on every note (`MAX_NOTE`).
const maxNoteLength = 2000;

String attendanceLabel(Attendance a, AppLocalizations l) => switch (a) {
      Attendance.present => l.attendancePresent,
      Attendance.absent => l.attendanceAbsent,
      Attendance.late => l.attendanceLate,
      Attendance.excused => l.attendanceExcused,
    };

/// One student of the session. Watches only its own [StudentDraft], so a tap
/// on one row does not rebuild the others.
class StudentRow extends ConsumerWidget {
  const StudentRow({
    super.key,
    required this.iid,
    required this.cid,
    required this.sid,
    required this.quran,
    required this.levels,
  });

  final String iid;
  final String cid;
  final String sid;

  /// False for a GENERAL subject: attendance and notes only.
  final bool quran;
  final List<RatingLevelResponse> levels;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = recordSessionProvider(iid, cid);
    final st = ref.watch(provider.select((a) => a.value?.draft?.students[sid]));
    if (st == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final notifier = ref.read(provider.notifier);
    final showQuran = quran && !st.attendance.collapsed;
    final q = showQuran ? ref.watch(quranStructureProvider(st.riwaya)).value : null;
    final hasNotes = (st.teacherNote ?? '').isNotEmpty || (st.privateNote ?? '').isNotEmpty;

    Future<(int, int)?> pick(int from, int to) async {
      if (q == null) {
        // No structure for this riwaya (offline, nothing cached): no picker.
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l.recordStructureUnavailable)));
        return null;
      }
      return showRangePicker(context, q: q, unit: st.unit, from: from, to: to);
    }

    Future<void> addRevision() async {
      final suggested = st.suggestedRevision;
      if (suggested != null && st.revisions.isEmpty) {
        notifier.addRevision(sid, suggested.$1, suggested.$2);
        return;
      }
      final last = st.revisions.lastOrNull ?? st.newEntry;
      final initial = last != null ? (last.fromIdx, last.toIdx) : _defaultRange(q);
      if (initial == null) {
        await pick(1, 1); // explains why nothing can be picked
        return;
      }
      final r = await pick(initial.$1, initial.$2);
      if (r != null) notifier.addRevision(sid, r.$1, r.$2);
    }

    final suggestion = showQuran ? _suggestionLabel(q, st, l) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.xs),
      child: AppListRow(
        key: Key('student-$sid'),
        dense: true,
        title: st.name,
        subtitleWidget: suggestion == null
            ? null
            : Text(
                l.recordSuggested(suggestion),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: quranTextStyle(context, color: context.colors.accent).merge(AppType.quranLabel),
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _AttendanceChip(
              key: Key('attendance-$sid'),
              name: st.name,
              attendance: st.attendance,
              onTap: () => notifier.cycleAttendance(sid),
            ),
            IconButton(
              key: Key('note-$sid'),
              tooltip: l.recordNoteFor(st.name),
              onPressed: () => unawaited(_editNotes(context, notifier, st)),
              icon: Icon(hasNotes ? Icons.sticky_note_2 : Icons.edit_note),
            ),
          ],
        ),
        below: !showQuran
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _EntryLine(
                    title: l.recordNew,
                    rangeKey: Key('newRange-$sid'),
                    rangeLabel: _label(q, st, st.newEntry, l),
                    pickLabel: l.recordPickRangeFor(l.recordNew, st.name),
                    onPick: () async {
                      final e = st.newEntry;
                      final initial = e != null ? (e.fromIdx, e.toIdx) : _defaultRange(q);
                      final r = await pick(initial?.$1 ?? 1, initial?.$2 ?? 1);
                      if (r != null) notifier.setNewRange(sid, r.$1, r.$2);
                    },
                    mistakes: st.newEntry == null
                        ? null
                        : _MistakesButton(
                            key: Key('mistakes-new-$sid'),
                            tooltip: l.recordMistakesFor(l.recordNew, st.name),
                            note: st.newEntry!.mistakesNote,
                            onEdit: () async {
                              final n = await _editMistakes(context, st.newEntry!.mistakesNote);
                              if (n != null) notifier.setNewMistakesNote(sid, n);
                            },
                          ),
                    chips: st.newEntry == null
                        ? null
                        : RatingChips(
                            levels: levels,
                            selectedId: st.newEntry!.ratingLevelId,
                            keyPrefix: 'rate-new-$sid',
                            semanticLabel: (level) => l.recordRatingFor(level, st.name),
                            onTap: (id) => notifier.toggleNewRating(sid, id),
                          ),
                  ),
                  for (final (i, rev) in st.revisions.indexed)
                    _EntryLine(
                      title: l.recordRevision,
                      rangeKey: Key('revRange-$sid-$i'),
                      rangeLabel: _label(q, st, rev, l),
                      pickLabel: l.recordPickRangeFor(l.recordRevision, st.name),
                      onPick: () async {
                        final r = await pick(rev.fromIdx, rev.toIdx);
                        if (r != null) notifier.setRevisionRange(sid, i, r.$1, r.$2);
                      },
                      mistakes: _MistakesButton(
                        key: Key('mistakes-rev-$sid-$i'),
                        tooltip: l.recordMistakesFor(l.recordRevision, st.name),
                        note: rev.mistakesNote,
                        onEdit: () async {
                          final n = await _editMistakes(context, rev.mistakesNote);
                          if (n != null) notifier.setRevisionMistakesNote(sid, i, n);
                        },
                      ),
                      onRemove: () => notifier.removeRevision(sid, i),
                      removeKey: Key('removeRev-$sid-$i'),
                      removeLabel: l.recordRemoveRevision,
                      chips: RatingChips(
                        levels: levels,
                        selectedId: rev.ratingLevelId,
                        keyPrefix: 'rate-rev-$sid-$i',
                        semanticLabel: (level) => l.recordRevisionRatingFor(level, st.name),
                        onTap: (id) => notifier.toggleRevisionRating(sid, i, id),
                      ),
                    ),
                  if (st.canAddRevision)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Semantics(
                        label: l.recordAddRevisionFor(st.name),
                        excludeSemantics: true,
                        button: true,
                        // excludeSemantics drops the button's own tap action: give it back.
                        onTap: () => unawaited(addRevision()),
                        child: TextButton.icon(
                          key: Key('addRevision-$sid'),
                          onPressed: () => unawaited(addRevision()),
                          icon: const Icon(Icons.add),
                          label: Text(l.recordAddRevision),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  /// «مقترح: …» for the suggested NEW range, in the student's own riwaya and
  /// unit (the server's label while the structure is unavailable).
  static String? _suggestionLabel(QuranStructure? q, StudentDraft st, AppLocalizations l) {
    final s = st.suggestedNew;
    if (s == null) return null;
    if (q == null) return st.suggestedNewLabel;
    try {
      return RangeFormatter.format(q, st.unit, s.$1, s.$2, l);
    } on ArgumentError {
      return st.suggestedNewLabel;
    }
  }

  /// The first unit of the student's riwaya: a start for picking a range
  /// when nothing is suggested.
  static (int, int)? _defaultRange(QuranStructure? q) {
    if (q == null) return null;
    final first = q.divisions(q.riwaya.smallDivision).first;
    return (first.startIdx, first.endIdx);
  }

  /// The range label in the student's own riwaya and tracking unit.
  static String _label(QuranStructure? q, StudentDraft st, DraftEntry? e, AppLocalizations l) {
    if (e == null) return l.recordNoRange;
    if (q == null) return st.serverLabel(e) ?? '…';
    try {
      return RangeFormatter.format(q, st.unit, e.fromIdx, e.toIdx, l);
    } on ArgumentError {
      return '${e.fromIdx}–${e.toIdx}';
    }
  }

  Future<void> _editNotes(BuildContext context, RecordSession notifier, StudentDraft st) async {
    final result = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _NotesSheet(name: st.name, teacherNote: st.teacherNote, privateNote: st.privateNote),
    );
    if (result != null) notifier.setNotes(sid, result.$1, result.$2);
  }
}

/// Opens the mistakes sheet; the new text, or null when dismissed.
Future<String?> _editMistakes(BuildContext context, String? note) => showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _MistakesSheet(note: note),
    );

/// The small "أخطاء" button of an entry (filled when it has a note).
class _MistakesButton extends StatelessWidget {
  const _MistakesButton({super.key, required this.tooltip, required this.note, required this.onEdit});

  final String tooltip;
  final String? note;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        constraints: const BoxConstraints(minWidth: AppSize.minTouch, minHeight: AppSize.minTouch),
        onPressed: onEdit,
        icon: Icon((note ?? '').isEmpty ? Icons.report_outlined : Icons.report),
      );
}

/// The entry's mistakes note, which parents will see later.
class _MistakesSheet extends StatefulWidget {
  const _MistakesSheet({this.note});

  final String? note;

  @override
  State<_MistakesSheet> createState() => _MistakesSheetState();
}

class _MistakesSheetState extends State<_MistakesSheet> {
  late final _controller = TextEditingController(text: widget.note);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.lg + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('mistakesNote'),
            controller: _controller,
            autofocus: true,
            maxLines: 3,
            minLines: 1,
            maxLength: maxNoteLength,
            decoration: InputDecoration(labelText: l.recordMistakesNote, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: AppSpace.lg),
          FilledButton(
            key: const Key('mistakesSave'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSize.minTouch)),
            onPressed: () => Navigator.of(context).pop(_controller.text),
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}

/// "حفظ جديد: الحزب 59، الثمن 4" (tap to change the range), then its ratings.
class _EntryLine extends StatelessWidget {
  const _EntryLine({
    required this.title,
    required this.rangeKey,
    required this.rangeLabel,
    required this.pickLabel,
    required this.onPick,
    required this.chips,
    this.mistakes,
    this.onRemove,
    this.removeKey,
    this.removeLabel,
  });

  final String title;
  final Key rangeKey;
  final String rangeLabel;
  final String pickLabel;
  final VoidCallback onPick;
  final Widget? chips;
  final Widget? mistakes;
  final VoidCallback? onRemove;
  final Key? removeKey;
  final String? removeLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('$title:', style: AppType.label.copyWith(color: context.colors.inkSoft)),
              const SizedBox(width: AppSpace.xs),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Semantics(
                    label: pickLabel,
                    child: TextButton(
                      key: rangeKey,
                      onPressed: onPick,
                      child: Text(
                        rangeLabel,
                        style: quranTextStyle(context, color: context.colors.accent).merge(AppType.quranLabel),
                      ),
                    ),
                  ),
                ),
              ),
              ?mistakes,
              if (onRemove != null)
                IconButton(key: removeKey, tooltip: removeLabel, onPressed: onRemove, icon: const Icon(Icons.close)),
            ],
          ),
          ?chips,
        ],
      ),
    );
  }
}

/// حاضر / غائب / متأخر / معذور: one tap moves to the next state, announced
/// to screen readers.
class _AttendanceChip extends StatelessWidget {
  const _AttendanceChip({super.key, required this.name, required this.attendance, required this.onTap});

  final String name;
  final Attendance attendance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (icon, bg, fg) = switch (attendance) {
      Attendance.present => (Icons.check, context.colors.accent, context.colors.onAccent),
      Attendance.absent => (Icons.close, context.colors.badSoft, context.colors.bad),
      Attendance.late => (Icons.schedule, context.colors.warnSoft, context.colors.warn),
      Attendance.excused => (Icons.event_busy, context.colors.cardSoft, context.colors.inkSoft),
    };
    final text = attendanceLabel(attendance, l);
    return Semantics(
      button: true,
      liveRegion: true,
      label: l.recordAttendanceFor(name, text),
      excludeSemantics: true,
      onTap: onTap, // excludeSemantics drops the InkWell's action
      child: Material(
        color: bg,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.minTouch, minWidth: 2 * AppSize.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: AppSize.iconSm, color: fg),
                  const SizedBox(width: AppSpace.xs),
                  Text(text, style: AppType.label.copyWith(color: fg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Teacher note (parents will see it) and private note (staff only).
/// Pops `(teacherNote, privateNote)` on save.
class _NotesSheet extends StatefulWidget {
  const _NotesSheet({required this.name, this.teacherNote, this.privateNote});

  final String name;
  final String? teacherNote;
  final String? privateNote;

  @override
  State<_NotesSheet> createState() => _NotesSheetState();
}

class _NotesSheetState extends State<_NotesSheet> {
  late final _teacher = TextEditingController(text: widget.teacherNote);
  late final _private = TextEditingController(text: widget.privateNote);

  @override
  void dispose() {
    _teacher.dispose();
    _private.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.lg + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.recordNotesTitle(widget.name), style: AppType.barTitle.copyWith(color: context.colors.ink)),
          const SizedBox(height: AppSpace.md),
          TextField(
            key: const Key('teacherNote'),
            controller: _teacher,
            maxLines: 3,
            minLines: 1,
            maxLength: maxNoteLength,
            decoration: InputDecoration(labelText: l.recordTeacherNote, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            key: const Key('privateNote'),
            controller: _private,
            maxLines: 3,
            minLines: 1,
            maxLength: maxNoteLength,
            decoration: InputDecoration(
              labelText: l.recordPrivateNote,
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.lock_outline),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          FilledButton(
            key: const Key('notesSave'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSize.minTouch)),
            onPressed: () => Navigator.of(context).pop((_teacher.text, _private.text)),
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}
