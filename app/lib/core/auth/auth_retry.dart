import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../outbox/outbox_providers.dart' show connectivityChangesProvider;
import 'auth_controller.dart';

/// Re-runs a failed session restore when connectivity returns or the app
/// resumes. Listened to once from `main`.
final authRetryProvider = Provider<void>((ref) {
  void retry() => unawaited(ref.read(authControllerProvider.notifier).retryIfOffline());

  final lifecycle = AppLifecycleListener(onResume: retry);
  ref.onDispose(lifecycle.dispose);

  final sub = ref.watch(connectivityChangesProvider).listen(
    (results) {
      if (results.any((r) => r != ConnectivityResult.none)) retry();
    },
    onError: (Object e) => debugPrint('Auth: connectivity stream failed: $e'),
  );
  ref.onDispose(sub.cancel);
});
