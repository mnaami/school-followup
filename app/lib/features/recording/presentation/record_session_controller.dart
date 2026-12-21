import 'dart:convert';

import 'package:api_client/api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/outbox/outbox_item.dart';
import '../../../core/outbox/outbox_providers.dart';
import '../../../core/quran/quran_structure.dart';
import '../../../core/time/institution_today.dart';
import '../../home/data/home_repository.dart';
import '../../roster/data/roster_repository.dart';
import '../data/recording_repository.dart';
import '../domain/recording_draft.dart';

part 'record_session_controller.g.dart';

/// Makes session and entry ids (UUID v7). Overridable in tests.
final newIdProvider = Provider<String Function()>((ref) {
  const uuid = Uuid();
  return () => uuid.v7();
});

enum SaveOutcome { saved, signedOut, failed }

/// Everything the recording page shows.
class RecordState {
  RecordState({
    required this.className,
    required this.subjects,
    required this.levels,
    required this.units,
    required this.today,
    required this.subjectId,
    required this.date,
    this.loading = false,
    this.error,
    this.draft,
    this.savedJson,
    this.existing = const [],
    this.saving = false,
  });

  final String? className;
  final List<SubjectResponse> subjects;

  /// Active rating levels, best first.
  final List<RatingLevelResponse> levels;
  final Map<String, TrackingUnit> units;
  final DateTime today;
  final String subjectId;
  final DateTime date;

  /// The template for [subjectId] and [date] is loading.
  final bool loading;

  /// Why the template could not be loaded.
  final Object? error;
  final SessionDraft? draft;

  /// The body last saved (or the fresh draft's): what "unsaved changes" compares to.
  final String? savedJson;

  /// Sessions already recorded for this class, subject and date, other than
  /// the draft's own (latest last): on the server or still in the outbox.
  final List<String> existing;
  final bool saving;

  SubjectResponse? get subject => subjects.where((s) => s.id == subjectId).firstOrNull;

  late final bool dirty = draft != null && jsonEncode(draft!.toBody()) != savedJson;

  RecordState copyWith({
    String? subjectId,
    DateTime? date,
    bool? loading,
    Object? error,
    bool clearError = false,
    SessionDraft? draft,
    String? savedJson,
    List<String>? existing,
    bool? saving,
  }) =>
      RecordState(
        className: className,
        subjects: subjects,
        levels: levels,
        units: units,
        today: today,
        subjectId: subjectId ?? this.subjectId,
        date: date ?? this.date,
        loading: loading ?? this.loading,
        error: clearError ? null : (error ?? this.error),
        draft: draft ?? this.draft,
        savedJson: savedJson ?? this.savedJson,
        existing: existing ?? this.existing,
        saving: saving ?? this.saving,
      );
}

/// The recording page's state and actions for one class. The draft lives
/// here, so its session and entry ids survive rebuilds and every save.
@riverpod
class RecordSession extends _$RecordSession {
  int _generation = 0;

  RecordingRepository get _repo => ref.read(recordingRepositoryProvider);

  @override
  Future<RecordState> build(String iid, String cid) async {
    final repo = _repo;
    final (subjects, levels) = await (repo.subjects(iid), repo.ratingScale(iid)).wait;
    final today = await _today();
    final units = await _units();
    final className = await _className();
    final subjectId = (subjects.where((s) => s.code == 'QURAN').firstOrNull ??
            subjects.where((s) => s.id == builtInQuranSubjectId).firstOrNull ??
            subjects.firstOrNull)
        ?.id;
    final initial = RecordState(
      className: className,
      subjects: subjects,
      levels: levels,
      units: units,
      today: today,
      subjectId: subjectId ?? builtInQuranSubjectId,
      date: today,
      loading: true,
    );
    _generation++;
    return _loadTemplate(initial);
  }

  /// Reads [p] once, keeping an auto-dispose provider alive until it answers
  /// (watching it would rebuild this notifier, and lose the draft, whenever
  /// the roster refreshes).
  Future<T> _once<T>(ProviderListenable<Future<T>> p) async {
    final sub = ref.listen(p, (_, _) {});
    try {
      return await sub.read();
    } finally {
      sub.close();
    }
  }

