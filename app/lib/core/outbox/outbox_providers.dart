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

/// The current user's outbox: readable items (oldest save first) and the
/// count of unreadable records. If the outbox itself cannot be read, the
/// snapshot says so ([OutboxSnapshot.readFailed]) so the badge can warn
/// instead of pretending nothing is pending (a failed open is cached by
/// [localDbProvider], so an automatic retry could not help).
@riverpod
Stream<OutboxSnapshot> outbox(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const OutboxSnapshot());
  return ref.watch(outboxStoreProvider).watch(userId: userId).transform(
        StreamTransformer.fromHandlers(handleError: (e, st, sink) {
          debugPrint('Outbox: cannot read the outbox: $e');
          sink.add(const OutboxSnapshot(readFailed: true));
        }),
      );
}

/// Saves not yet accepted by the server (pending or being sent).
@riverpod
int pendingCount(Ref ref) =>
    ref.watch(outboxProvider).value?.items.where((i) => i.status != OutboxStatus.failed).length ?? 0;

/// Saves the server refused for good; they wait for the teacher to retry or discard.
@riverpod
List<OutboxItem> failedItems(Ref ref) => [
      for (final i in ref.watch(outboxProvider).value?.items ?? const <OutboxItem>[])
        if (i.status == OutboxStatus.failed) i,
    ];
