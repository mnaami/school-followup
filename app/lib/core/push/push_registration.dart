import 'dart:async';

import 'package:api_client/api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api.dart';
import '../auth/auth_controller.dart';
import '../router.dart';
import 'push_messaging_port.dart';

/// This build's push platform; null (macOS, iOS) means no push at all.
final pushPlatformProvider = Provider<PushPlatform?>(
  (ref) => resolvePushPlatform(web: kIsWeb, platform: defaultTargetPlatform),
);

/// FCM behind [PushMessagingPort]. Null until `main` has initialised
/// Firebase (Android and Web only), and always null in tests unless a test
/// plugs in a fake: without it the app runs exactly as before, with no push.
final pushMessagingPortProvider = Provider<PushMessagingPort?>((ref) => null);

/// Keeps this device's FCM token registered for the signed-in user.
///
/// * After sign-in (and on each launch while signed in) it gets the token and
///   `PUT /me/device-tokens`. The notification permission is requested once
///   per device, the first time a user signs in; later the stored answer is
///   respected and the prompt is never shown again.
/// * A rotated token is registered again.
/// * [unregister], called by logout before the session is cleared, removes the
///   token from the server; any sign-out then invalidates it at Firebase. So
///   on a shared device the next user never receives the previous user's
///   notifications, even when the previous session expired instead.
/// * A tapped notification opens `/children/{studentId}` from its `data`.
class PushRegistration {
  PushRegistration(this._ref);

  static const askedKey = 'push_permission_asked';

  /// Set once a token was registered on the server from this device, cleared
  /// once the FCM token is deleted. Survives restarts, so a sign-out that
  /// happens before any user signed in during this run (a cold start with a
  /// rejected session, a logout from the offline page) still drops the token.
  static const registeredKey = 'push_token_registered';

  /// Budget for removing the token at logout: logout never waits longer.
  static const unregisterTimeout = Duration(seconds: 3);

  static final _studentId = RegExp(r'^[A-Za-z0-9-]{1,64}$');

  final Ref _ref;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  LogoutHooks? _logoutHooks;

  /// The signed-in user the token is registered for.
  String? _userId;

  /// The token registered on the server for [_userId], once it is.
  String? _token;

  /// The registration in flight, if any: logout waits for it before removing.
  Future<void>? _pending;

  /// Logout ran [unregister]: the sign-out that follows deletes the token.
  bool _logoutRequested = false;

  PushMessagingPort? get _port => _ref.read(pushPlatformProvider) == null ? null : _ref.read(pushMessagingPortProvider);

  void _start() {
    final port = _port;
    if (port == null) return;
    _subscriptions
      ..add(port.onTokenRefresh.listen(_onTokenRefresh))
      ..add(port.onNotificationOpened.listen(_open));
    unawaited(
      port
          .initialNotification()
          .then((data) {
            if (data != null) _open(data);
          })
          .catchError((Object e) {
            debugPrint('Push: cannot read the launch notification: ${e.runtimeType}');
          }),
    );
    final hooks = _ref.read(logoutHooksProvider)..add(unregister);
    _logoutHooks = hooks;
    _ref.listen(authControllerProvider, (_, next) => _onAuth(next.value), fireImmediately: true);
  }

  void _onAuth(AuthState? auth) {
    switch (auth) {
      case SignedIn(:final me) when me.id != _userId:
        _userId = me.id;
        _token = null;
        _logoutRequested = false;
        // After any token deletion still in flight for the previous user, so
        // the new user never registers the token that is about to die.
        _pending = (_pending ?? Future<void>.value()).then((_) => _register(me.id));
      case SignedOut():
        // Whatever the way out (logout, or a session that expired so the
        // token could not be removed on the server), invalidate the token at
        // Firebase: the backend drops a dead token on its next send, and the
        // next user of this device gets a fresh one.
        final prefs = _ref.read(sharedPreferencesProvider);
        if (_userId != null || _logoutRequested || prefs.getBool(registeredKey) == true) {
          _deleteFcmToken();
        }
        _userId = null;
        _token = null;
        _logoutRequested = false;
      default:
        // Loading, offline, or the same user reloaded: nothing changes.
        break;
    }
  }

