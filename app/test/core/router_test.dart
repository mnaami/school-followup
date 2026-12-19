import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_followup/app.dart';
import 'package:school_followup/core/api.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/auth/token_store.dart';
import 'package:school_followup/core/storage/local_db.dart';
import 'package:sembast/sembast_memory.dart' show databaseFactoryMemory;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_followup/core/retry_policy.dart';

import 'fake_backend.dart';

var _dbCount = 0;

Future<ProviderContainer> _container({
  String? refreshToken,
  Map<String, Object> prefs = const {},
  FakeBackend? backend,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final container = ProviderContainer(
    retry: appRetry,
    overrides: [
      tokenStoreProvider.overrideWithValue(MemoryTokenStore(refreshToken)),
      httpClientAdapterProvider.overrideWithValue(backend ?? FakeBackend()),
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      // The recording page reads the outbox and the Quran cache: in memory here.
      localDbProvider.overrideWithValue(databaseFactoryMemory.openDatabase('router-${_dbCount++}')),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<GoRouter> _start(WidgetTester tester, ProviderContainer container, String location) async {
  // Finish restoring first: the splash spinner would never let pumpAndSettle end.
  await tester.runAsync(() => container.read(authControllerProvider.future));
  final router = container.read(routerProvider);
  router.go(location);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SchoolFollowupApp()));
  await tester.pumpAndSettle();
  return router;
}

String _loc(GoRouter r) => r.routeInformationProvider.value.uri.toString();

void main() {
  testWidgets('signedOutRedirectsToLogin', (tester) async {
    final container = await _container();
    final router = await _start(tester, container, '/i/i1/classes');

    expect(_loc(router), '/login?from=${Uri.encodeComponent('/i/i1/classes')}');
  });

  testWidgets('public routes stay reachable when signed out', (tester) async {
    final container = await _container();
    final router = await _start(tester, container, '/invitations/tok');
    expect(_loc(router), '/invitations/tok');
    router.go('/reset-password?token=abc');
    await tester.pumpAndSettle();
    expect(_loc(router), '/reset-password?token=abc');
  });

  testWidgets('signedInWithoutInstitutionGoesToInstitutions', (tester) async {
    final container = await _container(refreshToken: 'r1');
    final router = await _start(tester, container, '/');

    expect(_loc(router), '/institutions');
  });

  testWidgets('signed in on /login goes to from when safe, else /institutions', (tester) async {
    final container = await _container();
    final router = await _start(tester, container, '/login?from=${Uri.encodeComponent('/i/i1/members')}');
    expect(_loc(router), startsWith('/login'));

    await tester.runAsync(() => container.read(authControllerProvider.notifier).login('a@b.c', 'x'));
    await tester.pumpAndSettle();
    expect(_loc(router), '/i/i1/members');
  });

  testWidgets('an unsafe from is ignored', (tester) async {
    final container = await _container();
    final router = await _start(tester, container, '/login?from=${Uri.encodeComponent('https://evil.example')}');

    await tester.runAsync(() => container.read(authControllerProvider.notifier).login('a@b.c', 'x'));
    await tester.pumpAndSettle();
    expect(_loc(router), '/institutions');
  });

  testWidgets('a protocol-relative from (//evil.com) and from=/ are not followed', (tester) async {
    for (final from in ['//evil.com', '/']) {
      // Unmount the previous iteration's app so two routers never share a tree.
      await tester.pumpWidget(const SizedBox());
      final container = await _container();
      final router = await _start(tester, container, '/login?from=${Uri.encodeComponent(from)}');
      await tester.runAsync(() => container.read(authControllerProvider.notifier).login('a@b.c', 'x'));
      await tester.pumpAndSettle();
      expect(_loc(router), '/institutions', reason: 'from=$from');
    }
  });

  testWidgets('verifyEmailRequiresSignIn', (tester) async {
    final signedOut = await _container();
    final router = await _start(tester, signedOut, '/verify-email?token=t1');
    expect(_loc(router), '/login?from=${Uri.encodeComponent('/verify-email?token=t1')}');
  });

  testWidgets('verify-email is reachable when signed in', (tester) async {
    final container = await _container(refreshToken: 'r1');
    final router = await _start(tester, container, '/verify-email?token=t1');
    expect(_loc(router), '/verify-email?token=t1');
  });

  testWidgets('logging out sends the user back to /login', (tester) async {
    final container = await _container(refreshToken: 'r1');
    final router = await _start(tester, container, '/institutions');
    expect(_loc(router), '/institutions');

    await tester.runAsync(() => container.read(authControllerProvider.notifier).logout());
    await tester.pumpAndSettle();
    expect(_loc(router), startsWith('/login'));
  });

  testWidgets('every task-4 route resolves', (tester) async {
    final container = await _container(refreshToken: 'r1');
    final router = await _start(tester, container, '/institutions');
    for (final path in [
      '/i/i1/classes',
      '/i/i1/classes/c1',
      '/i/i1/classes/c1/record',
      '/i/i1/classes/c1/overview',
      '/i/i1/students/s1',
      '/i/i1/members',
      '/i/i1/settings',
      '/invitations/tok',
    ]) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(_loc(router), path);
      expect(find.byType(Scaffold), findsWidgets);
    }
  });

  group('parents', () {
    FakeBackend parent({bool institutions = false}) {
      final b = FakeBackend()..me = {...FakeBackend.meJson, 'childrenCount': 1};
      if (!institutions) b.institutions.clear();
      return b;
    }

    testWidgets('parentOnlyUserLandsOnChildren', (tester) async {
      final container = await _container(refreshToken: 'r1', backend: parent());
      final router = await _start(tester, container, '/');
      expect(_loc(router), '/children');
    });

    testWidgets('a parent who signs in lands on /children', (tester) async {
      final container = await _container(backend: parent());
      final router = await _start(tester, container, '/login');
      await tester.runAsync(() => container.read(authControllerProvider.notifier).login('a@b.c', 'x'));
      await tester.pumpAndSettle();
      expect(_loc(router), '/children');
    });

    testWidgets('a stored institution still wins over the children', (tester) async {
      final container = await _container(
        refreshToken: 'r1',
        backend: parent(institutions: true),
        prefs: {'current_institution_id': 'i1', 'current_institution_user': 'u1'},
      );
      final router = await _start(tester, container, '/');
      expect(_loc(router), '/i/i1/classes');
    });

    testWidgets('children routes need only sign-in', (tester) async {
      final signedOut = await _container(backend: parent());
      final router = await _start(tester, signedOut, '/children/s1');
      expect(_loc(router), '/login?from=${Uri.encodeComponent('/children/s1')}');

      await tester.pumpWidget(const SizedBox());
      final container = await _container(refreshToken: 'r1', backend: parent());
      final signedIn = await _start(tester, container, '/children/s1');
      expect(_loc(signedIn), '/children/s1');
      signedIn.go('/children');
      await tester.pumpAndSettle();
      expect(_loc(signedIn), '/children');
    });

    testWidgets('a child opened with go has a back arrow to the children list', (tester) async {
      final backend = parent()..childProgress['s1'] = {};
      final container = await _container(refreshToken: 'r1', backend: backend);
      final router = await _start(tester, container, '/children');
      router.go('/children/s1');
      await tester.pumpAndSettle();
      expect(_loc(router), '/children/s1');
      expect(find.byType(BackButton), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(_loc(router), '/children');
    });
  });
}
