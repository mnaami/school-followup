import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/quran/quran_repository.dart';
import 'package:school_followup/core/quran/quran_structure.dart';
import 'package:sembast/sembast_memory.dart';

import 'structure_fixtures.dart';

class _Adapter implements HttpClientAdapter {
  final calls = <RequestOptions>[];
  String? etag;
  Map<String, dynamic>? body;
  bool offline = false;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    calls.add(options);
    if (offline) throw DioException.connectionError(requestOptions: options, reason: 'offline');
    if (options.headers['If-None-Match'] == etag) {
      return ResponseBody.fromString('', 304, headers: {});
    }
    return ResponseBody.fromString(jsonEncode(body), 200,
        headers: {Headers.contentTypeHeader: ['application/json']});
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Adapter adapter;
  late Dio dio;
  late Database db;

  setUp(() async {
    adapter = _Adapter()
      ..body = structureJson(Riwaya.warsh)
      ..etag = '"${structureJson(Riwaya.warsh)['dataVersion']}"';
    dio = Dio(BaseOptions(baseUrl: 'http://x'))..httpClientAdapter = adapter;
    db = await databaseFactoryMemory.openDatabase('t-${DateTime.now().microsecondsSinceEpoch}');
  });

  test('first load fetches and caches; a new repository reads the cache offline', () async {
    final repo = QuranRepository(dio: dio, db: Future.value(db));
    final q = await repo.structure(Riwaya.warsh);
    expect(q.ayahCount, 6214);
    expect(adapter.calls, hasLength(1));
    expect(adapter.calls.single.headers.containsKey('If-None-Match'), isFalse);

    adapter.offline = true;
    final again = QuranRepository(dio: dio, db: Future.value(db));
    expect((await again.structure(Riwaya.warsh)).ayahCount, 6214);
  });

  test('offline with nothing cached throws', () async {
    adapter.offline = true;
    final repo = QuranRepository(dio: dio, db: Future.value(db));
    await expectLater(repo.structure(Riwaya.warsh), throwsA(isA<DioException>()));
  });

  test('revalidates once per run with If-None-Match; 304 keeps the cache', () async {
    await QuranRepository(dio: dio, db: Future.value(db)).structure(Riwaya.warsh);
    adapter.calls.clear();
    final repo = QuranRepository(dio: dio, db: Future.value(db));
    await repo.structure(Riwaya.warsh);
    expect(await repo.revalidateOnce(Riwaya.warsh), isFalse);
    expect(adapter.calls.single.headers['If-None-Match'], adapter.etag);
    await repo.structure(Riwaya.warsh);
    expect(await repo.revalidateOnce(Riwaya.warsh), isFalse);
    expect(adapter.calls, hasLength(1));
  });

  test('a 200 on revalidation replaces the cache', () async {
    await QuranRepository(dio: dio, db: Future.value(db)).structure(Riwaya.warsh);
    adapter.etag = '"new"';
    adapter.body = {...structureJson(Riwaya.warsh), 'dataVersion': 'new'};
    final repo = QuranRepository(dio: dio, db: Future.value(db));
    await repo.structure(Riwaya.warsh);
    expect(await repo.revalidateOnce(Riwaya.warsh), isTrue);
    final fresh = QuranRepository(dio: dio, db: Future.value(db));
    adapter.offline = true;
    expect((await fresh.structure(Riwaya.warsh)).dataVersion, 'new');
  });

  test('a network error while revalidating keeps the cache', () async {
    await QuranRepository(dio: dio, db: Future.value(db)).structure(Riwaya.warsh);
    final repo = QuranRepository(dio: dio, db: Future.value(db));
    await repo.structure(Riwaya.warsh);
    adapter.offline = true;
    expect(await repo.revalidateOnce(Riwaya.warsh), isFalse);
    expect((await repo.structure(Riwaya.warsh)).ayahCount, 6214);
  });

  test('concurrent first calls share one network request', () async {
    final repo = QuranRepository(dio: dio, db: Future.value(db));
    final results = await Future.wait([repo.structure(Riwaya.warsh), repo.structure(Riwaya.warsh)]);
    expect(results[0], same(results[1]));
    expect(adapter.calls, hasLength(1));
  });

  test('a corrupt cache is refetched and overwritten', () async {
    await stringMapStoreFactory.store('quran').record('WARSH').put(db, {'garbage': true});
    final repo = QuranRepository(dio: dio, db: Future.value(db));
    expect((await repo.structure(Riwaya.warsh)).ayahCount, 6214);
    expect(adapter.calls, hasLength(1));
    adapter.offline = true;
    final again = QuranRepository(dio: dio, db: Future.value(db));
    expect((await again.structure(Riwaya.warsh)).ayahCount, 6214);
  });
}