  Future<void> _register(String userId) async {
    final port = _port!;
    try {
      final prefs = _ref.read(sharedPreferencesProvider);
      final bool granted;
      if (prefs.getBool(askedKey) == true) {
        granted = await port.hasPermission();
      } else {
        granted = await port.requestPermission();
        await prefs.setBool(askedKey, true);
      }
      if (!granted || _userId != userId) return;
      final token = await port.getToken();
      if (token == null || _userId != userId) return;
      await _send(token);
    } catch (e) {
      // Tokens and user data stay out of the logs.
      debugPrint('Push: cannot register this device: ${e.runtimeType}');
    }
  }

  void _onTokenRefresh(String token) {
    if (_userId == null) return;
    final previous = _pending ?? Future<void>.value();
    _pending = previous.then((_) async {
      if (_userId == null) return;
      try {
        await _send(token);
      } catch (e) {
        debugPrint('Push: cannot register the refreshed token: ${e.runtimeType}');
      }
    });
  }

  Future<void> _send(String token) async {
    final platform = switch (_ref.read(pushPlatformProvider)!) {
      PushPlatform.android => DeviceTokenRequestPlatformEnum.ANDROID,
      PushPlatform.web => DeviceTokenRequestPlatformEnum.WEB,
    };
    await _ref
        .read(apiClientProvider)
        .getNotificationsApi()
        .registerDeviceToken(
          deviceTokenRequest: DeviceTokenRequest(
            (b) => b
              ..platform = platform
              ..token = token,
          ),
        );
    _token = token;
    await _ref.read(sharedPreferencesProvider).setBool(registeredKey, true);
  }

  /// Removes this device's token for the signed-in user. Best effort: never
  /// throws and never takes longer than [unregisterTimeout]. Must run while
  /// the session is still valid (the call is authenticated).
  Future<void> unregister() async {
    final port = _port;
    if (port == null) return;
    _logoutRequested = true;
    try {
      await _removeFromServer(port).timeout(unregisterTimeout);
    } catch (e) {
      debugPrint('Push: cannot remove this device token: ${e.runtimeType}');
    }
    // The sign-out that follows also invalidates the token at Firebase.
  }

  void _deleteFcmToken() {
    final port = _port;
    if (port == null) return;
    final previous = _pending ?? Future<void>.value();
    final prefs = _ref.read(sharedPreferencesProvider);
    // After any registration still in flight, so it cannot re-create the
    // token; not awaited by anyone (it does not touch the session). The
    // notifications already shown for the previous user are closed too.
    _pending = previous
        .then((_) async {
          await port.clearShownNotifications().catchError((Object e) {
            debugPrint('Push: cannot close shown notifications: ${e.runtimeType}');
          });
          await port.deleteToken();
          await prefs.remove(registeredKey);
        })
        .catchError((Object e) {
          debugPrint('Push: cannot delete the FCM token: ${e.runtimeType}');
        });
  }

  Future<void> _removeFromServer(PushMessagingPort port) async {
    await _pending;
    final token = _token ?? (await port.hasPermission() ? await port.getToken() : null);
    if (token == null) return;
    await _ref
        .read(apiClientProvider)
        .getNotificationsApi()
        .removeDeviceToken(deviceTokenRemoveRequest: DeviceTokenRemoveRequest((b) => b.token = token));
    _token = null;
  }

  void _open(Map<String, Object?> data) {
    final sid = data['studentId'];
    final router = _ref.read(routerProvider);
    if (sid is String && _studentId.hasMatch(sid)) {
      // Home first, so back from the child returns to the home tab.
      router
        ..go('/')
        ..push('/children/$sid');
    } else {
      router.go('/notifications');
    }
  }

  void _dispose() {
    _logoutHooks?.remove(unregister);
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    _subscriptions.clear();
  }
}

/// Listened to by `main` for the app's lifetime.
final pushRegistrationProvider = Provider<PushRegistration>((ref) {
  final registration = PushRegistration(ref);
  ref.onDispose(registration._dispose);
  registration._start();
  return registration;
});
