import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'outbox_item.dart';
import 'outbox_store.dart';

/// Wait before the next attempt after [attempts] earlier failures:
/// 2 s, 4 s, 8 s … (`2^attempts × 2 s`), capped at 5 minutes.
Duration backoffFor(int attempts) {
  const cap = Duration(minutes: 5);
  if (attempts >= 8) return cap; // 2^8 × 2 s = 512 s > cap (and no overflow)
  final d = Duration(seconds: 2 << attempts);
  return d > cap ? cap : d;
}

/// Sends queued session saves as idempotent `PUT /institutions/{iid}/sessions/{id}`.
///
/// * One item at a time: [run] is single-flight; calling it while a run is in
///   progress makes that run go round once more instead of starting another.
/// * 2xx removes the item — unless it was edited meanwhile (newer [OutboxItem.revision]),
///   in which case the newer body stays queued and is sent next.
/// * No answer, 5xx, 401 (the auth interceptor already refreshed and retried
///   once), 408 and 429 back off by [backoffFor] and retry.
/// * 410 and every other 4xx move the item to `failed` with the server's message.
/// * Only the signed-in user's items are sent; signed out, nothing is sent.
class SyncEngine {
  SyncEngine({
    required OutboxStore store,
    required Dio dio,
    required String? Function() currentUserId,
    DateTime Function()? now,
    Timer Function(Duration, void Function())? createTimer,
  })  : _store = store,
        _dio = dio,
        _currentUserId = currentUserId,
        _now = now ?? DateTime.now,
        _createTimer = createTimer ?? Timer.new;

  /// Longest sleep while items are pending: a safety-net check every 30 s.
  static const maxWait = Duration(seconds: 30);

  final OutboxStore _store;
  final Dio _dio;
  final String? Function() _currentUserId;
  final DateTime Function() _now;
  final Timer Function(Duration, void Function()) _createTimer;

  final StreamController<String> _sent = StreamController<String>.broadcast();

  /// The institution id of every save the server accepted, so screens built
  /// from server data (the staff home) can refetch.
  Stream<String> get sent => _sent.stream;

  Completer<void>? _running;
  bool _again = false;
  Timer? _wake;
  bool _disposed = false;

  /// App start: un-stick items left `sending` by a killed app, then send.
  Future<void> start() async {
    await recover();
    await run(force: true);
  }

  /// Reverts every `sending` item to `pending`. Only meaningful at start-up,
  /// before any run: the send it was waiting for died with the old process.
  Future<void> recover() => _guard(() async {
        if (_running != null) return;
        for (final item in await _store.all()) {
          if (item.status != OutboxStatus.sending) continue;
          await _store.update(
            item.sessionId,
            (c) => c != null && c.status == OutboxStatus.sending ? c.copyWith(status: OutboxStatus.pending) : c,
          );
        }
      });

  /// Queues [body] for session [sessionId] (replacing any earlier unsent
  /// save of it) and starts sending. Throws [StateError] when signed out.
  Future<void> enqueue(String institutionId, String sessionId, Map<String, Object?> body, {String? label}) async {
    final userId = _currentUserId();
    if (userId == null) throw StateError('No signed-in user to queue the session for');
    final now = _now();
    await _store.update(
      sessionId,
      (current) => OutboxItem(
        sessionId: sessionId,
        institutionId: institutionId,
        userId: userId,
        body: body,
        status: OutboxStatus.pending,
        attempts: 0,
        nextAttemptAt: now,
        updatedAt: now,
        revision: (current?.revision ?? 0) + 1,
        label: label ?? current?.label,
      ),
    );
    unawaited(run());
  }

  /// Puts a failed item back in the queue (attempts reset) and starts sending.
  Future<void> retry(String sessionId) async {
    await _store.update(
      sessionId,
      (c) => c != null && c.status == OutboxStatus.failed
          ? c.copyWith(status: OutboxStatus.pending, attempts: 0, nextAttemptAt: _now(), clearError: true)
          : c,
    );
    unawaited(run());
  }

  /// Deletes a failed item for good — only if it is still the failed
  /// [revision] the teacher chose to discard. A newer save of the session
  /// (made while the confirm dialog was open) is kept. Returns whether it
  /// was deleted.
  Future<bool> discard(String sessionId, {required int revision}) async {
    var deleted = false;
    await _store.update(sessionId, (c) {
      if (c == null || c.status != OutboxStatus.failed || c.revision != revision) return c;
      deleted = true;
      return null;
    });
    return deleted;
  }

  /// Sends the current user's due items, one at a time. [force] makes every
  /// pending item due now (connectivity regained, app resumed, sign-in).
  /// Never throws.
  Future<void> run({bool force = false}) async {
    if (_disposed) return;
    if (force) await _guard(_makeDue);
    final running = _running;
    if (running != null) {
      _again = true;
      return running.future;
    }
    final done = _running = Completer<void>();
    try {
      do {
        _again = false;
        await _guard(_drain);
        if (!_again) await _guard(_schedule);
      } while (_again && !_disposed);
    } finally {
      _running = null;
      done.complete();
    }
  }

