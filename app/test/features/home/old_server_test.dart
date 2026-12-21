import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/features/home/presentation/teacher_home.dart';

import '../../core/fake_backend.dart';
import '../children/children_fixtures.dart';
import '../roster/schedule_fixtures.dart' show openAt, textIn;
import 'home_fixtures.dart';

/// A server of the release before the class schedule (0.3.0) after a backend
/// rollback: none of the schedule fields exist in its JSON. The fake serves
/// these maps through the real Dio and JSON decoding path.
void main() {
  testWidgets('teacher home of 0.3.0: no expectedTodayCount, today or next', (tester) async {
    final teacher = teacherSectionJson(
      classes: [homeClassJson('c1', 'حلقة أ'), homeClassJson('c2', 'حلقة ب', recordedToday: true)],
      recordedTodayCount: 1,
    )..remove('expectedTodayCount');
    for (final c in teacher['classes']! as List) {
      (c as Map<String, Object?>)
        ..remove('today')
        ..remove('next');
    }
    await startHome(tester, staffBackend(home: homeJson(teacher: teacher)));

    expect(find.byType(TeacherHomeView), findsOneWidget);
    expect(find.text('1 من 2'), findsOneWidget, reason: 'expected falls back to the class count');
    final row = find.byKey(const Key('homeClass-c1'));
    expect(row, findsOneWidget);
    // The row's disc shows the class's first letter before its lines.
    expect(textIn(tester, row), 'ح | حلقة أ | 14 طالبًا · آخر حصة أمس | لم تُسجَّل اليوم', reason: 'as before the feature');
    expect(find.descendant(of: find.byKey(const Key('homeClass-c2')), matching: find.text('تمّ اليوم')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('parent home of 0.3.0: no nextClass', (tester) async {
    final b = parentBackend([childJson('s1', 'محمد', 'الأمين')]);
    b.childCards['s1'] = {
      'hizbMemorized': 37.0,
      'hizbTotal': 60,
      'percent': 0.62,
      'lastSessionDate': '2026-12-21',
      'attendanceRate30d': 0.95,
    };
    await startHome(tester, b, iid: null);
    final card = find.byKey(const Key('childCard-s1'));
    expect(card, findsOneWidget);
    expect(textIn(tester, card), contains('محمد'));
    expect(textIn(tester, card), isNot(contains('الحلقة القادمة')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('class page of 0.3.0: no schedule list', (tester) async {
    final b = FakeBackend();
    expect(b.classes[0].containsKey('schedule'), isFalse);
    await openAt(tester, '/i/i1/classes/c1', b);
    expect(find.text('القسم الأول'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
