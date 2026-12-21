import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/auth/auth_controller.dart';

import '../auth/auth_harness.dart';

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('menu')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('admin menu lists switch, members, settings and logout', (tester) async {
    await startApp(tester, '/i/i1/classes', refreshToken: 'r1');
    await _openMenu(tester);
    expect(find.byKey(const Key('switchInstitution')), findsOneWidget);
    expect(find.byKey(const Key('menuMembers')), findsOneWidget);
    expect(find.byKey(const Key('menuSettings')), findsOneWidget);
    expect(find.byKey(const Key('logout')), findsOneWidget);
  });

  testWidgets('a teacher sees no members or settings entries', (tester) async {
    await startApp(tester, '/i/i2/classes', refreshToken: 'r1');
    await _openMenu(tester);
    expect(find.byKey(const Key('switchInstitution')), findsOneWidget);
    expect(find.byKey(const Key('menuMembers')), findsNothing);
    expect(find.byKey(const Key('menuSettings')), findsNothing);
    expect(find.byKey(const Key('logout')), findsOneWidget);
  });

  testWidgets('switch institution clears the choice and opens the list', (tester) async {
    final h = await startApp(tester, '/i/i1/classes', refreshToken: 'r1');
    await h.container.read(currentInstitutionProvider.notifier).select('i1');
    await _openMenu(tester);
    await tester.tap(find.byKey(const Key('switchInstitution')));
    await tester.pumpAndSettle();
    expect(h.location, '/institutions');
    expect(h.container.read(currentInstitutionProvider), isNull);
  });

  testWidgets('members and settings entries open their pages', (tester) async {
    final h = await startApp(tester, '/i/i1/classes', refreshToken: 'r1');
    await _openMenu(tester);
    await tester.tap(find.byKey(const Key('menuMembers')));
    await tester.pumpAndSettle();
    expect(find.text('الأعضاء'), findsWidgets);
    expect(find.byKey(const Key('menu')), findsNothing, reason: 'classes page is covered');
    // Members is a tab now (reached with go): back to the classes tab.
    h.router.go('/i/i1/classes');
    await tester.pumpAndSettle();
    await _openMenu(tester);
    await tester.tap(find.byKey(const Key('menuSettings')));
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsWidgets);
    expect(find.byKey(const Key('menu')), findsNothing, reason: 'classes page is covered');
  });

  testWidgets('logout entry signs out to the login page', (tester) async {
    final h = await startApp(tester, '/i/i1/classes', refreshToken: 'r1');
    await _openMenu(tester);
    await tester.tap(find.byKey(const Key('logout')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(h.location, startsWith('/login'));
  });

  testWidgets('an institution chosen by another user is dropped at start', (tester) async {
    final h = await startApp(
      tester,
      '/',
      refreshToken: 'r1',
      prefs: {'current_institution_id': 'i1', 'current_institution_user': 'someone-else'},
    );
    expect(h.location, '/institutions');
    expect(h.container.read(currentInstitutionProvider), isNull);
  });

  testWidgets('the same user keeps the persisted institution', (tester) async {
    final h = await startApp(
      tester,
      '/',
      refreshToken: 'r1',
      prefs: {'current_institution_id': 'i1', 'current_institution_user': 'u1'},
    );
    // `/` is the home of the kept institution (it used to redirect to its classes).
    expect(h.location, '/');
    expect(h.container.read(currentInstitutionProvider), 'i1');
  });
}
