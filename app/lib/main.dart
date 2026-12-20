import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/auth/auth_controller.dart';
import 'core/auth/auth_retry.dart';
import 'core/outbox/outbox_providers.dart';
import 'core/push/firebase_push_messaging_port.dart';
import 'core/push/push_messaging_port.dart';
import 'core/push/push_registration.dart';
import 'core/retry_policy.dart';
import 'firebase_options.dart';

Future<void> main() async {
  // Real paths (`/invitations/<token>`), not `#/…`: the backend's email links
  // are plain paths. A no-op outside the web.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    retry: appRetry,
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      pushMessagingPortProvider.overrideWithValue(_pushPort()),
    ],
  );
  // The outbox sends queued session saves for the app's whole lifetime. A
  // listener (not a read) keeps its triggers active: Riverpod pauses the
  // subscriptions of providers nobody listens to.
  container.listen(outboxSyncProvider, (_, _) {});
  container.listen(authRetryProvider, (_, _) {});
  container.listen(pushRegistrationProvider, (_, _) {});
  runApp(UncontrolledProviderScope(container: container, child: const SchoolFollowupApp()));
}

/// Push (Firebase) on Android and Web only; macOS and other builds never
/// touch Firebase. Firebase initialises in the background so start-up never
/// waits on the network; a failure leaves the app working without push.
PushMessagingPort? _pushPort() {
  if (resolvePushPlatform(web: kIsWeb, platform: defaultTargetPlatform) == null) return null;
  final ready = Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform).then(
    (_) => true,
    onError: (Object e) {
      debugPrint('Push: Firebase unavailable, continuing without push: ${e.runtimeType}');
      return false;
    },
  );
  return FirebasePushMessagingPort(ready: ready, vapidKey: webPushVapidKey);
}
