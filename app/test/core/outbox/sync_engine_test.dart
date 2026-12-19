import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/outbox/outbox_store.dart';
import 'package:school_followup/core/outbox/sync_engine.dart';
import 'package:sembast/sembast_memory.dart';

import 'outbox_fakes.dart';

const _path = 'PUT /api/v1/institutions/i1/sessions/s1';

Map<String, Object?> _body(String note) => {
      'classId': 'c1',
      'date': '2026-12-19',
      'entries': [
        {'id': 'e1', 'studentId': 's1', 'note': note},
      ],
    };

void main() {
  late FakeSessionsApi api;
  late FakeTime time;
  late OutboxStore store;
  late SyncEngine engine;
  String? user;
  var dbCount = 0;

  SyncEngine newEngine(OutboxStore s) => SyncEngine(
        store: s,
        dio: fakeDio(api),
        currentUserId: () => user,
        now: time.call,
        createTimer: time.create,
      );

  setUp(() async {
    api = FakeSessionsApi();
    time = FakeTime(DateTime.utc(2026, 12, 19, 8));
    user = 'u1';
    store = OutboxStore(databaseFactoryMemory.openDatabase('outbox-${dbCount++}'));
    engine = newEngine(store);
  });

  tearDown(() => engine.dispose());

  test('enqueueThenSuccessRemoves', () async {
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run();

    expect(api.puts, hasLength(1));
    expect(api.puts.single.path, _path);
    expect(api.puts.single.body, _body('v1'));
    expect(await store.all(), isEmpty);
    expect(time.active, isEmpty, reason: 'nothing pending, no wake-up timer');
  });

  test('networkErrorBacksOffAndRetries', () async {
    api.script.addAll(const [Answer.network(), Answer.network(), Answer.network()]);
    final t0 = time.now;
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run();

    final item = (await store.get('s1'))!;
    expect(item.status, OutboxStatus.pending);
    expect(item.attempts, 1);
    expect(item.nextAttemptAt, t0.add(const Duration(seconds: 2)));
    expect(time.active.single.duration, const Duration(seconds: 2));

    // Not due yet: a run does not send.
    time.advance(const Duration(seconds: 1));
    await engine.run();
    expect(api.puts, hasLength(1));

    final delays = <Duration>[];
    for (final wait in const [1, 4, 8]) {
      time.advance(Duration(seconds: wait));
      final timer = time.active.single;
      timer.fire();
      await engine.run();
      if (wait != 8) delays.add(time.active.single.duration);
    }
    expect(delays, const [Duration(seconds: 4), Duration(seconds: 8)]);
    expect(api.puts, hasLength(4), reason: 'three failures, then success');
    expect(await store.all(), isEmpty);
  });

  test('backoff is capped at five minutes', () {
    expect(backoffFor(0), const Duration(seconds: 2));
    expect(backoffFor(1), const Duration(seconds: 4));
    expect(backoffFor(2), const Duration(seconds: 8));
    expect(backoffFor(7), const Duration(seconds: 256));
    expect(backoffFor(8), const Duration(minutes: 5));
    expect(backoffFor(1000), const Duration(minutes: 5));
  });

  test('lastEditWinsForSameSession', () async {
    api.script.add(const Answer.network());
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run();
    expect((await store.get('s1'))!.attempts, 1);

    await engine.enqueue('i1', 's1', _body('v2'));
    await engine.run();

    final all = await store.all();
    expect(all, isEmpty);
    expect(api.puts.map((p) => p.body), [_body('v1'), _body('v2')]);
  });

  test('a new edit replaces the stored body and resets attempts', () async {
    api.script.addAll(const [Answer.network(), Answer.network()]);
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run();
    user = null; // pause so the second edit stays queued
    await expectLater(engine.enqueue('i1', 's1', _body('v2')), throwsStateError);
    user = 'u1';
    await engine.enqueue('i1', 's1', _body('v2'));
    await engine.run();
    final item = (await store.get('s1'))!;
    expect(item.body, _body('v2'));
    expect(item.attempts, 1, reason: 'reset to 0 by the edit, then one failure');
    expect((await store.all()), hasLength(1));
  });

  test('goneMovesToFailedAndIsNotRetried', () async {
    api.script.add(const Answer.status(410, detail: 'Session was deleted'));
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run();

    final item = (await store.get('s1'))!;
    expect(item.status, OutboxStatus.failed);
    expect(item.lastStatus, 410);
    expect(item.lastError, 'Session was deleted');
    expect(time.active, isEmpty);

    await engine.run(force: true);
    time.advance(const Duration(hours: 1));
    await engine.run();
    expect(api.puts, hasLength(1), reason: 'a failed item is never resent on its own');
  });

  test('serverValidationErrorMovesToFailedWithMessage', () async {
    api.script.add(const Answer.status(400, detail: 'Validation failed', errors: {
      'entries[0].ratingLevelId': ['must not be null'],
    }));
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run();

    final item = (await store.get('s1'))!;
    expect(item.status, OutboxStatus.failed);
    expect(item.lastStatus, 400);
    expect(item.lastError, 'Validation failed');
  });

  test('409 is permanent, 5xx keeps retrying', () async {
    api.script.addAll(const [
      Answer.status(503, detail: 'Unavailable'),
      Answer.status(409, detail: 'Entry id already used'),
    ]);
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run();
    final item503 = (await store.get('s1'))!;
    expect(item503.status, OutboxStatus.pending);
    expect(item503.attempts, 1);
    expect(item503.lastStatus, 503);

    await engine.run(force: true);
    final item409 = (await store.get('s1'))!;
    expect(item409.status, OutboxStatus.failed);
    expect(item409.lastError, 'Entry id already used');
  });

  test('survivesRestart', () async {
    final factory = databaseFactoryMemoryFs;
    final name = 'restart-${dbCount++}.db';
    final db = await factory.openDatabase(name);
    store = OutboxStore(Future.value(db));
    engine.dispose();
    engine = newEngine(store);
    api.script.add(const Answer.network());
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run();
    engine.dispose();
    await db.close();

    final reopened = OutboxStore(factory.openDatabase(name));
    final item = (await reopened.get('s1'))!;
    expect(item.status, OutboxStatus.pending);
    expect(item.body, _body('v1'));
    expect(item.institutionId, 'i1');
    expect(item.userId, 'u1');

    engine = newEngine(reopened);
    await engine.start();
    expect(api.puts, hasLength(2));
    expect(await reopened.all(), isEmpty, reason: 'sent once after the restart');
  });

  test('a sending item reverts to pending on restart', () async {
    await store.put(OutboxItem(
      sessionId: 's1',
      institutionId: 'i1',
      userId: 'u1',
      body: _body('v1'),
      status: OutboxStatus.sending,
      attempts: 0,
      nextAttemptAt: time.now,
      updatedAt: time.now,
      revision: 1,
    ));
    await engine.recover();
    expect((await store.get('s1'))!.status, OutboxStatus.pending);

    await engine.start();
    expect(api.puts.single.body, _body('v1'));
    expect(await store.all(), isEmpty);
  });

  test('an edit made while the previous save is being sent is not lost', () async {
    final gate = Completer<void>();
    api.script.add(Answer.held(gate));
    final firstPut = api.received.stream.first;
    await engine.enqueue('i1', 's1', _body('v1'));
    final running = engine.run();
    await firstPut;
    expect((await store.get('s1'))!.status, OutboxStatus.sending);

    await engine.enqueue('i1', 's1', _body('v2'));
    final mid = (await store.get('s1'))!;
    expect(mid.status, OutboxStatus.pending);
    expect(mid.body, _body('v2'));

    gate.complete();
    await running;
    await engine.run();

    expect(api.puts.map((p) => p.body), [_body('v1'), _body('v2')]);
    expect(await store.all(), isEmpty);
  });

  test('items of another user are not sent', () async {
    await store.put(OutboxItem(
      sessionId: 's9',
      institutionId: 'i1',
      userId: 'u2',
      body: _body('theirs'),
      status: OutboxStatus.pending,
      attempts: 0,
      nextAttemptAt: time.now,
      updatedAt: time.now,
      revision: 1,
    ));
    await engine.enqueue('i1', 's1', _body('mine'));
    await engine.run(force: true);

    expect(api.puts.map((p) => p.body), [_body('mine')]);
    expect((await store.get('s9'))!.status, OutboxStatus.pending);
  });

  test('signed out pauses sending until sign-in', () async {
    await engine.enqueue('i1', 's1', _body('v1'));
    // (enqueue's own run may already have sent; use a second item queued while signed out)
    await engine.run();
    api.puts.clear();
    await store.put(OutboxItem(
      sessionId: 's2',
      institutionId: 'i1',
      userId: 'u1',
      body: _body('v2'),
      status: OutboxStatus.pending,
      attempts: 0,
      nextAttemptAt: time.now,
      updatedAt: time.now,
      revision: 1,
    ));
    user = null;
    await engine.run(force: true);
    expect(api.puts, isEmpty);
    expect(time.active, isEmpty, reason: 'no wake-ups while signed out');

    user = 'u1';
    await engine.run(force: true);
    expect(api.puts.single.body, _body('v2'));
  });

  test('retry puts a failed item back in the queue; discard deletes it', () async {
    api.script.addAll(const [
      Answer.status(403, detail: 'Forbidden'),
      Answer.status(404, detail: 'Not found'),
    ]);
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run();
    expect((await store.get('s1'))!.status, OutboxStatus.failed);

    await engine.retry('s1');
    await engine.run();
    final again = (await store.get('s1'))!;
    expect(again.status, OutboxStatus.failed);
    expect(again.lastStatus, 404);
    expect(api.puts, hasLength(2));

    await engine.retry('s1');
    await engine.run();
    expect(await store.all(), isEmpty);
    expect(api.puts, hasLength(3));

    api.script.add(const Answer.status(410, detail: 'Session was deleted'));
    await engine.enqueue('i1', 's1', _body('v2'));
    await engine.run();
    await engine.discard('s1');
    expect(await store.all(), isEmpty);
  });

  test('waits at most 30 s between checks while items are pending', () async {
    api.script.addAll(List.filled(10, const Answer.network()));
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run();
    for (var i = 0; i < 9; i++) {
      await engine.run(force: true);
    }
    final item = (await store.get('s1'))!;
    expect(item.attempts, 10);
    expect(item.nextAttemptAt.difference(time.now), const Duration(minutes: 5));
    expect(time.active.single.duration, const Duration(seconds: 30));
  });
}
