import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/outbox/outbox_store.dart';
import 'package:school_followup/core/outbox/sync_engine.dart';
import 'package:sembast/sembast_memory.dart';

import 'outbox_fakes.dart';

/// A store whose next [update] calls matching [failWhen] throw.
class _FlakyStore extends OutboxStore {
  _FlakyStore(super.db);

  bool Function(OutboxItem? current)? failWhen;
  int failures = 0;

  @override
  Future<OutboxItem?> update(String sessionId, OutboxItem? Function(OutboxItem? current) change) {
    final rule = failWhen;
    if (rule == null) return super.update(sessionId, change);
    return super.update(sessionId, (c) {
      if (rule(c)) {
        failures++;
        failWhen = null;
        throw StateError('disk full');
      }
      return change(c);
    });
  }
}

OutboxItem _pendingItem(String id, String user, DateTime at, {int revision = 1, DateTime? savedAt}) => OutboxItem(
      sessionId: id,
      institutionId: 'i1',
      userId: user,
      body: _body(id),
      status: OutboxStatus.pending,
      attempts: 0,
      nextAttemptAt: at,
      updatedAt: savedAt ?? at,
      revision: revision,
    );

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
  late Future<Database> db;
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
    db = databaseFactoryMemory.openDatabase('outbox-${dbCount++}');
    store = OutboxStore(db);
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

  test('an accepted save is announced with its institution; a failed one is not', () async {
    final sent = <String>[];
    final sub = engine.sent.listen(sent.add);
    api.script.addAll(const [Answer.network(), Answer.status(422, detail: 'bad')]);
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run();
    await engine.enqueue('i1', 's2', _body('v2'));
    await engine.run();
    await Future<void>.delayed(Duration.zero);
    expect(sent, isEmpty, reason: 'a retry and a refusal are not accepted saves');

    time.advance(const Duration(seconds: 2));
    time.active.single.fire();
    await engine.run();
    await Future<void>.delayed(Duration.zero);
    expect(sent, ['i1']);
    await sub.cancel();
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
    final failed = (await store.get('s1'))!;
    expect(await engine.discard('s1', revision: failed.revision), isTrue);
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

  test('discard racing a newer edit keeps the newer edit', () async {
    api.script.add(const Answer.status(409, detail: 'Entry id already used'));
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run();
    final shown = (await store.get('s1'))!; // what the sheet showed
    expect(shown.status, OutboxStatus.failed);

    // The teacher saves again while the discard confirm dialog is open.
    user = 'u1';
    api.script.add(const Answer.network());
    await engine.enqueue('i1', 's1', _body('v2'));
    await engine.run();

    expect(await engine.discard('s1', revision: shown.revision), isFalse);
    final kept = (await store.get('s1'))!;
    expect(kept.body, _body('v2'));
    expect(kept.status, OutboxStatus.pending);
  });

  test('discard never deletes a pending item', () async {
    await store.put(_pendingItem('s1', 'u1', time.now));
    expect(await engine.discard('s1', revision: 1), isFalse);
    expect(await store.get('s1'), isNotNull);
  });

  test('a backing-off or failed session does not hold up another one', () async {
    api.script.addAll(const [
      Answer.network(), // A backs off
      Answer.status(410, detail: 'Session was deleted'), // B fails
    ]);
    await store.put(_pendingItem('a', 'u1', time.now));
    await store.put(_pendingItem('b', 'u1', time.now, savedAt: time.now.add(const Duration(milliseconds: 1))));
    await store.put(_pendingItem('c', 'u1', time.now, savedAt: time.now.add(const Duration(milliseconds: 2))));
    await engine.run();

    expect(api.puts.map((p) => p.body), [_body('a'), _body('b'), _body('c')]);
    expect((await store.get('a'))!.status, OutboxStatus.pending);
    expect((await store.get('b'))!.status, OutboxStatus.failed);
    expect(await store.get('c'), isNull, reason: 'C was still sent');
  });

  for (final status in const [408, 429]) {
    test('$status is retried, not failed', () async {
      api.script.add(Answer.status(status, detail: 'later'));
      await engine.enqueue('i1', 's1', _body('v1'));
      await engine.run();
      final item = (await store.get('s1'))!;
      expect(item.status, OutboxStatus.pending);
      expect(item.attempts, 1);
      expect(item.lastStatus, status);
    });
  }

  test('enqueue surfaces a store failure to the caller', () async {
    final flaky = _FlakyStore(db)..failWhen = (_) => true;
    engine.dispose();
    engine = newEngine(flaky);
    await expectLater(engine.enqueue('i1', 's1', _body('v1')), throwsStateError);
    expect(await store.all(), isEmpty);
  });

  test('if recording the send result fails the item goes back to pending', () async {
    final flaky = _FlakyStore(db);
    engine.dispose();
    engine = newEngine(flaky);
    // Fail the update that would record the 200 (the item is `sending` then).
    flaky.failWhen = (c) => c?.status == OutboxStatus.sending;
    await flaky.put(_pendingItem('s1', 'u1', time.now));
    await engine.run();

    expect(flaky.failures, 1);
    expect(api.puts, hasLength(1));
    final item = (await store.get('s1'))!;
    expect(item.status, OutboxStatus.pending, reason: 'not stuck sending');
    expect(item.nextAttemptAt.isAfter(time.now), isTrue);

    await engine.run(force: true);
    expect(await store.all(), isEmpty, reason: 'resent (idempotent) and removed');
  });

  test('an unreadable record is kept and skipped; the others still send', () async {
    final raw = stringMapStoreFactory.store('outbox');
    final d = await db;
    await raw.record('bad').put(d, {'userId': 'u1', 'status': 'pending', 'updatedAt': '2026-01-01'});
    await raw.record('future').put(d, {
      ..._pendingItem('future', 'u1', time.now).toJson(),
      'schemaVersion': OutboxItem.currentSchemaVersion + 1,
    });
    await engine.enqueue('i1', 's1', _body('v1'));
    await engine.run(force: true);

    expect(api.puts.map((p) => p.body), [_body('v1')]);
    final snap = await store.read(userId: 'u1');
    expect(snap.items, isEmpty);
    expect(snap.unreadable, 2);
    expect(await raw.record('bad').get(d), isNotNull, reason: 'user data is never deleted');
    expect(await raw.record('future').get(d), isNotNull);
  });
}
