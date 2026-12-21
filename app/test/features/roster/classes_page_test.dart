import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:school_followup/core/ui/initial_avatar.dart';
import 'package:school_followup/core/ui/states.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';

void main() {
  testWidgets('classListShowsCounts', (tester) async {
    await startApp(tester, '/i/i1/classes', refreshToken: 'r1');

    expect(find.text('القسم الأول'), findsOneWidget);
    expect(find.text('القسم الثاني'), findsOneWidget);
    expect(find.text('عدد الطلاب: 2'), findsOneWidget);
    expect(find.text('عدد الطلاب: 0'), findsOneWidget);
    expect(find.byKey(const Key('record-c1')), findsOneWidget);
    expect(find.byKey(const Key('overview-c1')), findsOneWidget);
    expect(find.text('تسجيل حصة'), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('record-c1')));
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('recordSave')), findsOneWidget, reason: 'record page');
  });

  testWidgets('a class disc shows the letter of its own name, as the home does', (tester) async {
    await startApp(tester, '/i/i1/classes', refreshToken: 'r1');
    // «القسم الأول»: «ال» skipped, so «ق» and not the «ا» every class shared.
    final disc = find.descendant(
      of: find.byKey(const Key('class-c1')),
      matching: find.byType(InitialAvatar),
    );
    expect(
      find.descendant(of: disc, matching: find.text(classInitial('القسم الأول'))),
      findsOneWidget,
    );
    expect(classInitial('القسم الأول'), 'ق');
  });

  testWidgets('tapping a class opens its page', (tester) async {
    await startApp(tester, '/i/i1/classes', refreshToken: 'r1');
    await tester.tap(find.byKey(const Key('class-c1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('newStudent')), findsOneWidget);
    expect(find.byKey(const Key('student-s1')), findsOneWidget);
  });

  testWidgets('a teacher sees no admin actions', (tester) async {
    await startApp(tester, '/i/i2/classes', refreshToken: 'r1');
    expect(find.byKey(const Key('newClass')), findsNothing);
    expect(find.byKey(const Key('classMenu-c1')), findsNothing);
    expect(find.byKey(const Key('record-c1')), findsOneWidget);
  });

  testWidgets('only active TEACHER members are offered as teachers', (
    tester,
  ) async {
    final backend = FakeBackend();
    backend.members.addAll([
      {
        'membershipId': 'm3',
        'userId': 'u3',
        'displayName': 'موقوف',
        'email': 'x@e.com',
        'roles': ['TEACHER'],
        'status': 'DISABLED',
      },
      {
        'membershipId': 'm4',
        'userId': 'u4',
        'displayName': 'مشرف فقط',
        'email': 'y@e.com',
        'roles': ['ADMIN'],
        'status': 'ACTIVE',
      },
    ]);
    await startApp(
      tester,
      '/i/i1/classes',
      backend: backend,
      refreshToken: 'r1',
    );
    await tester.tap(find.byKey(const Key('classMenu-c2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('teachers-c2')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('teacher-u2')), findsOneWidget);
    expect(find.byKey(const Key('teacher-u3')), findsNothing);
    expect(find.byKey(const Key('teacher-u4')), findsNothing);
  });

  testWidgets('archiveWithStudentsShowsServerMessage', (tester) async {
    final backend = FakeBackend()
      ..forcedProblems['DELETE /api/v1/institutions/i1/classes/c1'] = (
        status: 409,
        detail: 'Class still has students',
      );
    await startApp(
      tester,
      '/i/i1/classes',
      backend: backend,
      refreshToken: 'r1',
    );

    await tester.tap(find.byKey(const Key('classMenu-c1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('archive-c1')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('archiveYes')));

    expect(
      find.text('لا يمكن أرشفة حلقة ما زال فيها طلاب. انقل الطلاب أولًا.'),
      findsOneWidget,
    );
    expect(find.text('القسم الأول'), findsOneWidget, reason: 'still listed');
  });

  testWidgets('an admin creates a class', (tester) async {
    final h = await startApp(tester, '/i/i1/classes', refreshToken: 'r1');
    await tester.tap(find.byKey(const Key('newClass')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('className')), 'قسم الفجر');
    await tapAndWait(tester, find.byKey(const Key('classSave')));

    final post = h.backend.calls.singleWhere(
      (c) => c.method == 'POST' && c.path.endsWith('/classes'),
    );
    expect((post.body as Map)['name'], 'قسم الفجر');
    expect(find.text('قسم الفجر'), findsOneWidget);
  });

  testWidgets('an admin assigns teachers from active TEACHER members', (
    tester,
  ) async {
    final h = await startApp(tester, '/i/i1/classes', refreshToken: 'r1');
    await tester.tap(find.byKey(const Key('classMenu-c2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('teachers-c2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('teacher-u2')));
    await tapAndWait(tester, find.byKey(const Key('teachersSave')));

    final put = h.backend.calls.singleWhere(
      (c) => c.method == 'PUT' && c.path.endsWith('/c2/teachers'),
    );
    expect((put.body as Map)['userIds'], ['u2']);
  });

  testWidgets('classesEmptyStateOffersCreate', (tester) async {
    final backend = FakeBackend()..classes.clear();
    await startApp(
      tester,
      '/i/i1/classes',
      backend: backend,
      refreshToken: 'r1',
    );

    expect(find.byKey(const Key('classesEmpty')), findsOneWidget);
    expect(find.text('لا حلقات بعد'), findsOneWidget);
    expect(find.text('إنشاء حلقة'), findsOneWidget);
    await tester.tap(find.byKey(const Key('emptyNewClass')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('className')), findsOneWidget);
  });

  testWidgets('a teacher with no classes is told so, with no create action', (
    tester,
  ) async {
    final backend = FakeBackend()..classes.clear();
    await startApp(
      tester,
      '/i/i2/classes',
      backend: backend,
      refreshToken: 'r1',
    );

    expect(find.text('لا حلقات بعد'), findsOneWidget);
    expect(find.byKey(const Key('emptyNewClass')), findsNothing);
  });

  testWidgets('classesLoadingShowsSkeleton', (tester) async {
    await startApp(tester, '/i/i1/classes', refreshToken: 'r1', settle: false);
    await tester.pump();

    expect(find.byType(SkeletonList), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await waitForLoad(tester);
    expect(find.text('القسم الأول'), findsOneWidget);
  });
}
