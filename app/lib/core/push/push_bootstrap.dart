import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';
import 'firebase_push_messaging_port.dart';
import 'push_messaging_port.dart';

/// Initialises Firebase with the given options.
typedef FirebaseInitializer = Future<void> Function(FirebaseOptions options);

Future<void> _initializeFirebase(FirebaseOptions options) => Firebase.initializeApp(options: options);

/// The push port for this build, or null when push is off: not Android or
/// Web (macOS and other builds never touch Firebase), or the platform's
/// Firebase API key was not supplied at build time (`flutter run` without
/// `--dart-define-from-file`, tests). Then Firebase is never initialised.
///
/// Firebase initialises in the background so start-up never waits on the
/// network; a failure leaves the app working without push.
PushMessagingPort? createPushPort({
  required bool web,
  required TargetPlatform platform,
  String webApiKey = firebaseWebApiKey,
  String androidApiKey = firebaseAndroidApiKey,
  FirebaseInitializer initialize = _initializeFirebase,
  String vapidKey = webPushVapidKey,
}) {
  if (resolvePushPlatform(web: web, platform: platform) == null) return null;
  final options = DefaultFirebaseOptions.forPlatform(
    web: web,
    platform: platform,
    webApiKey: webApiKey,
    androidApiKey: androidApiKey,
  );
  if (options == null) {
    debugPrint('Push: disabled, no Firebase API key in this build (see app/README.md).');
    return null;
  }
  final ready = initialize(options).then(
    (_) => true,
    onError: (Object e) {
      debugPrint('Push: Firebase unavailable, continuing without push: ${e.runtimeType}');
      return false;
    },
  );
  return FirebasePushMessagingPort(ready: ready, vapidKey: vapidKey);
}
