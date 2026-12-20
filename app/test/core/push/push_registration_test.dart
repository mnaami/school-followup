import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/push/push_messaging_port.dart';
import 'package:school_followup/core/push/push_registration.dart';

import '../../features/auth/auth_harness.dart';
import '../../features/children/children_fixtures.dart';
import '../fake_backend.dart';

const _register = '/api/v1/me/device-tokens';
const _remove = '/api/v1/me/device-tokens/remove';

/// Stands in for `FirebaseMessaging`.
class FakePushPort implements PushMessagingPort {
  bool granted = true;
  int permissionRequests = 0;
  String? token = 'fcm-1';
  int deletes = 0;
  int clears = 0;

  /// The port calls in order (`getToken`, `delete`).
  final List<String> events = [];
  Map<String, Object?>? initial;
  final refresh = StreamController<String>.broadcast();
  final opened = StreamController<Map<String, Object?>>.broadcast();

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return granted;
  }

  @override
  Future<bool> hasPermission() async => granted;

  @override
  Future<String?> getToken() async {
    events.add('getToken');
    return token;
  }

  @override
  Future<void> deleteToken() async {
    events.add('delete');
    deletes++;
  }

  @override
  Future<void> clearShownNotifications() async => clears++;

  @override
  Stream<String> get onTokenRefresh => refresh.stream;

  @override
  Future<Map<String, Object?>?> initialNotification() async => initial;

  @override
  Stream<Map<String, Object?>> get onNotificationOpened => opened.stream;
}

/// Lets the real-async Dio work finish, then settles the UI.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await tester.pumpAndSettle();
}

/// Starts the app with push wired to [port], as `main` does on Android.
Future<Harness> _start(
  WidgetTester tester,
  FakePushPort port, {
  String location = '/i/i1/classes',
  FakeBackend? backend,
  String? refreshToken = 'r1',
  PushPlatform? platform = PushPlatform.android,
  Map<String, Object> prefs = const {},
}) async {
  final h = await startApp(
    tester,
    location,
    backend: backend,
    refreshToken: refreshToken,
    prefs: prefs,
    overrides: [pushMessagingPortProvider.overrideWithValue(port), pushPlatformProvider.overrideWithValue(platform)],
  );
  h.container.listen(pushRegistrationProvider, (_, _) {});
  await _settle(tester);
  return h;
}

FakeBackend _parent() => FakeBackend()
  ..me = {...FakeBackend.meJson, 'childrenCount': 1}
  ..children = [childJson('s1', 'يوسف', 'بن علي')]
  ..childProgress['s1'] = childProgressJson();

