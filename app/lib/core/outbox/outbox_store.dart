import 'package:sembast/sembast.dart';

import 'outbox_item.dart';

/// The outbox, persisted in the `outbox` store of the app's one sembast
/// database (file on Android/macOS, IndexedDB on Web), keyed by session id.
class OutboxStore {
  OutboxStore(this._db);

  final Future<Database> _db;
  final _store = stringMapStoreFactory.store('outbox');

  Future<OutboxItem?> get(String sessionId) async {
    final json = await _store.record(sessionId).get(await _db);
    return json == null ? null : OutboxItem.fromJson(json);
  }

  /// Stores [item], replacing whatever was queued for the same session: the
  /// last edit wins.
  Future<void> put(OutboxItem item) async {
    await _store.record(item.sessionId).put(await _db, item.toJson());
  }

  Future<void> delete(String sessionId) async {
    await _store.record(sessionId).delete(await _db);
  }

  /// Atomically reads the item of [sessionId] and replaces it with what
  /// [change] returns (null deletes it; returning the same instance is a no-op).
  Future<OutboxItem?> update(String sessionId, OutboxItem? Function(OutboxItem? current) change) async {
    final db = await _db;
    return db.transaction((txn) async {
      final ref = _store.record(sessionId);
      final json = await ref.get(txn);
      final current = json == null ? null : OutboxItem.fromJson(json);
      final next = change(current);
      if (identical(next, current)) return current;
      if (next == null) {
        await ref.delete(txn);
      } else {
        await ref.put(txn, next.toJson());
      }
      return next;
    });
  }

  /// Every item, oldest save first (optionally only [userId]'s).
  Future<List<OutboxItem>> all({String? userId}) async {
    final snaps = await _store.find(await _db, finder: _finder(userId));
    return [for (final s in snaps) OutboxItem.fromJson(s.value)];
  }

  /// [all], re-emitted on every change.
  Stream<List<OutboxItem>> watch({String? userId}) async* {
    final db = await _db;
    yield* _store
        .query(finder: _finder(userId))
        .onSnapshots(db)
        .map((snaps) => [for (final s in snaps) OutboxItem.fromJson(s.value)]);
  }

  Finder _finder(String? userId) => Finder(
        filter: userId == null ? null : Filter.equals('userId', userId),
        sortOrders: [SortOrder('updatedAt')],
      );
}
