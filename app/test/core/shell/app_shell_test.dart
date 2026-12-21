import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/app_theme_mode.dart';
import 'package:school_followup/core/ui/tokens.dart';

import '../../features/auth/auth_harness.dart';
import '../../features/children/children_fixtures.dart';
import '../../features/home/home_fixtures.dart';
import '../../features/notifications/notifications_fixtures.dart';
import '../../l10n/main_screens.dart';
import '../fake_backend.dart';

List<Map<String, Object?>> _unread(int n) => [
  for (var i = 0; i < n; i++)
    notificationJson('n$i', createdAt: DateTime.utc(2026, 12, 19, 8).subtract(Duration(minutes: i))),
];

const _staffPrefs = <String, Object>{'current_institution_id': 'i1', 'current_institution_user': 'u1'};

Future<Harness> _start(WidgetTester tester, FakeBackend backend, {Map<String, Object> prefs = const {}}) async {
  final h = await startApp(tester, '/', backend: backend, refreshToken: 'r1', prefs: prefs, overrides: fixedClock);
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await tester.pumpAndSettle();
  return h;
}

Finder _tab(String name) => find.byKey(Key('tab-$name'));

Finder _badgeText(String text) => find.descendant(of: find.byKey(const Key('unreadBadge')), matching: find.text(text));

void _expectTabs(List<String> visible) {
  for (final t in ['home', 'classes', 'members', 'notifications', 'more']) {
    expect(_tab(t), visible.contains(t) ? findsOneWidget : findsNothing, reason: 'tab-$t');
  }
}

