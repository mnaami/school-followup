import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:school_followup/core/storage/local_db.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';

Future<void> _open(WidgetTester tester, String id, String menuKey) async {
  await tester.tap(find.byKey(Key('studentMenu-$id')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('$menuKey-$id')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('studentFormValidatesRequired', (tester) async {
    final h = await startApp(
      tester,
      '/i/i1/classes/c1/students/new',
      refreshToken: 'r1',
    );

    await tester.ensureVisible(find.byKey(const Key('studentSave')));
    await tapAndWait(tester, find.byKey(const Key('studentSave')));

    expect(find.text('هذا الحقل مطلوب'), findsNWidgets(2));
    expect(
      h.backend.calls.where(
        (c) => c.method == 'POST' && c.path.endsWith('/students'),
      ),
      isEmpty,
    );
  });

  testWidgets(
    'a new student is created in the class with the institution riwaya default',
    (tester) async {
      final h = await startApp(
        tester,
        '/i/i1/classes/c1/students/new',
        refreshToken: 'r1',
      );
      expect(find.text('حسب المؤسسة (ورش)'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('firstName')), 'عمر');
      await tester.enterText(find.byKey(const Key('lastName')), 'سعيدي');
      await tester.ensureVisible(find.byKey(const Key('studentSave')));
      await tapAndWait(tester, find.byKey(const Key('studentSave')));

      final post = h.backend.calls.singleWhere(
        (c) => c.method == 'POST' && c.path.endsWith('/students'),
      );
      final body = post.body as Map;
      expect(body['firstName'], 'عمر');
      expect(body['classId'], 'c1');
      expect(body['riwaya'], isNull);
      expect(h.topLocation, '/i/i1/classes/c1');
    },
  );

  testWidgets('riwayaLockedMessageShown', (tester) async {
    final backend = FakeBackend()
      ..forcedProblems['PUT /api/v1/institutions/i1/students/s1'] = (
        status: 400,
        detail: 'Riwaya cannot change after Quran entries are recorded',
      );
    await startApp(
      tester,
      '/i/i1/students/s1/edit',
      backend: backend,
      refreshToken: 'r1',
    );

    expect(find.widgetWithText(TextFormField, 'يوسف'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('studentSave')));
    await tapAndWait(tester, find.byKey(const Key('studentSave')));

    expect(
      find.text('لا يمكن تغيير الرواية بعد تسجيل حفظ لهذا الطالب'),
      findsOneWidget,
    );
  });

  testWidgets('moveClassRejectsFutureDate', (tester) async {
    final backend = FakeBackend()
      ..forcedProblems['POST /api/v1/institutions/i1/students/s1/move-class'] =
          (status: 400, detail: 'date must not be in the future');
    final h = await startApp(
      tester,
      '/i/i1/classes/c1',
      backend: backend,
      refreshToken: 'r1',
    );
    await _open(tester, 's1', 'move');

    // The picker itself offers no day after today.
    await tester.tap(find.byKey(const Key('moveDate')));
    await tester.pumpAndSettle();
    final today = DateUtils.dateOnly(DateTime.now());
    expect(
      tester
          .widget<CalendarDatePicker>(find.byType(CalendarDatePicker))
          .lastDate,
      today,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    // And a server rejection is shown in Arabic.
    await tester.tap(find.byKey(const Key('moveClass-c2')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('moveConfirm')));
    expect(find.text('لا يجوز اختيار تاريخ في المستقبل'), findsOneWidget);
    expect(
      h.backend.calls.where((c) => c.path.endsWith('/move-class')),
      hasLength(1),
    );
  });

  testWidgets('a student is moved to another class', (tester) async {
    final h = await startApp(tester, '/i/i1/classes/c1', refreshToken: 'r1');
    await _open(tester, 's1', 'move');
    expect(
      find.byKey(const Key('moveClass-c1')),
      findsNothing,
      reason: 'current class excluded',
    );
    await tester.tap(find.byKey(const Key('moveClass-c2')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('moveConfirm')));

    final post = h.backend.calls.singleWhere(
      (c) => c.path.endsWith('/s1/move-class'),
    );
    expect((post.body as Map)['classId'], 'c2');
    expect(find.text('يوسف بن علي'), findsNothing);
  });

  testWidgets('a student is deactivated after confirmation', (tester) async {
    final h = await startApp(tester, '/i/i1/classes/c1', refreshToken: 'r1');
    await _open(tester, 's2', 'deactivate');
    await tapAndWait(tester, find.byKey(const Key('deactivateYes')));

    expect(
      h.backend.calls.where(
        (c) => c.method == 'DELETE' && c.path.endsWith('/students/s2'),
      ),
      hasLength(1),
    );
  });

  testWidgets('baseline sheet saves ranges chosen with the range picker', (
    tester,
  ) async {
    final db = await databaseFactoryMemory.openDatabase('baseline-test');
    final h = await startApp(
      tester,
      '/i/i1/classes/c1',
      refreshToken: 'r1',
      overrides: [localDbProvider.overrideWithValue(Future.value(db))],
    );
    await _open(tester, 's1', 'baseline');
    expect(
      find.text('الحفظ يستبدل نقطة البداية السابقة بالكامل.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('baselineAdd')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('range-confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('baselineRange-0')), findsOneWidget);

    await tapAndWait(tester, find.byKey(const Key('baselineSave')));
    final post = h.backend.calls.singleWhere(
      (c) => c.path.endsWith('/s1/baseline'),
    );
    final ranges = (post.body as Map)['ranges'] as List;
    expect(ranges, hasLength(1));
    expect((ranges.single as Map)['fromIdx'], 1);
  });

  testWidgets('a 403 on the baseline is explained in Arabic', (tester) async {
    final backend = FakeBackend()
      ..forcedProblems['POST /api/v1/institutions/i1/students/s1/baseline'] = (
        status: 403,
        detail: 'Forbidden',
      );
    final db = await databaseFactoryMemory.openDatabase('baseline-403');
    await startApp(
      tester,
      '/i/i1/classes/c1',
      backend: backend,
      refreshToken: 'r1',
      overrides: [localDbProvider.overrideWithValue(Future.value(db))],
    );
    await _open(tester, 's1', 'baseline');
    await tester.tap(find.byKey(const Key('baselineAdd')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('range-confirm')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('baselineSave')));

    expect(
      find.text(
        'لا يمكنك تعديل نقطة البداية إلا إذا كنت مشرفًا أو معلّم قسم الطالب',
      ),
      findsOneWidget,
    );
  });
}