  Future<DateTime> _today() async {
    try {
      return await _once(institutionTodayProvider(iid).future);
    } catch (e) {
      debugPrint('Recording: institution date unavailable ($e); using the device date');
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day);
    }
  }

  Future<Map<String, TrackingUnit>> _units() async {
    try {
      final students = await _once(classStudentsProvider(iid, cid).future);
      return {for (final s in students) s.id: TrackingUnit.parse(s.trackingUnit.name)};
    } catch (e) {
      debugPrint('Recording: tracking units unavailable ($e); using the small division');
      return const {};
    }
  }

  Future<String?> _className() async {
    try {
      final classes = await _once(classesProvider(iid).future);
      return classes.where((c) => c.id == cid).firstOrNull?.name;
    } catch (_) {
      return null;
    }
  }

  /// Loads the template of [s]'s subject and date into a fresh draft.
  Future<RecordState> _loadTemplate(RecordState s) async {
    try {
      final template = await _repo.template(iid, cid, s.subjectId, s.date, s.units);
      final draft = SessionDraft.fresh(
        classId: cid,
        subjectId: s.subjectId,
        date: isoDate(s.date),
        quran: s.subject?.kind != SubjectResponseKindEnum.GENERAL,
        rows: template.rows,
        newId: ref.read(newIdProvider),
      );
      final existing = await _existingIds(template.existingSessionIds, s.subjectId, draft.date);
      return s.copyWith(
        loading: false,
        clearError: true,
        draft: draft,
        savedJson: jsonEncode(draft.toBody()),
        existing: existing,
      );
    } catch (e) {
      return RecordState(
        className: s.className,
        subjects: s.subjects,
        levels: s.levels,
        units: s.units,
        today: s.today,
        subjectId: s.subjectId,
        date: s.date,
        error: e,
      );
    }
  }

  /// Server sessions plus saves of the same class, subject and date still in
  /// the outbox (not yet on the server, or newer than it). Latest last.
  Future<List<String>> _existingIds(List<String> server, String subjectId, String date) async {
    final queued = <String>[];
    final gone = <String>{};
    try {
      final userId = ref.read(currentUserIdProvider);
      if (userId != null) {
        final items = await ref.read(outboxStoreProvider).all(userId: userId);
        items.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
        for (final i in items) {
          final b = i.body;
          if (b['classId'] != cid || b['subjectId'] != subjectId || b['date'] != date) continue;
          // 410: deleted on the server. Reopening it would only fail again.
          // Other refused saves are offered: the teacher may fix and resend
          // them (same ids: the server refused the body, not the ids).
          if (i.status == OutboxStatus.failed && i.lastStatus == 410) {
            gone.add(i.sessionId);
            continue;
          }
          queued.add(i.sessionId);
        }
      }
    } catch (e) {
      debugPrint('Recording: cannot read the outbox ($e)');
    }
    return [...server.where((id) => !queued.contains(id) && !gone.contains(id)), ...queued];
  }

  /// Switches subject and/or date and reloads the template (discarding the
  /// draft). A newer call wins over an older one still loading.
  Future<void> select({String? subjectId, DateTime? date}) async {
    final s = state.value;
    if (s == null) return;
    final generation = ++_generation;
    final loading = s.copyWith(subjectId: subjectId, date: date, loading: true, clearError: true);
    state = AsyncData(loading);
    final next = await _loadTemplate(loading);
    if (generation == _generation && ref.mounted) state = AsyncData(next);
  }

  Future<void> retryTemplate() => select();

  /// Loads the latest existing session into the draft. Returns false on failure.
  Future<bool> openExisting() async {
    final s = state.value;
    final draft = s?.draft;
    if (s == null || draft == null || s.existing.isEmpty) return false;
    final id = s.existing.last;
    try {
      final queued = await ref.read(outboxStoreProvider).get(id);
      final body = queued?.body ?? await _repo.session(iid, id);
      if (!ref.mounted) return false;
      final current = state.value;
      if (current == null || current.draft?.sessionId != draft.sessionId) return false;
      final loaded = current.draft!.loadSaved(id, body);
      state = AsyncData(current.copyWith(
        draft: loaded,
        savedJson: jsonEncode(loaded.toBody()),
        existing: const [], // the latest is open; older ones are superseded by it
      ));
      return true;
    } catch (e) {
      debugPrint('Recording: cannot open session $id: $e');
      return false;
    }
  }

  void _update(SessionDraft Function(SessionDraft) change) {
    final s = state.value;
    final draft = s?.draft;
    if (s == null || draft == null) return;
    state = AsyncData(s.copyWith(draft: change(draft)));
  }

  void _student(String sid, StudentDraft Function(StudentDraft) change) =>
      _update((d) => d.updateStudent(sid, change));

  String _newId() => ref.read(newIdProvider)();

  void cycleAttendance(String sid) => _student(sid, (st) => st.copyWith(attendance: st.attendance.next));

  void toggleNewRating(String sid, String levelId) => _student(sid, (st) {
        final e = st.newEntry;
        return e == null ? st : st.copyWith(newEntry: e.toggleRating(levelId));
      });

  void toggleRevisionRating(String sid, int i, String levelId) => _student(sid, (st) {
        if (i >= st.revisions.length) return st;
        return st.copyWith(revisions: List.unmodifiable([...st.revisions]..[i] = st.revisions[i].toggleRating(levelId)));
      });

  void setNewMistakesNote(String sid, String note) => _student(sid, (st) {
        final e = st.newEntry;
        return e == null ? st : st.copyWith(newEntry: e.withMistakesNote(note));
      });

  void setRevisionMistakesNote(String sid, int i, String note) => _student(sid, (st) {
        if (i >= st.revisions.length) return st;
        return st.copyWith(
          revisions: List.unmodifiable([...st.revisions]..[i] = st.revisions[i].withMistakesNote(note)),
        );
      });

  /// Sets the NEW range, creating the entry (with a new id) if there was none.
  void setNewRange(String sid, int from, int to) => _student(sid, (st) {
        final e = st.newEntry;
        return st.copyWith(
          newEntry: e?.withRange(from, to) ??
              DraftEntry(id: _newId(), kind: EntryKind.newMemorization, fromIdx: from, toIdx: to),
        );
      });

  void setRevisionRange(String sid, int i, int from, int to) => _student(sid, (st) {
        if (i >= st.revisions.length) return st;
        return st.copyWith(revisions: List.unmodifiable([...st.revisions]..[i] = st.revisions[i].withRange(from, to)));
      });

  void addRevision(String sid, int from, int to) => _student(sid, (st) {
        if (!st.canAddRevision) return st;
        return st.copyWith(revisions: List.unmodifiable([
          ...st.revisions,
          DraftEntry(id: _newId(), kind: EntryKind.revision, fromIdx: from, toIdx: to),
        ]));
      });

  void removeRevision(String sid, int i) => _student(sid, (st) {
        if (i >= st.revisions.length) return st;
        return st.copyWith(revisions: List.unmodifiable([...st.revisions]..removeAt(i)));
      });

  void setNotes(String sid, String teacherNote, String privateNote) => _student(
        sid,
        (st) => st.copyWith(
          clearNotes: true,
          teacherNote: teacherNote.trim().isEmpty ? null : teacherNote,
          privateNote: privateNote.trim().isEmpty ? null : privateNote,
        ),
      );

  void setSessionNote(String note) => _update((d) => d.withNote(note));

  /// Queues the current draft in the outbox. The draft is kept either way;
  /// only a successful local write counts as saved.
  Future<SaveOutcome> save({required String label}) async {
    final s = state.value;
    final draft = s?.draft;
    if (s == null || draft == null || s.saving) return SaveOutcome.failed;
    final body = draft.toBody();
    state = AsyncData(s.copyWith(saving: true));
    SaveOutcome outcome;
    try {
      await ref.read(syncEngineProvider).enqueue(iid, draft.sessionId, body, label: label);
      outcome = SaveOutcome.saved;
      // The home is kept alive under the unread badge: refetch it now (and
      // again when the outbox delivers the save).
      ref.invalidate(staffHomeProvider(iid));
    } on StateError catch (e) {
      debugPrint('Recording: not saved, signed out: $e');
      outcome = SaveOutcome.signedOut;
    } catch (e) {
      debugPrint('Recording: not saved: $e');
      outcome = SaveOutcome.failed;
    }
    if (!ref.mounted) return outcome;
    final current = state.value!;
    // The draft may have been replaced meanwhile (another session opened):
    // the saved body then says nothing about what is on screen.
    final same = current.draft?.sessionId == draft.sessionId;
    state = AsyncData(current.copyWith(
      saving: false,
      savedJson: same && outcome == SaveOutcome.saved ? jsonEncode(body) : null,
    ));
    return outcome;
  }
}
