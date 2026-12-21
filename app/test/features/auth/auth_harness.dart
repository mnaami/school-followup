import 'package:dio/dio.dart' show HttpClientAdapter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_followup/app.dart';
import 'package:school_followup/core/api.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/auth/token_store.dart';
import 'package:school_followup/core/storage/local_db.dart';
import 'package:sembast/sembast_memory.dart' show Database, databaseFactoryMemory;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_followup/core/retry_policy.dart';

import '../../core/fake_backend.dart';

var _dbCount = 0;

class Harness {
  Harness(this.container, this.backend, this.router);

  final ProviderContainer container;
  final FakeBackend backend;
  final GoRouter router;

  String get location => router.routeInformationProvider.value.uri.toString();

  /// The top-most route, including pages added with `push` (which the
  /// router's own uri does not reflect).
  String get topLocation {
    final config = router.routerDelegate.currentConfiguration;
    final last = config.last;
    return (last is ImperativeRouteMatch ? last.matches.uri : config.uri).toString();
  }
}

/// Boots the app on [location] against a [FakeBackend] (seen through [adapter]
/// when given), restore finished.
Future<Harness> startApp(
  WidgetTester tester,
  String location, {
  FakeBackend? backend,
  HttpClientAdapter? adapter,
  String? refreshToken,
  Future<Database>? db,
  List<Override> overrides = const [],
  Map<String, Object> prefs = const {},
  bool settle = true,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final fake = backend ?? FakeBackend();
  final container = ProviderContainer(
    retry: appRetry,
    overrides: [
      tokenStoreProvider.overrideWithValue(MemoryTokenStore(refreshToken)),
      httpClientAdapterProvider.overrideWithValue(adapter ?? fake),
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      // The app's local database, in memory (the outbox and Quran cache live there).
      localDbProvider.overrideWithValue(db ?? databaseFactoryMemory.openDatabase('app-${_dbCount++}')),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  // Finish restoring first: the splash spinner would never let pumpAndSettle end.
  await tester.runAsync(() => container.read(authControllerProvider.future));
  final router = container.read(routerProvider);
  router.go(location);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SchoolFollowupApp()));
  // Without settling, fake time does not run ahead: a test can then see what
  // the user sees before any timer (a provider retry, say) fires.
  if (settle) await tester.pumpAndSettle();
  return Harness(container, fake, router);
}

/// Taps and lets the real-async Dio work finish, then settles the UI.
Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await tester.pumpAndSettle();
}

/// Lets in-flight real-async Dio work and the provider retries finish, then
/// settles the UI. A static skeleton settles at once, unlike the spinner it
/// replaced, so fake time is advanced by hand.
Future<void> waitForLoad(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump(const Duration(seconds: 30));
  }
  await tester.pumpAndSettle();
}
