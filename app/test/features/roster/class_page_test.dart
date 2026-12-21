import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/time/institution_today.dart';
import 'package:school_followup/core/ui/status_pill.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';

Map<String, Object?> _entry(
  String id,
  String first,
  String last, {
  double percent = 0,
  int present = 0,
  int absent = 0,
  String? followUp,
}) => {
  'studentId': id,
  'firstName': first,
  'lastName': last,
  'riwaya': 'WARSH',
  'percent': percent,
  'reached': null,
  'lastResult': null,
  'attendanceStreak': 0,
  'absentStreak': 0,
  'needsRevisionCount': 0,
  'presentLast30': present,
  'absentLast30': absent,
  'followUp': followUp,
};

Map<String, Object?> _session(
  String id,
  String date, {
  int present = 0,
  String? subjectId,
  String classId = 'c1',
}) => {
  'id': id,
  'classId': classId,
  'subjectId': subjectId ?? FakeBackend.quranSubjectId,
  'date': date,
  'teacherId': 'u1',
  'presentCount': present,
  'absentCount': 0,
  'entryCount': 0,
  'note': null,
};

Future<Harness> _open(
  WidgetTester tester,
  FakeBackend backend, {
  String iid = 'i1',
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 1200);
  addTearDown(tester.view.reset);
  return startApp(
    tester,
    '/i/$iid/classes/c1',
    backend: backend,
    refreshToken: 'r1',
    overrides: [
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 20, 9)),
    ],
  );
}

void main() {
  testWidgets('classHeaderAverageAndAttendance', (tester) async {
    final backend = FakeBackend()
      ..overview = [
        _entry('s1', 'يوسف', 'بن علي', percent: 0.4, present: 7, absent: 3),
        _entry('s2', 'مريم', 'حداد', percent: 0.6, present: 9, absent: 1),
      ];
    await _open(tester, backend);
    expect(find.text('متوسط الحفظ'), findsOneWidget);
    expect(find.text('30 حزبًا'), findsOneWidget);
    expect(find.text('الحضور (30 يومًا)'), findsOneWidget);
    expect(find.text('80٪'), findsOneWidget);
    // Ranked by percent: مريم (60%) above يوسف (40%), each with its hizb count.
    expect(
      tester.getTopLeft(find.byKey(const Key('student-s2'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('student-s1'))).dy),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('student-s2')),
        matching: find.text('36'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('student-s1')),
        matching: find.text('24'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('nullAttendanceShowsDash', (tester) async {
    final backend = FakeBackend()
      ..overview = [
        _entry('s1', 'يوسف', 'بن علي', percent: 0.1),
        _entry('s2', 'مريم', 'حداد', percent: 0.2),
      ];
    await _open(tester, backend);
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('followUpStudentShowsPill', (tester) async {
    final backend = FakeBackend()
      ..overview = [
        _entry('s1', 'يوسف', 'بن علي', percent: 0.1, followUp: 'ABSENT_TWICE'),
        _entry('s2', 'مريم', 'حداد', percent: 0.2),
      ];
    await _open(tester, backend);
    final pill = find.descendant(
      of: find.byKey(const Key('student-s1')),
      matching: find.byType(StatusPill),
    );
    expect(pill, findsOneWidget);
    expect(tester.widget<StatusPill>(pill).label, 'متابعة');
    expect(tester.widget<StatusPill>(pill).tone, PillTone.warn);
    expect(
      find.descendant(
        of: find.byKey(const Key('student-s2')),
        matching: find.byType(StatusPill),
      ),
      findsNothing,
    );
  });

  testWidgets('sessionsTabListsLast30Days', (tester) async {
    final backend = FakeBackend()
      ..sessionSummaries.addAll([
        _session('old', '2026-11-20', present: 5), // 30 days ago: outside
        _session('a', '2026-12-01', present: 3),
        _session(
          'b',
          '2026-12-19',
          present: 2,
          subjectId: FakeBackend.lessonSubjectId,
        ),
        _session('other', '2026-12-18', present: 9, classId: 'c2'),
      ]);
    await _open(tester, backend);
    await tester.tap(find.byKey(const Key('classTab-sessions')));
    await tester.pumpAndSettle();

    expect(backend.sessionListQueries.last, {
      'classId': 'c1',
      'from': '2026-11-21',
      'to': '2026-12-20',
    });
    expect(find.byKey(const Key('session-old')), findsNothing);
    expect(find.byKey(const Key('session-other')), findsNothing);
    expect(find.byKey(const Key('session-a')), findsOneWidget);
    expect(find.byKey(const Key('session-b')), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('session-b'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('session-a'))).dy),
      reason: 'newest first',
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('session-b')),
        matching: find.text('أمس · درس'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('session-b')),
        matching: find.text('حاضران'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('session-a')),
        matching: find.text('2026-12-01 · تحفيظ'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('student-s1')),
      findsNothing,
      reason: 'students tab hidden',
    );
  });

  testWidgets('the roster keys still work and record opens the record page', (
    tester,
  ) async {
    final h = await _open(tester, FakeBackend());
    expect(find.byKey(const Key('newStudent')), findsOneWidget);
    expect(find.byKey(const Key('student-s1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('studentMenu-s1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit-s1')), findsOneWidget);
    expect(find.byKey(const Key('move-s1')), findsOneWidget);
    expect(find.byKey(const Key('baseline-s1')), findsOneWidget);
    expect(find.byKey(const Key('deactivate-s1')), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل حصة'), findsOneWidget);
    await tester.tap(find.byKey(const Key('classRecord')));
    await tester.pumpAndSettle();
    expect(h.topLocation, '/i/i1/classes/c1/record');
  });

  testWidgets('a teacher may record too', (tester) async {
    await _open(tester, FakeBackend(), iid: 'i2');
    expect(find.byKey(const Key('classRecord')), findsOneWidget);
  });

  testWidgets('studentsEmptyStateOffersAdd', (tester) async {
    final backend = FakeBackend();
    backend.students.removeWhere((s) => s['classId'] == 'c1');
    final h = await _open(tester, backend);

    expect(find.byKey(const Key('studentsEmpty')), findsOneWidget);
    expect(find.text('إضافة طالب'), findsOneWidget);
    await tester.tap(find.byKey(const Key('emptyNewStudent')));
    await tester.pumpAndSettle();
    expect(h.topLocation, '/i/i1/classes/c1/students/new');
  });

  testWidgets('sessionsEmptyStateOffersRecord', (tester) async {
    final h = await _open(tester, FakeBackend());
    await tester.tap(find.byKey(const Key('classTab-sessions')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('classSessionsEmpty')), findsOneWidget);
    await tester.tap(find.byKey(const Key('emptyRecord')));
    await tester.pumpAndSettle();
    expect(h.topLocation, '/i/i1/classes/c1/record');
  });
}
