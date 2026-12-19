import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sembast/sembast.dart';

import '../api.dart';
import '../storage/local_db.dart';
import 'quran_structure.dart';

part 'quran_repository.g.dart';

/// Serves [QuranStructure] from memory, then the sembast `quran` store, then
/// the network. Once per app run each riwaya is revalidated with
/// `If-None-Match` (the ETag is the quoted `dataVersion`): 200 replaces the
/// cache, 304 and network errors keep it.
class QuranRepository {
  QuranRepository({required Dio dio, required Future<Database> db}) : _dio = dio, _db = db;

  final Dio _dio;
  final Future<Database> _db;
  final _store = stringMapStoreFactory.store('quran');
  final _memory = <Riwaya, QuranStructure>{};
  final _revalidated = <Riwaya>{};

  String _path(Riwaya r) => '/api/v1/quran/${r.apiName}/structure';

  Future<QuranStructure> structure(Riwaya riwaya) async {
    final inMemory = _memory[riwaya];
    if (inMemory != null) return inMemory;
    final cached = await _readCache(riwaya);
    if (cached != null) return _memory[riwaya] = cached;
    // Nothing cached: this must succeed (and a network error propagates).
    final res = await _dio.get<Map<String, dynamic>>(_path(riwaya));
    final json = res.data!;
    final parsed = QuranStructure.fromJson(json);
    await _writeCache(riwaya, json);
    _revalidated.add(riwaya); // just fetched: fresh for this run
    return _memory[riwaya] = parsed;
  }

  /// Revalidates against the server at most once per run. Returns true when a
  /// newer structure replaced the cache. Never throws.
  Future<bool> revalidateOnce(Riwaya riwaya) async {
    if (!_revalidated.add(riwaya)) return false;
    final current = _memory[riwaya] ?? await _readCache(riwaya);
    if (current == null) return false;
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        _path(riwaya),
        options: Options(
          headers: {'If-None-Match': '"${current.dataVersion}"'},
          validateStatus: (s) => s == 200 || s == 304,
        ),
      );
      if (res.statusCode != 200 || res.data == null) return false;
      final fresh = QuranStructure.fromJson(res.data!);
      await _writeCache(riwaya, res.data!);
      _memory[riwaya] = fresh;
      return true;
    } catch (_) {
      return false; // offline or bad payload: keep what we have
    }
  }

  Future<QuranStructure?> _readCache(Riwaya riwaya) async {
    final db = await _db;
    final record = await _store.record(riwaya.apiName).get(db);
    if (record == null) return null;
    try {
      return QuranStructure.fromJson(Map<String, dynamic>.from(record));
    } catch (_) {
      return null; // corrupt cache: treat as missing
    }
  }

  Future<void> _writeCache(Riwaya riwaya, Map<String, dynamic> json) async {
    final db = await _db;
    await _store.record(riwaya.apiName).put(db, json);
  }
}

final quranRepositoryProvider = Provider<QuranRepository>(
  (ref) => QuranRepository(dio: ref.watch(dioProvider), db: ref.watch(localDbProvider)),
);

/// The structure for a riwaya: cache first, refreshed in the background once
/// per run. Errors only when nothing is cached and the network is unreachable.
@riverpod
Future<QuranStructure> quranStructure(Ref ref, Riwaya riwaya) async {
  final repo = ref.watch(quranRepositoryProvider);
  final structure = await repo.structure(riwaya);
  unawaited(repo.revalidateOnce(riwaya).then((changed) {
    if (changed && ref.mounted) ref.invalidateSelf();
  }));
  return structure;
}
