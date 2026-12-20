import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../outbox/outbox_providers.dart' show connectivityChangesProvider;
import 'auth_controller.dart';

/// Re-runs a failed session restore when connectivity returns or the app
/// resumes, and reloads `/me` on resume while signed in (a staff member may
/// have linked the user to a child meanwhile: `childrenCount` drives the
/// «أبنائي» card and the bell). Listened to once from `main`.
final authRetryProvider = Provider<void>((ref) {
  AuthController auth() => ref.read(authControllerProvider.notifier);
  void retry() => unawaited(auth().retryIfOffline());

  final lifecycle = AppLifecycleListener(
    onResume: () {
      retry();
      // Each is a no-op unless the state fits (Offline / SignedIn).
      unawaited(auth().refreshMe());
    },
  );
  ref.onDispose(lifecycle.dispose);

  final sub = ref.watch(connectivityChangesProvider).listen(
    (results) {
      if (results.any((r) => r != ConnectivityResult.none)) retry();
    },
    onError: (Object e) => debugPrint('Auth: connectivity stream failed: $e'),
  );
  ref.onDispose(sub.cancel);
});
