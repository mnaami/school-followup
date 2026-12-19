import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../api.dart';
import '../auth/auth_controller.dart';
import '../storage/local_db.dart';
import 'outbox_item.dart';
import 'outbox_store.dart';
import 'sync_engine.dart';

part 'outbox_providers.g.dart';

@Riverpod(keepAlive: true)
OutboxStore outboxStore(Ref ref) => OutboxStore(ref.watch(localDbProvider));

/// The signed-in user's id, or null when signed out (or still restoring).
@Riverpod(keepAlive: true)
String? currentUserId(Ref ref) {
  final auth = ref.watch(authControllerProvider).value;
  return auth is SignedIn ? auth.me.id : null;
}

@Riverpod(keepAlive: true)
SyncEngine syncEngine(Ref ref) {
  final engine = SyncEngine(
    store: ref.watch(outboxStoreProvider),
    dio: ref.watch(dioProvider),
    currentUserId: () => ref.read(currentUserIdProvider),
  );
  ref.onDispose(engine.dispose);
  return engine;
}

/// Network-change events (overridden in tests: the plugin has no test host).
final connectivityChangesProvider = Provider<Stream<List<ConnectivityResult>>>(
  (ref) => Connectivity().onConnectivityChanged,
);

/// Wires the sync triggers for the app's lifetime: app start, app resume,
/// connectivity regained and sign-in. (Enqueue and the engine's own wake-up
/// timer — the backoff, checked at least every 30 s while items are pending —
/// trigger it from inside the engine.) Listened to once from `main`.
@Riverpod(keepAlive: true)
SyncEngine outboxSync(Ref ref) {
  final engine = ref.watch(syncEngineProvider);
  unawaited(engine.start());

  final lifecycle = AppLifecycleListener(onResume: () => unawaited(engine.run(force: true)));
  ref.onDispose(lifecycle.dispose);

  final sub = ref.watch(connectivityChangesProvider).listen(
    (results) {
      if (results.any((r) => r != ConnectivityResult.none)) unawaited(engine.run(force: true));
    },
    onError: (Object e) => debugPrint('Outbox: connectivity stream failed: $e'),
  );
  ref.onDispose(sub.cancel);

  ref.listen(currentUserIdProvider, (previous, next) {
    if (next != null && next != previous) unawaited(engine.run(force: true));
  });
  return engine;
}

/// The current user's outbox items, oldest save first. If the local database
/// cannot be read the outbox shows as empty (logged) rather than erroring:
/// the failed open is cached by [localDbProvider], so retrying cannot help,
/// and a save will surface the failure itself when it tries to enqueue.
@riverpod
Stream<List<OutboxItem>> outboxItems(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(outboxStoreProvider).watch(userId: userId).transform(
        StreamTransformer.fromHandlers(handleError: (e, st, sink) {
          debugPrint('Outbox: cannot read the outbox: $e');
          sink.add(const []);
        }),
      );
}

/// Saves not yet accepted by the server (pending or being sent).
@riverpod
int pendingCount(Ref ref) =>
    ref.watch(outboxItemsProvider).value?.where((i) => i.status != OutboxStatus.failed).length ?? 0;

/// Saves the server refused for good; they wait for the teacher to retry or discard.
@riverpod
List<OutboxItem> failedItems(Ref ref) => [
      for (final i in ref.watch(outboxItemsProvider).value ?? const <OutboxItem>[])
        if (i.status == OutboxStatus.failed) i,
    ];
