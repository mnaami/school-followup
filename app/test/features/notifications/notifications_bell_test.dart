import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/api.dart';

import '../auth/auth_harness.dart';
import 'notifications_fixtures.dart';

List<Map<String, Object?>> _unread(int n) => [
  for (var i = 0; i < n; i++)
    notificationJson(
      'n$i',
      createdAt: DateTime.utc(2026, 12, 19, 8).subtract(Duration(minutes: i)),
    ),
];

void main() {
  testWidgets('bellShowsCountAndCaps99', (tester) async {
    await startApp(
      tester,
      '/children',
      backend: notifiedParent(_unread(3)),
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(find.byKey(const Key('bell')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('bell')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('الإشعارات، 3 غير مقروءة'), findsOneWidget);

    await tapAndWait(tester, find.byKey(const Key('bell')));
    expect(find.byKey(const Key('markAllRead')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await startApp(
      tester,
      '/children',
      backend: notifiedParent(_unread(120)),
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('bell')),
        matching: find.text('99+'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('bell is hidden without children or unread', (tester) async {
    // A staff member: no children, nothing unread.
    await startApp(
      tester,
      '/institutions',
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(find.byKey(const Key('bell')), findsNothing);

    // A parent with no unread keeps the bell, without a badge.
    await tester.pumpWidget(const SizedBox());
    await startApp(
      tester,
      '/children',
      backend: notifiedParent([]),
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(find.byKey(const Key('bell')), findsOneWidget);
    expect(find.byKey(const Key('bellBadge')), findsNothing);
  });

  testWidgets('a staff member with unread notifications sees the bell', (
    tester,
  ) async {
    final backend = notifiedParent(_unread(2))
      ..me = {...notifiedParent([]).me, 'childrenCount': 0};
    await startApp(
      tester,
      '/institutions',
      backend: backend,
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('bell')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the child page has the bell too', (tester) async {
    await startApp(
      tester,
      '/children/s1',
      backend: notifiedParent(_unread(1)),
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(find.byKey(const Key('bell')), findsOneWidget);
  });

  testWidgets('resumeRefreshesCount', (tester) async {
    final backend = notifiedParent(_unread(1));
    final h = await startApp(
      tester,
      '/children',
      backend: backend,
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('bell')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    final before = backend.notificationQueries.length;

    // Two more arrive while the app is in the background.
    backend.notifications = _unread(3);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    expect(backend.notificationQueries.length, greaterThan(before));
    expect(
      find.descendant(
        of: find.byKey(const Key('bell')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    expect(h.container.read(dioProvider), isNotNull);
  });
}