void main() {
  testWidgets('registersTokenAfterSignIn', (tester) async {
    final port = FakePushPort();
    final h = await _start(tester, port);

    expect(port.permissionRequests, 1);
    final puts = h.backend.callsTo(_register).toList();
    expect(puts, hasLength(1));
    expect(puts.single.method, 'PUT');
    expect(puts.single.body, {'platform': 'ANDROID', 'token': 'fcm-1'});
    expect(puts.single.authorization, 'Bearer ${h.backend.validAccess}');
    expect(h.container.read(sharedPreferencesProvider).getBool(PushRegistration.registeredKey), isTrue);
  });

  testWidgets('the web build registers as WEB', (tester) async {
    final port = FakePushPort();
    final h = await _start(tester, port, platform: PushPlatform.web);

    expect(h.backend.callsTo(_register).single.body, {'platform': 'WEB', 'token': 'fcm-1'});
  });

  testWidgets('a denied permission registers nothing and is remembered', (tester) async {
    final port = FakePushPort()..granted = false;
    final h = await _start(tester, port);

    expect(port.permissionRequests, 1);
    expect(h.backend.callsTo(_register), isEmpty, reason: 'denied: nothing to register');
    final prefs = h.container.read(sharedPreferencesProvider);
    expect(prefs.getBool(PushRegistration.askedKey), isTrue);
  });

  testWidgets('permission already asked: never prompted again on later launches', (tester) async {
    final port = FakePushPort()..granted = false;
    final h = await _start(tester, port, prefs: {PushRegistration.askedKey: true});

    expect(port.permissionRequests, 0);
    expect(h.backend.callsTo(_register), isEmpty);
  });

  testWidgets('a later launch with permission granted registers without prompting', (tester) async {
    final port = FakePushPort();
    final h = await _start(tester, port, prefs: {PushRegistration.askedKey: true});

    expect(port.permissionRequests, 0);
    expect(h.backend.callsTo(_register), hasLength(1));
  });

  testWidgets('reRegistersOnRefresh', (tester) async {
    final port = FakePushPort();
    final h = await _start(tester, port);

    port.refresh.add('fcm-2');
    await _settle(tester);

    final puts = h.backend.callsTo(_register).toList();
    expect(puts, hasLength(2));
    expect(puts.last.body, {'platform': 'ANDROID', 'token': 'fcm-2'});
  });

  testWidgets('a refresh while signed out is not registered', (tester) async {
    final port = FakePushPort();
    final h = await _start(tester, port, location: '/login', refreshToken: null);

    port.refresh.add('fcm-2');
    await _settle(tester);

    expect(port.permissionRequests, 0, reason: 'never prompted before sign-in');
    expect(h.backend.callsTo(_register), isEmpty);
  });

  testWidgets('logoutRemovesTokenBeforeClearingSession', (tester) async {
    final port = FakePushPort();
    final h = await _start(tester, port);
    final access = h.backend.validAccess;

    await tester.tap(find.byKey(const Key('menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout')));
    await _settle(tester);

    expect(h.location, startsWith('/login'));
    final paths = h.backend.calls.map((c) => c.path).toList();
    final removeAt = paths.indexOf(_remove);
    expect(removeAt, isNonNegative, reason: 'the token is removed on the server');
    expect(removeAt, lessThan(paths.indexOf('/api/v1/auth/logout')), reason: 'before the session is revoked');
    final remove = h.backend.calls[removeAt];
    expect(remove.method, 'POST');
    expect(remove.body, {'token': 'fcm-1'});
    expect(remove.authorization, 'Bearer $access', reason: 'sent while still signed in');
    expect(port.deletes, 1, reason: 'the FCM token is invalidated too');
  });

  testWidgets('a shared tablet: the next user gets the device, the previous one does not', (tester) async {
    final port = FakePushPort();
    final h = await _start(tester, port);
    await tester.runAsync(() => h.container.read(authControllerProvider.notifier).logout());
    await _settle(tester);

    port.token = 'fcm-b'; // a fresh token after deleteToken
    h.backend.me = {...FakeBackend.meJson, 'id': 'u2', 'email': 'b@example.com'};
    await tester.runAsync(() => h.container.read(authControllerProvider.notifier).login('b@example.com', 'x'));
    await _settle(tester);

    final puts = h.backend.callsTo(_register).toList();
    expect(puts, hasLength(2));
    expect(puts.last.body, {'platform': 'ANDROID', 'token': 'fcm-b'});
    expect(port.permissionRequests, 1, reason: 'asked once per device');
    // B's token is fetched only after A's token was deleted.
    expect(port.events.lastIndexOf('delete'), lessThan(port.events.lastIndexOf('getToken')));
    expect(port.clears, 1, reason: "A's shown notifications are closed");
  });

  testWidgets('an expired session still invalidates the FCM token', (tester) async {
    final port = FakePushPort();
    final h = await _start(tester, port);

    // The refresh token is rejected: the app signs out without a server call.
    h.backend
      ..validAccess = 'expired'
      ..rejectRefresh = true;
    await tester.runAsync(() => h.container.read(authControllerProvider.notifier).refreshMe());
    await _settle(tester);

    expect(h.container.read(authControllerProvider).value, isA<SignedOut>());
    expect(port.deletes, 1);
  });

  testWidgets('logout is not blocked when removing the token fails', (tester) async {
    final port = FakePushPort();
    final backend = FakeBackend()..failingPaths.add(_remove);
    final h = await _start(tester, port, backend: backend);

    await tester.runAsync(() => h.container.read(authControllerProvider.notifier).logout());
    await _settle(tester);

    expect(h.container.read(authControllerProvider).value, isA<SignedOut>());
    expect(h.backend.callsTo('/api/v1/auth/logout'), hasLength(1));
    expect(port.deletes, 1, reason: 'the token still dies at Firebase');
    expect(h.container.read(sharedPreferencesProvider).getBool(PushRegistration.registeredKey), isNull);
  });

  testWidgets('a logout from the offline page still deletes the token', (tester) async {
    final port = FakePushPort();
    final backend = FakeBackend()..refreshNetworkError = true;
    final h = await _start(tester, port, location: '/offline', backend: backend);
    expect(h.container.read(authControllerProvider).value, isA<Offline>());
    expect(h.backend.callsTo(_register), isEmpty);

    await tester.runAsync(() => h.container.read(authControllerProvider.notifier).logout());
    await _settle(tester);

    expect(h.container.read(authControllerProvider).value, isA<SignedOut>());
    expect(port.deletes, 1);
  });

  testWidgets('a cold start with a rejected session drops a token registered earlier', (tester) async {
    final port = FakePushPort();
    final backend = FakeBackend()..rejectRefresh = true;
    final h = await _start(
      tester,
      port,
      location: '/login',
      backend: backend,
      prefs: {PushRegistration.askedKey: true, PushRegistration.registeredKey: true},
    );

    expect(h.container.read(authControllerProvider).value, isA<SignedOut>());
    expect(port.deletes, 1);
    expect(h.container.read(sharedPreferencesProvider).getBool(PushRegistration.registeredKey), isNull);
  });

  testWidgets('a cold start signed out with nothing registered deletes nothing', (tester) async {
    final port = FakePushPort();
    await _start(tester, port, location: '/login', refreshToken: null);

    expect(port.deletes, 0);
  });

  testWidgets('notificationTapOpensChild', (tester) async {
    final port = FakePushPort();
    final h = await _start(tester, port, location: '/children', backend: _parent());

    port.opened.add({'notificationId': 'n1', 'studentId': 's1'});
    await _settle(tester);

    expect(h.topLocation, '/children/s1');
  });

  testWidgets('a notification that launched the app opens the child', (tester) async {
    final port = FakePushPort()..initial = {'notificationId': 'n1', 'studentId': 's1'};
    final h = await _start(tester, port, location: '/children', backend: _parent());

    expect(h.topLocation, '/children/s1');
  });

  testWidgets('a tap with a malformed student id goes nowhere unexpected', (tester) async {
    final port = FakePushPort();
    final h = await _start(tester, port, location: '/children', backend: _parent());

    port.opened.add({'notificationId': 'n1', 'studentId': '../i/i1/classes'});
    await _settle(tester);

    expect(h.location, '/notifications');
  });

  testWidgets('macosSkipsPush', (tester) async {
    expect(resolvePushPlatform(web: false, platform: TargetPlatform.macOS), isNull);
    expect(resolvePushPlatform(web: false, platform: TargetPlatform.iOS), isNull);
    expect(resolvePushPlatform(web: false, platform: TargetPlatform.android), PushPlatform.android);
    expect(resolvePushPlatform(web: true, platform: TargetPlatform.macOS), PushPlatform.web);

    final port = FakePushPort()..initial = {'studentId': 's1'};
    final h = await _start(tester, port, platform: null);
    port.refresh.add('fcm-2');
    await tester.runAsync(() => h.container.read(authControllerProvider.notifier).logout());
    await _settle(tester);

    expect(port.permissionRequests, 0);
    expect(port.deletes, 0);
    expect(h.backend.callsTo(_register), isEmpty);
    expect(h.backend.callsTo(_remove), isEmpty);
    expect(h.location, startsWith('/login'));
  });

  testWidgets('without Firebase (no port) the app runs as before', (tester) async {
    final h = await startApp(tester, '/i/i1/classes', refreshToken: 'r1');
    h.container.listen(pushRegistrationProvider, (_, _) {});
    await tester.runAsync(() => h.container.read(authControllerProvider.notifier).logout());
    await _settle(tester);

    expect(h.backend.callsTo(_register), isEmpty);
    expect(h.location, startsWith('/login'));
  });
}