  void dispose() {
    _disposed = true;
    unawaited(_sent.close());
    _wake?.cancel();
    _wake = null;
  }

  Future<void> _makeDue() async {
    final userId = _currentUserId();
    if (userId == null) return;
    final now = _now();
    for (final item in await _store.all(userId: userId)) {
      if (item.status != OutboxStatus.pending || !item.nextAttemptAt.isAfter(now)) continue;
      await _store.update(
        item.sessionId,
        (c) => c != null && c.status == OutboxStatus.pending ? c.copyWith(nextAttemptAt: now) : c,
      );
    }
  }

  Future<void> _drain() async {
    while (!_disposed) {
      final userId = _currentUserId();
      if (userId == null) return;
      final now = _now();
      final due = (await _store.all(userId: userId))
          .where((i) => i.status == OutboxStatus.pending && !i.nextAttemptAt.isAfter(now));
      if (due.isEmpty) return;
      await _send(due.first);
    }
  }

  Future<void> _send(OutboxItem item) async {
    final rev = item.revision;
    final marked = await _store.update(
      item.sessionId,
      (c) => c != null && c.revision == rev && c.status == OutboxStatus.pending
          ? c.copyWith(status: OutboxStatus.sending)
          : c,
    );
    if (marked == null || marked.revision != rev || marked.status != OutboxStatus.sending) return;

    _Outcome outcome;
    try {
      await _dio.put<Object?>(
        '/api/v1/institutions/${Uri.encodeComponent(item.institutionId)}'
        '/sessions/${Uri.encodeComponent(item.sessionId)}',
        data: item.body,
      );
      outcome = const _Outcome.sent();
    } on DioException catch (e) {
      outcome = _classify(e);
    } catch (e) {
      outcome = _Outcome.retry(null, e.toString());
    }

    try {
      await _applyOutcome(item.sessionId, rev, outcome);
      if (outcome.kind == _Kind.sent && !_sent.isClosed) _sent.add(item.institutionId);
    } catch (e) {
      // Recording the result failed: don't leave the item stuck `sending`
      // until the next start. Resending is harmless (the PUT is idempotent).
      debugPrint('Outbox: could not record the send result of ${item.sessionId}: $e');
      await _store.update(
        item.sessionId,
        (c) => c != null && c.revision == rev && c.status == OutboxStatus.sending
            ? c.copyWith(
                status: OutboxStatus.pending,
                attempts: c.attempts + 1,
                nextAttemptAt: _now().add(backoffFor(c.attempts)),
              )
            : c,
      );
    }
  }

  Future<void> _applyOutcome(String sessionId, int rev, _Outcome outcome) async {
    await _store.update(sessionId, (c) {
      // Discarded meanwhile, or edited meanwhile: the newer state wins.
      if (c == null || c.revision != rev) return c;
      return switch (outcome) {
        _Outcome(kind: _Kind.sent) => null,
        _Outcome(kind: _Kind.failed) => c.withResult(
            status: OutboxStatus.failed,
            lastStatus: outcome.status,
            lastError: outcome.message,
          ),
        _Outcome(kind: _Kind.retry) => c.withResult(
            status: OutboxStatus.pending,
            attempts: c.attempts + 1,
            nextAttemptAt: _now().add(backoffFor(c.attempts)),
            lastStatus: outcome.status,
            lastError: outcome.message,
          ),
      };
    });
  }

  static _Outcome _classify(DioException e) {
    final status = e.response?.statusCode;
    if (status == null) return _Outcome.retry(null, e.message ?? e.type.name);
    final data = e.response?.data;
    final detail = data is Map ? (data['detail'] ?? data['title'])?.toString() : null;
    final message = detail ?? 'HTTP $status';
    final permanent = status >= 400 && status < 500 && status != 401 && status != 408 && status != 429;
    return permanent ? _Outcome.failed(status, message) : _Outcome.retry(status, message);
  }

  /// Wakes up at the earliest due item, but at least every [maxWait].
  Future<void> _schedule() async {
    final userId = _currentUserId();
    final pending = userId == null || _disposed
        ? const <OutboxItem>[]
        : (await _store.all(userId: userId)).where((i) => i.status == OutboxStatus.pending).toList();
    _wake?.cancel();
    _wake = null;
    if (pending.isEmpty || _disposed) return;
    final earliest = pending.map((i) => i.nextAttemptAt).reduce((a, b) => a.isBefore(b) ? a : b);
    var wait = earliest.difference(_now());
    if (wait.isNegative) wait = Duration.zero;
    if (wait > maxWait) wait = maxWait;
    _wake = _createTimer(wait, () => unawaited(run()));
  }

  static Future<void> _guard(Future<void> Function() body) async {
    try {
      await body();
    } catch (e, st) {
      debugPrint('Outbox: $e\n$st');
    }
  }
}

enum _Kind { sent, retry, failed }

class _Outcome {
  const _Outcome.sent() : kind = _Kind.sent, status = null, message = null;
  const _Outcome.retry(this.status, this.message) : kind = _Kind.retry;
  const _Outcome.failed(this.status, this.message) : kind = _Kind.failed;

  final _Kind kind;
  final int? status;
  final String? message;
}
