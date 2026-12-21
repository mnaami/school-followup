import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/auth/auth_controller.dart';
import 'core/auth/auth_retry.dart';
import 'core/brand/web_splash.dart';
import 'core/l10n/app_language.dart';
import 'core/outbox/outbox_providers.dart';
import 'core/push/push_bootstrap.dart';
import 'core/push/push_registration.dart';
import 'core/retry_policy.dart';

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
      pushMessagingPortProvider.overrideWithValue(createPushPort(web: kIsWeb, platform: defaultTargetPlatform)),
    ],
  );
  // The outbox sends queued session saves for the app's whole lifetime. A
  // listener (not a read) keeps its triggers active: Riverpod pauses the
  // subscriptions of providers nobody listens to.
  container.listen(outboxSyncProvider, (_, _) {});
  container.listen(authRetryProvider, (_, _) {});
  container.listen(languageSyncProvider, (_, _) {});
  container.listen(pushRegistrationProvider, (_, _) {});
  runApp(UncontrolledProviderScope(container: container, child: const SchoolFollowupApp()));
  WidgetsBinding.instance.addPostFrameCallback((_) => removeWebSplash());
}
