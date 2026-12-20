/// The in-progress recording of one session: pure data, no Flutter.
///
/// Immutable: every change returns a new [SessionDraft] in which only the
/// changed [StudentDraft] is a new object (the others, and [SessionDraft.order],
/// keep their identity), so a row can watch just its own student.
library;

import '../../../core/quran/quran_structure.dart';

enum Attendance {
  present('PRESENT'),
  absent('ABSENT'),
  late('LATE'),
  excused('EXCUSED');

  const Attendance(this.apiName);
  final String apiName;

  /// حاضر → غائب → متأخر → معذور → حاضر.
  Attendance get next => values[(index + 1) % values.length];

  /// Absent and excused students recite nothing: their row folds and their
  /// entries are not sent (but stay in the draft).
  bool get collapsed => this == absent || this == excused;

  static Attendance parse(String apiName) =>
      values.firstWhere((a) => a.apiName == apiName, orElse: () => present);
}

enum EntryKind {
  newMemorization('NEW'),
  revision('REVISION');

  const EntryKind(this.apiName);
  final String apiName;
}

/// One NEW or REVISION range. [id] is fixed when the entry is created and
/// never changes, so re-saving updates the same entry on the server.
class DraftEntry {
  const DraftEntry({
    required this.id,
    required this.kind,
    required this.fromIdx,
    required this.toIdx,
    this.ratingLevelId,
    this.mistakesNote,
    this.privateNote,
  });

  final String id;
  final EntryKind kind;
  final int fromIdx;
  final int toIdx;
  final String? ratingLevelId;
  final String? mistakesNote;
  final String? privateNote;

  bool get rated => ratingLevelId != null;

  DraftEntry withRange(int from, int to) => DraftEntry(
        id: id,
        kind: kind,
        fromIdx: from,
        toIdx: to,
        ratingLevelId: ratingLevelId,
        mistakesNote: mistakesNote,
        privateNote: privateNote,
      );

  /// Sets the parent-visible mistakes note (blank clears it).
  DraftEntry withMistakesNote(String note) => DraftEntry(
        id: id,
        kind: kind,
        fromIdx: fromIdx,
        toIdx: toIdx,
        ratingLevelId: ratingLevelId,
        mistakesNote: note.trim().isEmpty ? null : note,
        privateNote: privateNote,
      );

  /// Sets [levelId]; the same level again clears the rating.
  DraftEntry toggleRating(String levelId) => DraftEntry(
        id: id,
        kind: kind,
        fromIdx: fromIdx,
        toIdx: toIdx,
        ratingLevelId: ratingLevelId == levelId ? null : levelId,
        mistakesNote: mistakesNote,
        privateNote: privateNote,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'kind': kind.apiName,
        'fromIdx': fromIdx,
        'toIdx': toIdx,
        'ratingLevelId': ratingLevelId,
        'mistakesNote': mistakesNote,
        'privateNote': privateNote,
      };

  static DraftEntry? fromJson(Map<String, Object?> j) {
    final kind = switch (j['kind']) {
      'NEW' => EntryKind.newMemorization,
      'REVISION' => EntryKind.revision,
      _ => null,
    };
    final id = j['id'];
    final from = j['fromIdx'];
    final to = j['toIdx'];
    if (kind == null || id is! String || from is! int || to is! int) return null;
    return DraftEntry(
      id: id,
      kind: kind,
      fromIdx: from,
      toIdx: to,
      ratingLevelId: j['ratingLevelId'] as String?,
      mistakesNote: j['mistakesNote'] as String?,
      privateNote: j['privateNote'] as String?,
    );
  }
}

/// A student of the session template, as the draft needs it.
class TemplateRow {
  const TemplateRow({
    required this.studentId,
    required this.name,
    required this.riwaya,
    required this.unit,
    this.suggestedNew,
    this.suggestedRevision,
    this.suggestedNewLabel,
    this.suggestedRevisionLabel,
  });

  final String studentId;
  final String name;
  final Riwaya riwaya;
  final TrackingUnit unit;
  final (int, int)? suggestedNew;
  final (int, int)? suggestedRevision;

  /// The server's labels of the suggestions: shown while the riwaya's
  /// structure is unavailable (offline, nothing cached).
  final String? suggestedNewLabel;
  final String? suggestedRevisionLabel;
}

