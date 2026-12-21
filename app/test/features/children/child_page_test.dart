import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/time/institution_today.dart';
import 'package:school_followup/core/ui/states.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';
import 'children_fixtures.dart';

Future<Harness> _open(WidgetTester tester, FakeBackend backend, [String sid = 's1']) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 3200);
  addTearDown(tester.view.reset);
  return startApp(tester, '/children/$sid', backend: backend, refreshToken: 'r1');
}

FakeBackend _backend() {
  final backend = parentBackend([childJson('s1', 'يوسف', 'بن علي')]);
  backend.childHistory['s1'] = [
    {
      'id': 'e1',
      'sessionId': 'ss1',
      'date': '2026-12-17',
      'kind': 'NEW',
      'fromIdx': 21,
      'toIdx': 25,
      'label': 'سورة التحريم 1-5',
      'ratingLabel': 'جيد',
      'ratingLevelId': 'L2',
      'mistakesNote': 'مد في الآية 3',
      // A leaked staff-only field must never be shown.
      'privateNote': 'سري للغاية',
    },
  ];
  backend.childAttendance['s1'] = [
    {
      'sessionId': 'ss1',
      'date': '2026-12-17',
      'subjectName': 'تحفيظ',
      'attendance': 'LATE',
      'teacherNote': 'أحسن اليوم',
      'privateNote': 'سري جدا',
    },
  ];
  return backend;
}

void main() {
  testWidgets('childPageShowsMistakesAndTeacherNoteNoPrivate', (tester) async {
    final backend = _backend();
    await _open(tester, backend);

    expect(find.text('يوسف بن علي'), findsWidgets);
    expect(find.text('25.0٪'), findsOneWidget);
    expect(find.text('سورة الملك'), findsOneWidget);
    expect(find.byKey(const Key('hizb-60')), findsOneWidget);
    expect(find.text('سورة الإخلاص'), findsOneWidget);
    expect(find.text('سورة التحريم 1-5'), findsOneWidget);
    expect(find.text('جيد'), findsOneWidget);
    expect(find.text('الأخطاء: مد في الآية 3'), findsOneWidget);
    expect(find.text('ملاحظة: أحسن اليوم'), findsOneWidget);
    expect(find.text('متأخر'), findsOneWidget);
    expect(find.textContaining('سري'), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
    // Only the parent endpoints are used.
    expect(backend.calls.where((c) => c.path.contains('/institutions/')), isEmpty);
  });

  testWidgets('childPageHasNoEditActions', (tester) async {
    await _open(tester, _backend());

    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byType(PopupMenuButton<String>), findsNothing);
    expect(find.byKey(const Key('studentParents')), findsNothing);
    expect(find.byIcon(Icons.edit), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });

  testWidgets('unlinked404ShowsMessage', (tester) async {
    final backend = _backend();
    final h = await _open(tester, backend, 's9');

    expect(find.text('لم يعد بإمكانك عرض هذا الطالب'), findsOneWidget);
    await tester.tap(find.byKey(const Key('backToChildren')));
    await tester.pumpAndSettle();
    expect(h.location, '/children');
    expect(find.text('يوسف بن علي'), findsOneWidget);
  });

  testWidgets('childPageRestyledKeepsNoEditActions', (tester) async {
    await _open(tester, _backend(), 's9');

    expect(
      find.descendant(
        of: find.byType(EmptyState),
        matching: find.text('لم يعد بإمكانك عرض هذا الطالب'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('backToChildren')), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byType(PopupMenuButton<String>), findsNothing);
    expect(find.byIcon(Icons.edit), findsNothing);
  });

  testWidgets('childPageLoadingShowsSkeleton', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 3200);
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      '/children/s1',
      backend: _backend(),
      refreshToken: 'r1',
      settle: false,
    );
    await tester.pump();

    expect(find.byType(SkeletonList), findsOneWidget);
    await waitForLoad(tester);
    expect(find.text('25.0٪'), findsOneWidget);
  });

  testWidgets('the child history reads its day headers relatively', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 3200);
    addTearDown(tester.view.reset);
    // The entry and attendance are on 2026-12-17; today is the next day.
    final now = DateTime(2026, 12, 18, 12).toUtc();
    await startApp(
      tester,
      '/children/s1',
      backend: _backend(),
      refreshToken: 'r1',
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    expect(find.text('أمس'), findsOneWidget);
    expect(find.text('2026-12-17'), findsNothing);
  });
}
