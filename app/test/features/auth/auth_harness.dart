import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_followup/app.dart';
import 'package:school_followup/core/api.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/auth/token_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/fake_backend.dart';

class Harness {
  Harness(this.container, this.backend, this.router);

  final ProviderContainer container;
  final FakeBackend backend;
  final GoRouter router;

  String get location => router.routeInformationProvider.value.uri.toString();
}

/// Boots the app on [location] against a [FakeBackend], restore finished.
Future<Harness> startApp(
  WidgetTester tester,
  String location, {
  FakeBackend? backend,
  String? refreshToken,
}) async {
  SharedPreferences.setMockInitialValues({});
  final fake = backend ?? FakeBackend();
  final container = ProviderContainer(
    overrides: [
      tokenStoreProvider.overrideWithValue(MemoryTokenStore(refreshToken)),
      httpClientAdapterProvider.overrideWithValue(fake),
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
    ],
  );
  addTearDown(container.dispose);
  // Finish restoring first: the splash spinner would never let pumpAndSettle end.
  await tester.runAsync(() => container.read(authControllerProvider.future));
  final router = container.read(routerProvider);
  router.go(location);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SchoolFollowupApp()));
  await tester.pumpAndSettle();
  return Harness(container, fake, router);
}

/// Taps and lets the real-async Dio work finish, then settles the UI.
Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await tester.pumpAndSettle();
}