void main() {
  testWidgets('teacherSeesFourTabs', (tester) async {
    await _start(tester, staffBackend(), prefs: _staffPrefs);
    expect(find.byType(NavigationBar), findsOneWidget);
    _expectTabs(['home', 'classes', 'notifications', 'more']);
  });

  testWidgets('parentSeesThreeTabs', (tester) async {
    await _start(tester, parentBackend([childJson('s1', 'يوسف', 'بن علي')]));
    _expectTabs(['home', 'notifications', 'more']);
  });

  testWidgets('adminSeesFiveTabsIncludingNotifications', (tester) async {
    final backend = staffBackend(
      roles: ['ADMIN'],
      home: homeJson(admin: adminSectionJson()),
    );
    await _start(tester, backend, prefs: _staffPrefs);
    _expectTabs(['home', 'classes', 'members', 'notifications', 'more']);
  });

  testWidgets('unreadBadgeShowsCountAndCaps99', (tester) async {
    await _start(tester, notifiedParent(_unread(3)));
    expect(_badgeText('3'), findsOneWidget);
    expect(find.descendant(of: _tab('notifications'), matching: find.byKey(const Key('unreadBadge'))), findsOneWidget);

    await tapAndWait(tester, _tab('notifications'));
    expect(find.byKey(const Key('markAllRead')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _start(tester, notifiedParent(_unread(120)));
    expect(_badgeText('99+'), findsOneWidget);

    // Nothing unread: the tab stays, without a badge.
    await tester.pumpWidget(const SizedBox());
    await _start(tester, notifiedParent([]));
    expect(_tab('notifications'), findsOneWidget);
    expect(find.byKey(const Key('unreadBadge')), findsNothing);

    // A staff member's count comes from the institution home.
    await tester.pumpWidget(const SizedBox());
    await _start(
      tester,
      staffBackend(home: homeJson(teacher: teacherSectionJson(), unread: 2)),
      prefs: _staffPrefs,
    );
    expect(_badgeText('2'), findsOneWidget);
  });

  testWidgets('unreadBadgeSemanticsLabel', (tester) async {
    await _start(tester, notifiedParent(_unread(3)));
    expect(find.bySemanticsLabel('الإشعارات، 3 غير مقروءة'), findsOneWidget);
  });

  testWidgets('resumeRefreshesBadge', (tester) async {
    final backend = notifiedParent(_unread(1));
    await _start(tester, backend);
    expect(_badgeText('1'), findsOneWidget);
    final before = backend.callsTo('/api/v1/me/home').length;

    // Two more arrive while the app is in the background.
    backend.notifications = _unread(3);
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    expect(backend.callsTo('/api/v1/me/home').length, greaterThan(before));
    expect(_badgeText('3'), findsOneWidget);
  });

  testWidgets('userSwitchResetsBadge', (tester) async {
    final backend = parentBackend([childJson('s1', 'يوسف', 'بن علي')], userId: 'uA')..notifications = _unread(3);
    final h = await _start(tester, backend);
    expect(_badgeText('3'), findsOneWidget);

    // A signs out on the shared device…
    await tapAndWait(tester, _tab('more'));
    await tapAndWait(tester, find.byKey(const Key('moreLogout')));
    expect(h.location, '/login');
    expect(find.byType(NavigationBar), findsNothing);

    // …and B, with one unread, signs in: never a frame of A's count.
    backend
      ..me = {...backend.me, 'id': 'uB', 'childrenCount': 1}
      ..notifications = _unread(1);
    await tester.enterText(find.byKey(const Key('email')), 'b@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'password1');
    await tester.tap(find.byKey(const Key('submit')));
    for (var i = 0; i < 40 && _badgeText('1').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      expect(_badgeText('3'), findsNothing, reason: 'frame $i shows the previous user\'s count');
    }
    await tester.pumpAndSettle();
    // Walkthrough fix 1: the next user may be someone else, so any sign-in
    // lands on the home, never on the tab where the sign-out happened.
    expect(h.location, '/', reason: 'a sign-in after a sign-out lands on the home');
    expect(_badgeText('1'), findsOneWidget);
  });

  testWidgets('tabTapNavigates', (tester) async {
    final h = await _start(tester, staffBackend(), prefs: _staffPrefs);
    expect(h.location, '/');

    await tapAndWait(tester, _tab('classes'));
    expect(h.location, '/i/i1/classes');
    await tapAndWait(tester, _tab('notifications'));
    expect(h.location, '/notifications');
    await tapAndWait(tester, _tab('more'));
    expect(h.location, '/more');
    await tapAndWait(tester, _tab('home'));
    expect(h.location, '/');
  });

  testWidgets('the active tab is known by its color alone, in both themes', (tester) async {
    final h = await _start(tester, staffBackend(), prefs: _staffPrefs);
    for (final (mode, p) in [(ThemeMode.light, AppPalette.day), (ThemeMode.dark, AppPalette.night)]) {
      await h.container.read(appThemeModeProvider.notifier).choose(mode);
      await tester.pumpAndSettle();
      Color? iconOf(String tab) {
        final icon = find.descendant(of: _tab(tab), matching: find.byType(Icon)).first;
        return IconTheme.of(tester.element(icon)).color;
      }

      Color? labelOf(String text) => tester
          .renderObject<RenderParagraph>(find.descendant(of: find.byType(NavigationBar), matching: find.text(text)))
          .text
          .style!
          .color;
      expect(iconOf('home'), p.accent);
      expect(labelOf('الرئيسية'), p.accent);
      expect(iconOf('more'), p.inkMuted);
      expect(labelOf('المزيد'), p.inkMuted);
      expect(
        Theme.of(tester.element(find.byType(NavigationBar))).navigationBarTheme.indicatorColor,
        Colors.transparent,
      );
      final edge = tester.widget<DecoratedBox>(find.byKey(const Key('bottomBarEdge')));
      expect(((edge.decoration as BoxDecoration).border! as Border).top, p.cardSide);
      expect(tester.getSize(_tab('home')).height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('five English labels stay on one line at 360 dp and 1.3', (tester) async {
    await loadUiFont();
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final (path, backend, _) = mainScreens.firstWhere((s) => s.$1 == '/more');
    await openScreen(tester, path, backend);
    for (final label in ['Home', 'Classes', 'Members', 'Notifications', 'More']) {
      final text = find.descendant(of: find.byType(NavigationBar), matching: find.text(label));
      expect(tester.getSize(text).height, lessThan(22), reason: label);
    }
  });
}
