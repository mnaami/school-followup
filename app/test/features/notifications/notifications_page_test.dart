import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/ui/states.dart';

import '../auth/auth_harness.dart';
import '../children/children_fixtures.dart';
import 'notifications_fixtures.dart';

void main() {
  testWidgets('listsNewestFirstUnreadBold', (tester) async {
    final backend = notifiedParent([
      notificationJson(
        'n1',
        createdAt: DateTime.utc(2026, 12, 19, 8),
        title: 'جديد',
      ),
      notificationJson(
        'n2',
        createdAt: DateTime.utc(2026, 12, 18, 20),
        title: 'مقروء',
        read: true,
      ),
      notificationJson(
        'n3',
        createdAt: DateTime.utc(2026, 12, 10, 9),
        title: 'قديم',
        body: 'سطر\n' * 6,
      ),
    ]);
    await startApp(
      tester,
      '/notifications',
      backend: backend,
      refreshToken: 'r1',
      overrides: fixedClock,
    );

    expect(find.text('الإشعارات'), findsWidgets);
    final y1 = tester.getTopLeft(find.byKey(const Key('notification-n1'))).dy;
    final y2 = tester.getTopLeft(find.byKey(const Key('notification-n2'))).dy;
    final y3 = tester.getTopLeft(find.byKey(const Key('notification-n3'))).dy;
    expect(y1, lessThan(y2));
    expect(y2, lessThan(y3));

    FontWeight? weight(String t) =>
        tester.widget<Text>(find.text(t)).style?.fontWeight;
    expect(weight('جديد'), FontWeight.bold);
    expect(weight('مقروء'), isNot(FontWeight.bold));
    expect(find.byKey(const Key('unreadDot-n1')), findsOneWidget);
    expect(find.byKey(const Key('unreadDot-n2')), findsNothing);
    expect(find.byKey(const Key('unreadDot-n3')), findsOneWidget);

    expect(find.text('اليوم'), findsOneWidget);
    expect(find.text('أمس'), findsOneWidget);
    expect(find.text('2026-12-10'), findsOneWidget);
    final longBody = tester.widget<Text>(find.textContaining('سطر'));
    expect(longBody.maxLines, 3);
  });

  testWidgets('empty state', (tester) async {
    await startApp(
      tester,
      '/notifications',
      backend: notifiedParent([]),
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(find.byKey(const Key('notificationsEmpty')), findsOneWidget);
  });

  testWidgets('notificationsEmptyState', (tester) async {
    await startApp(
      tester,
      '/notifications',
      backend: notifiedParent([]),
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(
      find.descendant(
        of: find.byType(EmptyState),
        matching: find.text('لا إشعارات بعد'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapMarksReadAndOpensChild', (tester) async {
    final backend = notifiedParent([
      notificationJson('n1', createdAt: DateTime.utc(2026, 12, 19, 8)),
    ]);
    final h = await startApp(
      tester,
      '/notifications',
      backend: backend,
      refreshToken: 'r1',
      overrides: fixedClock,
    );

    await tapAndWait(tester, find.byKey(const Key('notification-n1')));

    expect(h.backend.callsTo('/api/v1/me/notifications/n1/read'), hasLength(1));
    expect(h.backend.notifications.single['readAt'], isNotNull);
    expect(h.topLocation, '/children/s1');
    expect(find.byKey(const Key('percentBar')), findsOneWidget);
  });

  testWidgets('markAllRead', (tester) async {
    final backend = notifiedParent([
      notificationJson('n1', createdAt: DateTime.utc(2026, 12, 19, 8)),
      notificationJson('n2', createdAt: DateTime.utc(2026, 12, 18, 8)),
    ]);
    final h = await startApp(
      tester,
      '/notifications',
      backend: backend,
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(find.byKey(const Key('unreadDot-n1')), findsOneWidget);

    await tapAndWait(tester, find.text('تحديد الكل كمقروء'));

    expect(
      h.backend.callsTo('/api/v1/me/notifications/read-all'),
      hasLength(1),
    );
    expect(find.byKey(const Key('unreadDot-n1')), findsNothing);
    expect(find.byKey(const Key('unreadDot-n2')), findsNothing);
    expect(find.byKey(const Key('markAllRead')), findsNothing, reason: 'nothing left to mark');
  });

  testWidgets('no mark-all action without unread notifications', (tester) async {
    await startApp(tester, '/notifications', backend: notifiedParent([]), refreshToken: 'r1', overrides: fixedClock);
    expect(find.byKey(const Key('markAllRead')), findsNothing, reason: 'empty inbox');

    await tester.pumpWidget(const SizedBox());
    await startApp(
      tester,
      '/notifications',
      backend: notifiedParent([notificationJson('n1', createdAt: DateTime.utc(2026, 12, 19, 8), read: true)]),
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(find.byKey(const Key('notification-n1')), findsOneWidget);
    expect(find.byKey(const Key('markAllRead')), findsNothing, reason: 'all read');
  });

  testWidgets('a nested scroll near its end does not load more', (tester) async {
    final start = DateTime.utc(2026, 12, 19, 8);
    final backend = notifiedParent([
      for (var i = 0; i < 40; i++)
        notificationJson('n$i', createdAt: start.subtract(Duration(hours: i)), read: true),
    ]);
    await startApp(tester, '/notifications', backend: backend, refreshToken: 'r1', overrides: fixedClock);
    final before = backend.notificationQueries.length;
    _nestedScrollEndsNearTheBottom(tester);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(backend.notificationQueries, hasLength(before));
  });

  testWidgets('loadsMoreOnScroll', (tester) async {
    final start = DateTime.utc(2026, 12, 19, 8);
    final backend = notifiedParent([
      for (var i = 0; i < 40; i++)
        notificationJson(
          'n$i',
          createdAt: start.subtract(Duration(hours: i)),
          read: true,
        ),
    ]);
    await startApp(
      tester,
      '/notifications',
      backend: backend,
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(
      backend.notificationQueries.where(
        (q) => '${q['before'] ?? ''}'.isNotEmpty,
      ),
      isEmpty,
    );
    expect(find.byKey(const Key('notification-n39')), findsNothing);

    final lastOfFirstPage = DateTime.parse(
      backend.notifications[29]['createdAt']! as String,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -20000));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -20000));
    await tester.pumpAndSettle();

    final paged = backend.notificationQueries
        .where((q) => '${q['before'] ?? ''}'.isNotEmpty)
        .toList();
    expect(paged, hasLength(1));
    expect(DateTime.parse(paged.single['before'] as String), lastOfFirstPage);
    expect(find.byKey(const Key('notification-n39')), findsOneWidget);
  });

  testWidgets('otherUsersNotificationsNotShownAfterSwitch', (tester) async {
    final backend = notifiedParent([
      notificationJson(
        'a1',
        createdAt: DateTime.utc(2026, 12, 19, 8),
        title: 'إشعار أحمد',
      ),
    ]);
    final h = await startApp(
      tester,
      '/notifications',
      backend: backend,
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    expect(find.text('إشعار أحمد'), findsOneWidget);

    await tester.runAsync(
      () => h.container.read(authControllerProvider.notifier).logout(),
    );
    await tester.pumpAndSettle();
    expect(find.text('إشعار أحمد'), findsNothing);

    // Another user signs in on the same device; the old rows are gone.
    backend
      ..me = {...backend.me, 'id': 'u2', 'displayName': 'ثان'}
      ..notifications = [
        notificationJson(
          'b1',
          createdAt: DateTime.utc(2026, 12, 19, 8),
          title: 'إشعار بلال',
        ),
      ];
    await tester.runAsync(
      () => h.container
          .read(authControllerProvider.notifier)
          .login('b@example.com', 'x'),
    );
    h.router.go('/notifications');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    expect(find.text('إشعار أحمد'), findsNothing);
    expect(find.text('إشعار بلال'), findsOneWidget);
  });

  testWidgets('marking read while a page loads keeps paging working', (
    tester,
  ) async {
    final start = DateTime.utc(2026, 12, 19, 8);
    final backend = notifiedParent([
      for (var i = 0; i < 70; i++)
        notificationJson('n$i', createdAt: start.subtract(Duration(hours: i))),
    ])..notificationsPageGate = Completer<void>();
    await startApp(
      tester,
      '/notifications',
      backend: backend,
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    // Reaching the end starts the second page, which the fake holds back.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -20000));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(backend.notificationQueries, hasLength(2));

    // (No pumpAndSettle: the paging spinner animates.)
    await tester.tap(find.byKey(const Key('markAllRead')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(backend.callsTo('/api/v1/me/notifications/read-all'), hasLength(1));
    backend.notificationsPageGate!.complete();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    // The page arrived, the spinner is gone, and read marks were kept.
    expect(
      find.byType(CircularProgressIndicator, skipOffstage: false),
      findsNothing,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -20000));
    await tester.pumpAndSettle();
    // Rows are taller in cards: the last of the second page may sit above the
    // screen once the end is reached.
    await tester.scrollUntilVisible(
      find.byKey(const Key('notification-n59')),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('notification-n59')), findsOneWidget);
    expect(find.byKey(const Key('unreadDot-n59')), findsNothing);

    // A further page still loads (the guard is not stuck).
    backend.notificationsPageGate = null;
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -20000));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -20000));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('notification-n69')), findsOneWidget);
  });

  testWidgets('two children from one session each open their own page', (
    tester,
  ) async {
    final at = DateTime.utc(2026, 12, 19, 8);
    final backend =
        parentBackend([
            childJson('s1', 'يوسف', 'بن علي'),
            childJson('s2', 'مريم', 'بن علي'),
          ])
          ..notifications = [
            notificationJson(
              'n1',
              createdAt: at,
              studentId: 's1',
              title: 'يوسف',
            ),
            notificationJson(
              'n2',
              createdAt: at.subtract(const Duration(seconds: 1)),
              studentId: 's2',
              title: 'مريم',
            ),
          ];
    final h = await startApp(
      tester,
      '/notifications',
      backend: backend,
      refreshToken: 'r1',
      overrides: fixedClock,
    );
    await tapAndWait(tester, find.byKey(const Key('notification-n2')));
    expect(h.topLocation, '/children/s2');
    expect(backend.callsTo('/api/v1/me/children/s2/progress'), isNotEmpty);
    expect(backend.callsTo('/api/v1/me/children/s1/progress'), isEmpty);
  });
}

void _nestedScrollEndsNearTheBottom(WidgetTester tester) {
  // From inside a row: it crosses the page's own viewport, so its depth is 1.
  final inside = tester.element(find.byKey(const Key('notification-n0')));
  ScrollUpdateNotification(
    metrics: FixedScrollMetrics(
      minScrollExtent: 0,
      maxScrollExtent: 100,
      pixels: 100,
      viewportDimension: 50,
      axisDirection: AxisDirection.right,
      devicePixelRatio: 1,
    ),
    context: inside,
    scrollDelta: 10,
  ).dispatch(inside);
}
