// The FCM registration-token API is deprecated in firebase_messaging 17; see
// FirebasePushMessagingPort for why it is still the right one here.
// ignore_for_file: deprecated_member_use
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'push_messaging_port.dart';
import 'sw_notification_clicks.dart' if (dart.library.js_interop) 'sw_notification_clicks_web.dart';

/// [PushMessagingPort] backed by `FirebaseMessaging`, created by `main` on
/// Android and Web only.
///
/// Firebase initialises in the background ([ready]): on the web it loads the
/// JS SDK from the network, and app start must never wait for that. Every
/// call waits for it first; if it failed, calls throw (the caller treats push
/// as best effort) and the streams stay empty.
///
/// It uses FCM *registration tokens* (`getToken`/`onTokenRefresh`/
/// `deleteToken`), deprecated in firebase_messaging 17 in favour of the new
/// Installation-ID `register()` API. The backend sends with
/// `Message.setToken(registrationToken)` (firebase-admin), so the token API is
/// the one that matches it; moving to FID direct-send is a backend change too.
class FirebasePushMessagingPort implements PushMessagingPort {
  FirebasePushMessagingPort({required this.ready, required this.vapidKey});

  /// Completes with true once `Firebase.initializeApp` succeeded.
  final Future<bool> ready;

  /// Web Push public key, used by `getToken` on the web only.
  final String vapidKey;

  Future<FirebaseMessaging> _messaging() async {
    if (!await ready) throw StateError('Firebase is not available');
    return FirebaseMessaging.instance;
  }

  Stream<T> _whenReady<T>(Stream<T> Function() stream) =>
      Stream.fromFuture(ready).asyncExpand((ok) => ok ? stream() : Stream<T>.empty());

  static bool _allowed(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized || status == AuthorizationStatus.provisional;

  @override
  Future<bool> requestPermission() async =>
      _allowed((await (await _messaging()).requestPermission()).authorizationStatus);

  @override
  Future<bool> hasPermission() async =>
      _allowed((await (await _messaging()).getNotificationSettings()).authorizationStatus);

  @override
  Future<String?> getToken() async => (await _messaging()).getToken(vapidKey: kIsWeb ? vapidKey : null);

  @override
  Future<void> deleteToken() async => (await _messaging()).deleteToken();

  @override
  Future<void> clearShownNotifications() async {
    // Android: clearing the notification shade is a follow-up.
    if (kIsWeb) await closeShownWebNotifications();
  }

  @override
  Stream<String> get onTokenRefresh => _whenReady(() => FirebaseMessaging.instance.onTokenRefresh);

  @override
  Future<Map<String, Object?>?> initialNotification() async {
    // On the web a tapped notification opens the page at `/children/<id>`
    // itself (firebase-messaging-sw.js): there is no launch message.
    if (kIsWeb || !await ready) return null;
    return (await FirebaseMessaging.instance.getInitialMessage())?.data;
  }

  @override
  Stream<Map<String, Object?>> get onNotificationOpened => kIsWeb
      // The service worker posts the click to the open tab.
      ? serviceWorkerNotificationClicks()
      : _whenReady(() => FirebaseMessaging.onMessageOpenedApp.map((m) => m.data));
}
