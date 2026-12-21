import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/l10n/app_language.dart';
import 'package:school_followup/core/outbox/outbox_providers.dart';

import '../../features/auth/auth_harness.dart';
import '../fake_backend.dart';

const _path = '/api/v1/me/locale';
const _en = Locale('en');
const _ar = Locale('ar');

void main() {
  late StreamController<List<ConnectivityResult>> network;
  setUp(() => network = StreamController.broadcast());
  tearDown(() => network.close());

  Future<Harness> start(
    WidgetTester tester,
    String location, {
    FakeBackend? backend,
    String? refreshToken,
    Map<String, Object> prefs = const {},
  }) async {
    final h = await startApp(
      tester,
      location,
      backend: backend,
      refreshToken: refreshToken,
      prefs: prefs,
      overrides: [connectivityChangesProvider.overrideWithValue(network.stream)],
    );
    h.container.listen(languageSyncProvider, (_, _) {});
    await waitForLoad(tester);
    return h;
  }

  Locale language(Harness h) => h.container.read(appLanguageProvider);
  String? stored(Harness h, String key) => h.container.read(sharedPreferencesProvider).getString(key);
  TextDirection direction(WidgetTester tester) => Directionality.of(tester.element(find.byType(Scaffold).first));

  Future<void> login(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('email')), 'a@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'password123');
    await tester.ensureVisible(find.byKey(const Key('submit')));
    await tapAndWait(tester, find.byKey(const Key('submit')));
    await waitForLoad(tester);
  }

  testWidgets('starts in Arabic on an English device', (tester) async {
    tester.platformDispatcher.localesTestValue = const [_en];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final h = await start(tester, '/login');
    expect(language(h), _ar);
    expect(direction(tester), TextDirection.rtl);
  });

  testWidgets('an unknown stored language falls back to Arabic', (tester) async {
    expect(language(await start(tester, '/login', prefs: {'app_language': 'xx'})), _ar);
  });

  testWidgets('the More tab switches at once, saves to the account and refetches', (tester) async {
    final h = await start(tester, '/more', refreshToken: 'r1', prefs: {
      'current_institution_id': 'i1',
      'current_institution_user': 'u1',
    });
    final homeCalls = h.backend.calls.where((c) => c.path.endsWith('/home')).length;
    expect(homeCalls, greaterThan(0));

    await tester.tap(find.byKey(const Key('moreLanguage')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('language-en')));
    await waitForLoad(tester);

    expect(direction(tester), TextDirection.ltr);
    expect(find.text('Sign out'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsNothing);
    expect(h.backend.callsTo(_path).single.body, {'locale': 'en'});
    expect(stored(h, 'app_language'), 'en');
    expect(stored(h, 'app_language_pending_user'), isNull);
    final home = h.backend.calls.where((c) => c.path.endsWith('/home')).toList();
    expect(home.length, greaterThan(homeCalls), reason: 'labels come from the server in the new language');
    expect(home.last.language, 'en');
    expect(home.first.language, 'ar');
  });

  testWidgets('the choice survives a restart', (tester) async {
    final backend = FakeBackend()..me = {...FakeBackend.meJson, 'locale': 'en'};
    final h = await start(tester, '/more', backend: backend, refreshToken: 'r1', prefs: {'app_language': 'en'});
    expect(language(h), _en);
    expect(h.backend.callsTo(_path), isEmpty);
  });

  testWidgets('the account language applies at sign-in', (tester) async {
    final backend = FakeBackend()..me = {...FakeBackend.meJson, 'locale': 'en'};
    final h = await start(tester, '/login', backend: backend);
    expect(language(h), _ar);
    await login(tester);
    expect(language(h), _en);
    expect(stored(h, 'app_language'), 'en');
    expect(h.backend.callsTo(_path), isEmpty);
  });

  testWidgets('a pick on the login screen goes to the account', (tester) async {
    final h = await start(tester, '/login');
    await tester.ensureVisible(find.byKey(const Key('language-en')));
    await tester.tap(find.byKey(const Key('language-en')));
    await tester.pumpAndSettle();
    expect(find.text('Forgot your password?'), findsOneWidget);
    await login(tester);
    expect(language(h), _en);
    expect(h.backend.callsTo(_path).single.body, {'locale': 'en'});
  });

  testWidgets('picking the current language on the login screen beats the account', (tester) async {
    final backend = FakeBackend()..me = {...FakeBackend.meJson, 'locale': 'en'};
    final h = await start(tester, '/login', backend: backend);
    await tester.ensureVisible(find.byKey(const Key('language-ar')));
    await tester.tap(find.byKey(const Key('language-ar')));
    await tester.pumpAndSettle();
    await login(tester);
    expect(language(h), _ar);
    expect(h.backend.me['locale'], 'ar');
  });

  testWidgets('a pick whose save fails belongs to the user who signed in with it', (tester) async {
    final backend = FakeBackend()..failingPaths.add(_path);
    final h = await start(tester, '/login', backend: backend);
    await tester.ensureVisible(find.byKey(const Key('language-en')));
    await tester.tap(find.byKey(const Key('language-en')));
    await tester.pumpAndSettle();
    await login(tester);
    expect(language(h), _en);
    expect(stored(h, 'app_language_pending_user'), 'u1');
  });

  testWidgets('a change made offline is saved when the network returns', (tester) async {
    final backend = FakeBackend()..failingPaths.add(_path);
    final h = await start(tester, '/more', backend: backend, refreshToken: 'r1');
    await tester.runAsync(() => h.container.read(appLanguageProvider.notifier).choose(_en));
    expect(language(h), _en);
    expect(stored(h, 'app_language_pending_user'), 'u1');

    backend.failingPaths.clear();
    network.add([ConnectivityResult.wifi]);
    await waitForLoad(tester);
    expect(backend.me['locale'], 'en');
    expect(stored(h, 'app_language_pending_user'), isNull);
  });

  testWidgets('quick changes end on the last one', (tester) async {
    final h = await start(tester, '/more', refreshToken: 'r1');
    final notifier = h.container.read(appLanguageProvider.notifier);
    await tester.runAsync(() async {
      unawaited(notifier.choose(_en));
      await notifier.choose(_ar);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    expect(language(h), _ar);
    expect(h.backend.me['locale'], 'ar');
    expect(stored(h, 'app_language_pending_user'), isNull);
  });

  testWidgets("another user's unsaved choice never reaches this account", (tester) async {
    // u9 switched this shared tablet to English offline, then signed out.
    final h = await start(tester, '/login', prefs: {'app_language': 'en', 'app_language_pending_user': 'u9'});
    await login(tester);
    expect(language(h), _ar, reason: "u1's account is Arabic");
    expect(h.backend.callsTo(_path), isEmpty);
    expect(stored(h, 'app_language_pending_user'), isNull);
  });
}
