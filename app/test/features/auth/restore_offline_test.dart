import 'dart:async';

import 'package:school_followup/core/ui/states.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/auth/auth_retry.dart';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/outbox/outbox_providers.dart';
import 'package:school_followup/core/outbox/outbox_store.dart';
import 'package:sembast/sembast_memory.dart';

import '../../core/fake_backend.dart';
import 'auth_harness.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('offline start shows the retry page, not the login form', (tester) async {
    final backend = FakeBackend()..refreshNetworkError = true;
    final h = await startApp(tester, '/', refreshToken: 'r1', backend: backend);
    expect(h.container.read(authControllerProvider).value, isA<Offline>());
    expect(h.location, startsWith('/offline'));
    expect(find.byKey(const Key('offlineRetry')), findsOneWidget);
    expect(find.byKey(const Key('email')), findsNothing);
  });

  testWidgets('a server error at start is also treated as offline', (tester) async {
    final backend = FakeBackend()..refreshStatus = 503;
    final h = await startApp(tester, '/i/i1/classes', refreshToken: 'r1', backend: backend);
    expect(h.location, startsWith('/offline'));
  });

  testWidgets('a rejected refresh token (401) still goes to login', (tester) async {
    final backend = FakeBackend()..rejectRefresh = true;
    final h = await startApp(tester, '/', refreshToken: 'r1', backend: backend);
    expect(h.location, startsWith('/login'));
    expect(find.byKey(const Key('offlineRetry')), findsNothing);
  });

  testWidgets('the retry button signs in once the network is back', (tester) async {
    final backend = FakeBackend()..refreshNetworkError = true;
    final h = await startApp(tester, '/i/i1/classes', refreshToken: 'r1', backend: backend);
    backend.refreshNetworkError = false;
    await tapAndWait(tester, find.byKey(const Key('offlineRetry')));
    expect(h.container.read(authControllerProvider).value, isA<SignedIn>());
    expect(h.location, '/i/i1/classes', reason: 'back where the user was');
  });

  testWidgets('connectivity regained and app resume re-run the restore on their own', (tester) async {
    final connectivity = StreamController<List<ConnectivityResult>>();
    addTearDown(connectivity.close);
    final backend = FakeBackend()..refreshNetworkError = true;
    final h = await startApp(
      tester,
      '/',
      refreshToken: 'r1',
      backend: backend,
      overrides: [connectivityChangesProvider.overrideWithValue(connectivity.stream)],
    );
    h.container.listen(authRetryProvider, (_, _) {});
    expect(h.container.read(authControllerProvider).value, isA<Offline>());

    connectivity.add([ConnectivityResult.none]);
    await _settle(tester);
    expect(h.container.read(authControllerProvider).value, isA<Offline>(), reason: 'still offline');

    backend.refreshNetworkError = false;
    connectivity.add([ConnectivityResult.wifi]);
    await _settle(tester);
    expect(h.container.read(authControllerProvider).value, isA<SignedIn>());
    expect(find.byKey(const Key('email')), findsNothing);
    expect(h.location, '/institutions');
  });

  testWidgets('app resume re-runs the restore', (tester) async {
    final backend = FakeBackend()..refreshNetworkError = true;
    final h = await startApp(
      tester,
      '/',
      refreshToken: 'r1',
      backend: backend,
      overrides: [connectivityChangesProvider.overrideWithValue(const Stream.empty())],
    );
    h.container.listen(authRetryProvider, (_, _) {});
    backend.refreshNetworkError = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _settle(tester);
    expect(h.container.read(authControllerProvider).value, isA<SignedIn>());
  });

  testWidgets('app resume reloads /me, so a parent linked meanwhile sees «أبنائي»', (tester) async {
    final backend = FakeBackend();
    final h = await startApp(
      tester,
      '/institutions',
      refreshToken: 'r1',
      backend: backend,
      overrides: [connectivityChangesProvider.overrideWithValue(const Stream.empty())],
    );
    h.container.listen(authRetryProvider, (_, _) {});
    expect(find.byKey(const Key('myChildren')), findsNothing);

    // A staff member links this user to a child while the app is in the background.
    backend.me = {...FakeBackend.meJson, 'childrenCount': 1};
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _settle(tester);

    expect(find.byKey(const Key('myChildren')), findsOneWidget);
    expect(h.location, '/institutions', reason: 'a reload of the same user does not navigate');
  });

  testWidgets('offlineColdStartResumesStoredInstitution', (tester) async {
    final backend = FakeBackend()..refreshNetworkError = true;
    final h = await startApp(
      tester,
      '/',
      refreshToken: 'r1',
      backend: backend,
      prefs: {'current_institution_id': 'i1', 'current_institution_user': 'u1'},
    );
    expect(h.location, startsWith('/offline'));
    backend.refreshNetworkError = false;
    await tapAndWait(tester, find.byKey(const Key('offlineRetry')));
    // `/` is the home now: the stored institution's home, not the list.
    expect(h.location, '/', reason: 'not the institutions list');
    expect(h.container.read(currentInstitutionProvider), 'i1');
  });

  testWidgets('invitationPathRouteResolves', (tester) async {
    final h = await startApp(tester, '/invitations/tok123');
    expect(h.location, '/invitations/tok123');
    expect(find.byKey(const Key('email')), findsNothing);
    h.router.go('/reset-password?token=abc');
    await tester.pumpAndSettle();
    expect(h.location, '/reset-password?token=abc');
  });

  testWidgets('offlinePageKeepsRetryAndSignOut', (tester) async {
    final backend = FakeBackend()..refreshNetworkError = true;
    await startApp(tester, '/', refreshToken: 'r1', backend: backend);

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.byKey(const Key('offlineRetry')), findsOneWidget);
    expect(find.byKey(const Key('offlineLogout')), findsOneWidget);
  });

  testWidgets('offlinePageOffersSignOut', (tester) async {
    final backend = FakeBackend()..refreshNetworkError = true;
    final h = await startApp(tester, '/', refreshToken: 'r1', backend: backend);
    expect(find.byKey(const Key('offlineLogout')), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);

    await tapAndWait(tester, find.byKey(const Key('offlineLogout')));
    expect(h.container.read(authControllerProvider).value, isA<SignedOut>());
    expect(h.location, startsWith('/login'));
    expect(find.byKey(const Key('offlineRetry')), findsNothing);
  });

  testWidgets('offline sign-out warns about unsent sessions; staying keeps the user on /offline', (tester) async {
    final backend = FakeBackend()..refreshNetworkError = true;
    final db = databaseFactoryMemory.openDatabase('offline-unsent');
    await tester.runAsync(() async {
      await OutboxStore(db).put(OutboxItem(
        sessionId: 's1',
        institutionId: 'i1',
        userId: 'u1',
        body: const {'classId': 'c1'},
        status: OutboxStatus.pending,
        attempts: 0,
        nextAttemptAt: DateTime.utc(2026, 12, 20),
        updatedAt: DateTime.utc(2026, 12, 20),
        revision: 1,
      ));
    });
    final h = await startApp(tester, '/', refreshToken: 'r1', backend: backend, db: db);
    expect(h.container.read(authControllerProvider).value, isA<Offline>());

    await tapAndWait(tester, find.byKey(const Key('offlineLogout')));
    expect(find.text('حصص لم تُرسل بعد'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('logoutStay')));
    expect(h.location, startsWith('/offline'));
    expect(h.container.read(authControllerProvider).value, isA<Offline>());

    await tapAndWait(tester, find.byKey(const Key('offlineLogout')));
    await tapAndWait(tester, find.byKey(const Key('logoutAnyway')));
    expect(h.location, startsWith('/login'));
  });
}
