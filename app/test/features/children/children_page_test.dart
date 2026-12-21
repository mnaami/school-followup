import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/auth_harness.dart';
import 'children_fixtures.dart';

void main() {
  testWidgets('childrenListed', (tester) async {
    final backend = parentBackend([
      childJson('s1', 'يوسف', 'بن علي'),
      childJson('s2', 'مريم', 'حداد', institutionName: 'مدرسة الأمل', className: null, percent: 0.5, reached: null),
    ]);
    final h = await startApp(tester, '/children', backend: backend, refreshToken: 'r1');

    expect(find.text('أبنائي'), findsOneWidget);
    expect(find.text('يوسف بن علي'), findsOneWidget);
    expect(find.text('مريم حداد'), findsOneWidget);
    // The parent home card: «{institution} · {class} · {riwaya}», and the
    // progress as hizbs of 60 instead of a percent and the reached surah.
    expect(find.text('مسجد النور · القسم الأول · ورش'), findsOneWidget);
    expect(find.text('مدرسة الأمل · ورش'), findsOneWidget);
    expect(find.textContaining('ورش'), findsNWidgets(2));
    expect(find.text('15 من 60 حزبًا'), findsOneWidget);
    expect(find.text('30 من 60 حزبًا'), findsOneWidget);

    await tester.tap(find.byKey(const Key('child-s1')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    // The child's dashboard is open on top of the list.
    expect(find.byKey(const Key('percentBar')), findsOneWidget);
    expect(h.backend.callsTo('/api/v1/me/children/s1/progress'), hasLength(1));
  });

  testWidgets('no children shows the empty state', (tester) async {
    await startApp(tester, '/children', backend: parentBackend([]), refreshToken: 'r1');
    expect(find.byKey(const Key('childrenEmpty')), findsOneWidget);
  });

  testWidgets('the menu offers my institutions only to members, and logout', (tester) async {
    final parentOnly = await startApp(
      tester,
      '/children',
      backend: parentBackend([childJson('s1', 'يوسف', 'بن علي')]),
      refreshToken: 'r1',
    );
    await tester.tap(find.byKey(const Key('menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menuInstitutions')), findsNothing);
    expect(find.byKey(const Key('logout')), findsOneWidget);
    await tester.tap(find.byKey(const Key('logout')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(parentOnly.location, startsWith('/login'));

    await tester.pumpWidget(const SizedBox());
    final staff = await startApp(
      tester,
      '/children',
      backend: parentBackend([childJson('s1', 'يوسف', 'بن علي')], withInstitutions: true),
      refreshToken: 'r1',
    );
    await tester.tap(find.byKey(const Key('menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menuInstitutions')));
    await tester.pumpAndSettle();
    expect(staff.location, '/institutions');
  });

  testWidgets('userSwitchClearsChildren', (tester) async {
    final backend = parentBackend([childJson('s1', 'يوسف', 'بن علي')], userId: 'uA', displayName: 'أ');
    final h = await startApp(tester, '/children', backend: backend, refreshToken: 'r1');
    expect(find.text('يوسف بن علي'), findsOneWidget);

    // A signs out on the shared device…
    await tester.tap(find.byKey(const Key('menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(h.location, startsWith('/login'));

    // …and B signs in: B's children only, never a frame of A's.
    backend
      ..me = {...backend.me, 'id': 'uB', 'displayName': 'ب', 'childrenCount': 1}
      ..children = [childJson('s7', 'سلمى', 'بوزيد')]
      ..childProgress['s7'] = childProgressJson();
    await tester.enterText(find.byKey(const Key('email')), 'b@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'password1');
    await tester.tap(find.byKey(const Key('submit')));
    for (var i = 0; i < 40 && find.text('سلمى بوزيد').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      expect(find.text('يوسف بن علي'), findsNothing, reason: 'frame $i shows the previous user\'s child');
    }
    await tester.pumpAndSettle();
    // Walkthrough fix 1: a sign-in after a sign-out lands on the home (the
    // parent home lists the children too), not on A's last screen.
    expect(h.location, '/');
    expect(find.text('سلمى بوزيد'), findsOneWidget);
    expect(find.text('يوسف بن علي'), findsNothing);
  });
}
