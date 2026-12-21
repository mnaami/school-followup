import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';

Map<String, Object?> _row(
  String id,
  String first,
  String last, {
  int streak = 0,
  int absent = 0,
  int revs = 0,
}) => {
  'studentId': id,
  'firstName': first,
  'lastName': last,
  'riwaya': 'WARSH',
  'percent': 0.0188,
  'reached': {'label': 'سورة الناس'},
  'lastResult': {'date': '2026-12-10', 'ratingLabel': 'ممتاز', 'kind': 'NEW'},
  'attendanceStreak': streak,
  'absentStreak': absent,
  'needsRevisionCount': revs,
  'presentLast30': 0,
  'absentLast30': 0,
  'followUp': null,
};

Future<(FakeBackend, Harness)> _open(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 1600);
  addTearDown(tester.view.reset);
  final backend = FakeBackend()
    ..overview = [
      _row('s1', 'يوسف', 'بن علي', streak: 4, revs: 2),
      _row('s2', 'مريم', 'حداد', absent: 3),
    ];
  final h = await startApp(
    tester,
    '/i/i1/classes/c1/overview',
    backend: backend,
    refreshToken: 'r1',
  );
  return (backend, h);
}

void main() {
  testWidgets('overviewRowsNavigateToStudent', (tester) async {
    final (backend, _) = await _open(tester);
    expect(find.text('يوسف بن علي'), findsOneWidget);
    expect(find.text('مريم حداد'), findsOneWidget);
    expect(find.text('1.9٪'), findsNWidgets(2));
    expect(find.text('ورش'), findsNWidgets(2));
    expect(find.text('ممتاز'), findsNWidgets(2));
    backend.progress = {
      'riwaya': 'WARSH',
      'direction': 'BACKWARD',
      'trackingUnit': 'SURAH',
      'percent': 0.5,
      'needsRevision': <Object?>[],
      'memorized': <Object?>[],
      'hizbs': [
        for (var n = 1; n <= 60; n++)
          {'number': n, 'memorizedFraction': 0.0, 'needsRevision': false},
      ],
    };
    await tester.tap(find.byKey(const Key('overviewRow-s1')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('overviewRow-s1')),
      findsNothing,
      reason: 'left the overview',
    );
    expect(find.byKey(const Key('percentBar')), findsOneWidget);
  });

  testWidgets('streaksShown', (tester) async {
    await _open(tester);
    expect(find.text('حضور متتالٍ: 4'), findsOneWidget);
    expect(find.text('غياب متتالٍ: 3'), findsOneWidget);
    expect(find.text('مراجعة: 2'), findsOneWidget);
    final warn = tester.widget<Text>(find.text('غياب متتالٍ: 3')).style?.color;
    final ok = tester.widget<Text>(find.text('حضور متتالٍ: 4')).style?.color;
    expect(warn, isNot(ok));
  });

  testWidgets('pull to refresh reloads the overview', (tester) async {
    final (backend, _) = await _open(tester);
    backend.overview = [_row('s3', 'خالد', 'سعدي')];
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('خالد سعدي'), findsOneWidget);
    expect(find.text('يوسف بن علي'), findsNothing);
  });

  testWidgets('a failed load shows retry and recovers', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
    final backend = FakeBackend()
      ..overview = [_row('s1', 'يوسف', 'بن علي')]
      ..forcedProblems['GET /api/v1/institutions/i1/classes/c1/overview'] = (
        status: 500,
        detail: 'boom',
      );
    await startApp(
      tester,
      '/i/i1/classes/c1/overview',
      backend: backend,
      refreshToken: 'r1',
    );
    await waitForLoad(tester);
    expect(find.byKey(const Key('loadError')), findsOneWidget);
    backend.forcedProblems.clear();
    await tester.tap(find.byKey(const Key('retry')));
    await tester.pumpAndSettle();
    expect(find.text('يوسف بن علي'), findsOneWidget);
  });

  testWidgets('empty class shows the empty state', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
    await startApp(tester, '/i/i1/classes/c1/overview', refreshToken: 'r1');
    expect(find.byKey(const Key('overviewEmpty')), findsOneWidget);
  });
}