class StudentDraft {
  const StudentDraft({
    required this.studentId,
    required this.name,
    required this.riwaya,
    required this.unit,
    this.attendance = Attendance.present,
    this.teacherNote,
    this.privateNote,
    this.newEntry,
    this.revisions = const [],
    this.extraEntries = const [],
    this.suggestedRevision,
    this.suggestedNew,
    this.suggestedNewLabel,
    this.suggestedRevisionLabel,
  });

  /// At most this many REVISION rows per student in this screen.
  static const maxRevisions = 3;

  final String studentId;
  final String name;
  final Riwaya riwaya;
  final TrackingUnit unit;
  final Attendance attendance;

  /// Visible to parents later.
  final String? teacherNote;

  /// Staff only.
  final String? privateNote;

  /// The NEW row (null when there is nothing suggested and nothing picked).
  final DraftEntry? newEntry;
  final List<DraftEntry> revisions;

  /// Entries of a reopened session this screen cannot show (a second NEW, a
  /// fourth REVISION): sent back unchanged so saving never deletes them.
  final List<DraftEntry> extraEntries;

  final (int, int)? suggestedRevision;
  final (int, int)? suggestedNew;
  final String? suggestedNewLabel;
  final String? suggestedRevisionLabel;

  /// The server's label for [e] if it is still exactly a suggested range.
  String? serverLabel(DraftEntry e) {
    final range = (e.fromIdx, e.toIdx);
    if (range == suggestedNew) return suggestedNewLabel;
    if (range == suggestedRevision) return suggestedRevisionLabel;
    return null;
  }

  bool get canAddRevision => revisions.length < maxRevisions;

  /// Nothing left to record: absent or excused, a non-Quran subject, or at
  /// least one rated entry.
  bool isDone({required bool quran}) =>
      attendance.collapsed || !quran || [?newEntry, ...revisions, ...extraEntries].any((e) => e.rated);

  StudentDraft copyWith({
    Attendance? attendance,
    String? teacherNote,
    String? privateNote,
    bool clearNotes = false,
    DraftEntry? newEntry,
    List<DraftEntry>? revisions,
    List<DraftEntry>? extraEntries,
  }) =>
      StudentDraft(
        studentId: studentId,
        name: name,
        riwaya: riwaya,
        unit: unit,
        attendance: attendance ?? this.attendance,
        teacherNote: clearNotes ? teacherNote : (teacherNote ?? this.teacherNote),
        privateNote: clearNotes ? privateNote : (privateNote ?? this.privateNote),
        newEntry: newEntry ?? this.newEntry,
        revisions: revisions ?? this.revisions,
        extraEntries: extraEntries ?? this.extraEntries,
        suggestedRevision: suggestedRevision,
        suggestedNew: suggestedNew,
        suggestedNewLabel: suggestedNewLabel,
        suggestedRevisionLabel: suggestedRevisionLabel,
      );

  /// The `StudentLine` of the PUT body. Only rated entries are sent, and none
  /// for an absent or excused student or a non-Quran subject.
  Map<String, Object?> toJson({required bool quran}) => {
        'studentId': studentId,
        'attendance': attendance.apiName,
        'teacherNote': _blankToNull(teacherNote),
        'privateNote': _blankToNull(privateNote),
        'entries': [
          if (quran && !attendance.collapsed)
            for (final e in [?newEntry, ...revisions, ...extraEntries])
              if (e.rated) e.toJson(),
        ],
      };
}

String? _blankToNull(String? s) => s == null || s.trim().isEmpty ? null : s.trim();

class SessionDraft {
  const SessionDraft({
    required this.sessionId,
    required this.classId,
    required this.subjectId,
    required this.date,
    required this.quran,
    required this.order,
    required this.students,
    this.note,
    this.droppedLines = const [],
  });

  /// A fresh session: everyone present, NEW pre-filled from the suggestion
  /// (unrated), revisions folded away. [newId] makes the session and entry ids.
  factory SessionDraft.fresh({
    required String classId,
    required String subjectId,
    required String date,
    required bool quran,
    required List<TemplateRow> rows,
    required String Function() newId,
  }) {
    final students = <String, StudentDraft>{};
    for (final r in rows) {
      final s = r.suggestedNew;
      students[r.studentId] = StudentDraft(
        studentId: r.studentId,
        name: r.name,
        riwaya: r.riwaya,
        unit: r.unit,
        newEntry: quran && s != null
            ? DraftEntry(id: newId(), kind: EntryKind.newMemorization, fromIdx: s.$1, toIdx: s.$2)
            : null,
        suggestedRevision: quran ? r.suggestedRevision : null,
        suggestedNew: quran ? s : null,
        suggestedNewLabel: quran ? r.suggestedNewLabel : null,
        suggestedRevisionLabel: quran ? r.suggestedRevisionLabel : null,
      );
    }
    return SessionDraft(
      sessionId: newId(),
      classId: classId,
      subjectId: subjectId,
      date: date,
      quran: quran,
      order: List.unmodifiable(rows.map((r) => r.studentId)),
      students: Map.unmodifiable(students),
    );
  }

