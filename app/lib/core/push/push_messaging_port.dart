import 'package:flutter/foundation.dart';

/// The platforms that receive push notifications, as the backend names them.
enum PushPlatform { android, web }

/// Which push platform this build is, or null where push is not offered
/// (macOS, iOS, desktop): those builds never touch Firebase.
PushPlatform? resolvePushPlatform({required bool web, required TargetPlatform platform}) {
  if (web) return PushPlatform.web;
  return platform == TargetPlatform.android ? PushPlatform.android : null;
}

/// The small slice of Firebase Cloud Messaging the app uses. The real
/// implementation wraps `FirebaseMessaging`; widget tests plug in a fake, so
/// no test ever needs Firebase.
abstract interface class PushMessagingPort {
  /// Shows the system permission prompt (Android 13+, Web). True when granted.
  Future<bool> requestPermission();

  /// Whether notifications are allowed now, without prompting.
  Future<bool> hasPermission();

  /// This device's FCM token, or null when none is available.
  Future<String?> getToken();

  /// Invalidates this device's FCM token at Firebase.
  Future<void> deleteToken();

  /// Closes the notifications this app already shows (web), best effort.
  Future<void> clearShownNotifications();

  /// Emits the new token whenever Firebase rotates it.
  Stream<String> get onTokenRefresh;

  /// The `data` of the notification whose tap launched the app, if any.
  Future<Map<String, Object?>?> initialNotification();

  /// The `data` of each notification tapped while the app is running.
  Stream<Map<String, Object?>> get onNotificationOpened;
}
