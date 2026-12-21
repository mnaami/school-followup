import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/api.dart';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/outbox/outbox_providers.dart';
import 'package:school_followup/core/outbox/outbox_store.dart';
import 'package:school_followup/core/storage/local_db.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:school_followup/core/retry_policy.dart';

import 'outbox_fakes.dart';

class _User extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? id) => state = id;
}

final _userProvider = NotifierProvider<_User, String?>(_User.new);

OutboxItem _item(String id) {
  final now = DateTime.now();
  return OutboxItem(
    sessionId: id,
    institutionId: 'i1',
    userId: 'u1',
    body: {'n': id},
    status: OutboxStatus.pending,
    attempts: 3,
    // Backing off: only a forced run (a trigger) sends it now.
    nextAttemptAt: now.add(const Duration(minutes: 5)),
    updatedAt: now,
    revision: 1,
  );
}

/// For "nothing was sent" checks: a short real wait (a positive check polls).
Future<void> _tick() => Future<void>.delayed(const Duration(milliseconds: 30));

/// Polls [done] every 10 ms, at most 50 times; the caller's expect then
/// reports what is missing.
Future<void> _until(FutureOr<bool> Function() done) async {
  for (var i = 0; i < 50; i++) {
    if (await done()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  testWidgets('sign-in, connectivity regained and app resume each send at once', (tester) async {
    await tester.runAsync(() async {
      final api = FakeSessionsApi();
      final connectivity = StreamController<List<ConnectivityResult>>();
      final db = await databaseFactoryMemory.openDatabase('sync-wiring');
      final store = OutboxStore(Future.value(db));
      await store.put(_item('s1'));

      final container = ProviderContainer(retry: appRetry, overrides: [
        localDbProvider.overrideWithValue(Future.value(db)),
        dioProvider.overrideWithValue(fakeDio(api)),
        connectivityChangesProvider.overrideWithValue(connectivity.stream),
        currentUserIdProvider.overrideWith((ref) => ref.watch(_userProvider)),
      ]);
      addTearDown(container.dispose);
      addTearDown(connectivity.close);

      container.listen(outboxSyncProvider, (_, _) {});
      await _tick();
      expect(api.puts, isEmpty, reason: 'signed out: paused');

      container.read(_userProvider.notifier).set('u1');
      await _until(() => api.puts.isNotEmpty);
      expect(api.puts.map((p) => p.body['n']), ['s1'], reason: 'sign-in triggers a run');

      await store.put(_item('s2'));
      connectivity.add([ConnectivityResult.none]);
      await _tick();
      expect(api.puts, hasLength(1), reason: 'still offline');
      connectivity.add([ConnectivityResult.wifi]);
      await _until(() => api.puts.length >= 2);
      expect(api.puts.map((p) => p.body['n']), ['s1', 's2']);

      await store.put(_item('s3'));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _until(() async => api.puts.length >= 3 && (await store.all()).isEmpty);
      expect(api.puts.map((p) => p.body['n']), ['s1', 's2', 's3']);
      expect(await store.all(), isEmpty);
    });
  });

  testWidgets('app start sends what a killed app left behind', (tester) async {
    await tester.runAsync(() async {
      final api = FakeSessionsApi();
      final db = await databaseFactoryMemory.openDatabase('sync-start');
      final store = OutboxStore(Future.value(db));
      await store.put(_item('s1').copyWith(status: OutboxStatus.sending));

      final container = ProviderContainer(retry: appRetry, overrides: [
        localDbProvider.overrideWithValue(Future.value(db)),
        dioProvider.overrideWithValue(fakeDio(api)),
        connectivityChangesProvider.overrideWithValue(const Stream.empty()),
        currentUserIdProvider.overrideWithValue('u1'),
      ]);
      addTearDown(container.dispose);

      container.listen(outboxSyncProvider, (_, _) {});
      await _until(() async => api.puts.isNotEmpty && (await store.all()).isEmpty);
      expect(api.puts.single.body['n'], 's1');
      expect(await store.all(), isEmpty);
    });
  });
}