  final String sessionId;
  final String classId;
  final String subjectId;

  /// `yyyy-MM-dd`.
  final String date;
  final bool quran;
  final String? note;

  /// Student ids in display order.
  final List<String> order;
  final Map<String, StudentDraft> students;

  /// Lines of a reopened session for students no longer in this class on
  /// that date. Not sent (the server would refuse the whole session); the
  /// page says how many were removed.
  final List<Map<String, Object?>> droppedLines;

  /// How many students are done (see [StudentDraft.isDone]).
  int get doneCount => order.where((id) => students[id]!.isDone(quran: quran)).length;

  SessionDraft _with({String? sessionId, String? note, bool setNote = false, Map<String, StudentDraft>? students,
          List<Map<String, Object?>>? droppedLines}) =>
      SessionDraft(
        sessionId: sessionId ?? this.sessionId,
        classId: classId,
        subjectId: subjectId,
        date: date,
        quran: quran,
        order: order,
        students: students ?? this.students,
        note: setNote ? note : this.note,
        droppedLines: droppedLines ?? this.droppedLines,
      );

  SessionDraft withNote(String? note) => _with(note: _blankToNull(note), setNote: true);

  SessionDraft updateStudent(String studentId, StudentDraft Function(StudentDraft) change) {
    final current = students[studentId];
    if (current == null) return this;
    return _with(students: Map.unmodifiable({...students, studentId: change(current)}));
  }

  /// This draft taken over by a saved session ([sessionId] and its PUT-shaped
  /// [body], from the outbox or the server): attendance, notes and entries
  /// (with their ids) replace the fresh ones.
  SessionDraft loadSaved(String sessionId, Map<String, Object?> body) {
    final next = Map<String, StudentDraft>.of(students);
    final dropped = <Map<String, Object?>>[];
    for (final raw in (body['students'] as List? ?? const [])) {
      final line = Map<String, Object?>.from(raw as Map);
      final current = next[line['studentId']];
      if (current == null) {
        dropped.add(line);
        continue;
      }
      DraftEntry? newEntry;
      final revisions = <DraftEntry>[];
      final extra = <DraftEntry>[];
      for (final e in (line['entries'] as List? ?? const [])) {
        final entry = DraftEntry.fromJson(Map<String, Object?>.from(e as Map));
        if (entry == null) continue;
        if (entry.kind == EntryKind.newMemorization && newEntry == null) {
          newEntry = entry;
        } else if (entry.kind == EntryKind.revision && revisions.length < StudentDraft.maxRevisions) {
          revisions.add(entry);
        } else {
          extra.add(entry);
        }
      }
      next[current.studentId] = StudentDraft(
        studentId: current.studentId,
        name: current.name,
        riwaya: current.riwaya,
        unit: current.unit,
        attendance: Attendance.parse(line['attendance'] as String? ?? 'PRESENT'),
        teacherNote: line['teacherNote'] as String?,
        privateNote: line['privateNote'] as String?,
        // A saved session without a NEW keeps the (unrated, unsent) suggestion.
        newEntry: newEntry ?? current.newEntry,
        revisions: List.unmodifiable(revisions),
        extraEntries: List.unmodifiable(extra),
        suggestedRevision: current.suggestedRevision,
        suggestedNew: current.suggestedNew,
        suggestedNewLabel: current.suggestedNewLabel,
        suggestedRevisionLabel: current.suggestedRevisionLabel,
      );
    }
    return SessionDraft(
      sessionId: sessionId,
      classId: classId,
      subjectId: subjectId,
      date: date,
      quran: quran,
      order: order,
      students: Map.unmodifiable(next),
      note: body['note'] as String?,
      droppedLines: List.unmodifiable(dropped),
    );
  }

  /// The exact `SessionCommand` JSON of `PUT /institutions/{iid}/sessions/{id}`.
  Map<String, Object?> toBody() => {
        'classId': classId,
        'subjectId': subjectId,
        'date': date,
        'note': note,
        'students': [
          for (final id in order) students[id]!.toJson(quran: quran),
        ],
      };
}
