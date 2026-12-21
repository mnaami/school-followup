import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/quran/quran_structure.dart';
import 'package:school_followup/features/recording/domain/recording_draft.dart';

SessionDraft _draft({bool quran = true}) {
  var n = 0;
  return SessionDraft.fresh(
    classId: 'c1',
    subjectId: 'q',
    date: '2026-12-18',
    quran: quran,
    newId: () => 'id${n++}',
    rows: const [
      TemplateRow(studentId: 'a', name: 'أ', riwaya: Riwaya.warsh, unit: TrackingUnit.small, suggestedNew: (10, 20)),
      TemplateRow(studentId: 'b', name: 'ب', riwaya: Riwaya.hafs, unit: TrackingUnit.small),
    ],
  );
}

void main() {
  test('a change keeps the other students and the order identical (rows rebuild alone)', () {
    final d = _draft();
    final next = d.updateStudent('a', (s) => s.copyWith(newEntry: s.newEntry!.toggleRating('L1')));
    expect(identical(next.students['b'], d.students['b']), isTrue);
    expect(identical(next.order, d.order), isTrue);
    expect(identical(next.students['a'], d.students['a']), isFalse);
  });

  test('the body is the exact SessionCommand shape', () {
    final d = _draft()
        .updateStudent('a', (s) => s.copyWith(newEntry: s.newEntry!.toggleRating('L1')))
        .updateStudent('b', (s) => s.copyWith(clearNotes: true, teacherNote: '  ', privateNote: 'خاص'))
        .withNote(' ');
    expect(d.toBody(), {
      'classId': 'c1',
      'subjectId': 'q',
      'date': '2026-12-18',
      'note': null,
      'students': [
        {
          'studentId': 'a',
          'attendance': 'PRESENT',
          'teacherNote': null,
          'privateNote': null,
          'entries': [
            {
              'id': 'id0',
              'kind': 'NEW',
              'fromIdx': 10,
              'toIdx': 20,
              'ratingLevelId': 'L1',
              'mistakesNote': null,
              'privateNote': null,
            },
          ],
        },
        {'studentId': 'b', 'attendance': 'PRESENT', 'teacherNote': null, 'privateNote': 'خاص', 'entries': <Object?>[]},
      ],
    });
  });

  test('a GENERAL subject has no Quran entries at all', () {
    final d = _draft(quran: false);
    expect(d.students['a']!.newEntry, isNull);
  });

  test('reopening keeps entries this screen cannot show and drops students not in the template', () {
    Map<String, Object?> e(String id, String kind) =>
        {'id': id, 'kind': kind, 'fromIdx': 1, 'toIdx': 2, 'ratingLevelId': 'L1'};
    final d = _draft().loadSaved('s9', {
      'note': 'ن',
      'students': [
        {
          'studentId': 'a',
          'attendance': 'EXCUSED',
          'entries': [e('n1', 'NEW'), e('n2', 'NEW'), e('r1', 'REVISION'), e('r2', 'REVISION'), e('r3', 'REVISION'), e('r4', 'REVISION')],
        },
        {'studentId': 'gone', 'attendance': 'PRESENT', 'entries': <Object?>[]},
      ],
    });
    final a = d.students['a']!;
    expect(d.sessionId, 's9');
    expect(a.attendance, Attendance.excused);
    expect(a.newEntry!.id, 'n1');
    expect(a.revisions.map((r) => r.id), ['r1', 'r2', 'r3']);
    expect(a.extraEntries.map((r) => r.id), ['n2', 'r4']);
    expect(a.canAddRevision, isFalse);

    final back = d.updateStudent('a', (s) => s.copyWith(attendance: Attendance.present)).toBody();
    final lines = (back['students'] as List).cast<Map<String, Object?>>();
    expect((lines.first['entries'] as List).map((e) => (e as Map)['id']), ['n1', 'r1', 'r2', 'r3', 'n2', 'r4']);
    expect(d.droppedLines.single['studentId'], 'gone');
    expect(lines.map((l) => l['studentId']), ['a', 'b'], reason: 'the server would refuse the whole session');
  });

  test('doneCountRules', () {
    final d = _draft();
    expect(d.doneCount, 0, reason: 'present without a rated entry on QURAN is not done');
    final absent = d.updateStudent('b', (s) => s.copyWith(attendance: Attendance.absent));
    expect(absent.doneCount, 1, reason: 'absent is done');
    final excused = d.updateStudent('b', (s) => s.copyWith(attendance: Attendance.excused));
    expect(excused.doneCount, 1, reason: 'excused is done');
    final late = d.updateStudent('b', (s) => s.copyWith(attendance: Attendance.late));
    expect(late.doneCount, 0, reason: 'late still recites');
    final rated = d.updateStudent('a', (s) => s.copyWith(newEntry: s.newEntry!.toggleRating('L1')));
    expect(rated.doneCount, 1, reason: 'a rated NEW entry is done');
    final revision = d.updateStudent(
      'b',
      (s) => s.copyWith(revisions: [
        const DraftEntry(id: 'r', kind: EntryKind.revision, fromIdx: 1, toIdx: 2, ratingLevelId: 'L2'),
      ]),
    );
    expect(revision.doneCount, 1, reason: 'a rated REVISION entry is done');
    expect(_draft(quran: false).doneCount, 2, reason: 'a GENERAL subject: everyone is done');
  });
}
