import 'package:flutter/foundation.dart';
import 'package:sembast/sembast.dart';

import 'outbox_item.dart';

/// What the outbox holds for one user: the readable items, plus how many
/// records could not be decoded (corrupt, or written by a newer app version).
/// Unreadable records are kept in the store (never deleted: they are the
/// teacher's work) but are not sent.
class OutboxSnapshot {
  const OutboxSnapshot({this.items = const [], this.unreadable = 0, this.readFailed = false});

  final List<OutboxItem> items;
  final int unreadable;

  /// The outbox itself could not be read (e.g. the local database did not open).
  final bool readFailed;
}

/// The outbox, persisted in the `outbox` store of the app's one sembast
/// database (file on Android/macOS, IndexedDB on Web), keyed by session id.
class OutboxStore {
  OutboxStore(this._db);

  final Future<Database> _db;
  final _store = stringMapStoreFactory.store('outbox');

  Future<OutboxItem?> get(String sessionId) async {
    final json = await _store.record(sessionId).get(await _db);
    return json == null ? null : _decode(sessionId, json);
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
  /// [change] returns (null deletes it; returning the same instance is a
  /// no-op). An unreadable record is passed as null, so only a write (a new
  /// edit of that session) can replace it; it is never deleted from here.
  Future<OutboxItem?> update(String sessionId, OutboxItem? Function(OutboxItem? current) change) async {
    final db = await _db;
    return db.transaction((txn) async {
      final ref = _store.record(sessionId);
      final json = await ref.get(txn);
      final current = json == null ? null : _decode(sessionId, json);
      final next = change(current);
      if (identical(next, current)) return current;
      if (next == null) {
        if (current != null) await ref.delete(txn);
      } else {
        await ref.put(txn, next.toJson());
      }
      return next;
    });
  }

  /// Every readable item, oldest save first (optionally only [userId]'s).
  /// Unreadable records are skipped (and logged) so the rest still send.
  Future<List<OutboxItem>> all({String? userId}) async => (await read(userId: userId)).items;

  /// Like [all], also counting the unreadable records.
  Future<OutboxSnapshot> read({String? userId}) async =>
      _snapshot(await _store.find(await _db, finder: _finder(userId)));

  /// [read], re-emitted on every change.
  Stream<OutboxSnapshot> watch({String? userId}) async* {
    final db = await _db;
    yield* _store.query(finder: _finder(userId)).onSnapshots(db).map(_snapshot);
  }

  OutboxSnapshot _snapshot(List<RecordSnapshot<String, Map<String, Object?>>> snaps) {
    final items = <OutboxItem>[];
    var unreadable = 0;
    for (final s in snaps) {
      final item = _decode(s.key, s.value);
      if (item == null) {
        unreadable++;
      } else {
        items.add(item);
      }
    }
    return OutboxSnapshot(items: items, unreadable: unreadable);
  }

  static OutboxItem? _decode(String key, Map<String, Object?> json) {
    try {
      return OutboxItem.fromJson(json);
    } catch (e) {
      debugPrint('Outbox: unreadable record $key kept but skipped: $e');
      return null;
    }
  }

  Finder _finder(String? userId) => Finder(
        filter: userId == null ? null : Filter.equals('userId', userId),
        sortOrders: [SortOrder('updatedAt')],
      );
}
