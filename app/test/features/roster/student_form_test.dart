import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart' hide Finder;
import 'package:school_followup/core/time/institution_today.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';

Future<void> _open(WidgetTester tester, String id, String menuKey) async {
  await tester.tap(find.byKey(Key('studentMenu-$id')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('$menuKey-$id')));
  await tester.pumpAndSettle();
}

/// Scrolls until [f] can be tapped: under a large title, `ensureVisible`
/// can leave it under the pinned bar or below the screen.
Future<void> _reach(WidgetTester tester, Finder f) async {
  await tester.dragUntilVisible(f.hitTestable(), find.byType(CustomScrollView), const Offset(0, -100));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('studentFormValidatesRequired', (tester) async {
    final h = await startApp(
      tester,
      '/i/i1/classes/c1/students/new',
      refreshToken: 'r1',
    );

    await _reach(tester, find.byKey(const Key('studentSave')));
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
      await _reach(tester, find.byKey(const Key('studentSave')));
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
    await _reach(tester, find.byKey(const Key('studentSave')));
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
      // 23:30 UTC is already the next day in Africa/Algiers (UTC+1).
      overrides: [
        clockProvider.overrideWithValue(
          () => DateTime.utc(2026, 12, 19, 23, 30),
        ),
      ],
    );
    await _open(tester, 's1', 'move');

    // The picker offers no day after the institution's today.
    await tester.tap(find.byKey(const Key('moveDate')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<CalendarDatePicker>(find.byType(CalendarDatePicker))
          .lastDate,
      DateTime(2026, 12, 20), // Algiers is already on the 20th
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
      db: Future.value(db),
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
      db: Future.value(db),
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
        'لا يمكنك تعديل نقطة البداية إلا إذا كنت مشرفًا أو معلّم حلقة الطالب',
      ),
      findsOneWidget,
    );
  });

  group('baseline clearing', () {
    Future<Harness> openBaseline(WidgetTester tester) async {
      final h = await startApp(tester, '/i/i1/classes/c1', refreshToken: 'r1');
      await _open(tester, 's1', 'baseline');
      return h;
    }

    int baselineCalls(Harness h) =>
        h.backend.calls.where((c) => c.path.endsWith('/s1/baseline')).length;

    testWidgets('an untouched sheet cannot be saved', (tester) async {
      final h = await openBaseline(tester);
      final save = tester.widget<FilledButton>(
        find.descendant(
          of: find.byKey(const Key('baselineSave')),
          matching: find.byType(FilledButton),
        ),
      );
      expect(save.onPressed, isNull);
      expect(baselineCalls(h), 0);
    });

    testWidgets('clearing asks for confirmation then sends an empty replace', (
      tester,
    ) async {
      final h = await openBaseline(tester);
      await tester.tap(find.byKey(const Key('baselineClear')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'سيتم حذف نقطة البداية المسجلة لهذا الطالب ولا يمكن التراجع عن ذلك.',
        ),
        findsOneWidget,
      );
      await tapAndWait(tester, find.byKey(const Key('clearYes')));

      final posts = h.backend.calls
          .where((c) => c.path.endsWith('/s1/baseline'))
          .toList();
      expect(posts, hasLength(1));
      expect((posts.single.body as Map)['ranges'], isEmpty);
    });

    testWidgets('cancelling the confirmation sends nothing', (tester) async {
      final h = await openBaseline(tester);
      await tester.tap(find.byKey(const Key('baselineClear')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('clearNo')));
      await tester.pumpAndSettle();
      expect(baselineCalls(h), 0);
    });
  });

  testWidgets('changing the riwaya clears the target range', (tester) async {
    final db = await databaseFactoryMemory.openDatabase('target-clear');
    await startApp(
      tester,
      '/i/i1/classes/c1/students/new',
      refreshToken: 'r1',
      db: Future.value(db),
    );
    await _reach(tester, find.byKey(const Key('targetPick')));
    await tester.tap(find.byKey(const Key('targetPick')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('range-confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('targetClear')), findsOneWidget);

    await _reach(tester, find.byKey(const Key('riwaya')));
    await tester.tap(find.byKey(const Key('riwaya')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفص').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('targetClear')), findsNothing);
  });
}
