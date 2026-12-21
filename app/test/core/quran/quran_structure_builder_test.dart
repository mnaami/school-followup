import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/api.dart';
import 'package:school_followup/core/quran/quran_structure.dart';
import 'package:school_followup/core/quran/quran_structure_builder.dart';
import 'package:school_followup/core/storage/local_db.dart';
import 'package:school_followup/l10n/app_localizations.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/retry_policy.dart';

import 'structure_fixtures.dart';

class _Net implements HttpClientAdapter {
  _Net({required this.offline});
  bool offline;

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async {
    if (offline) throw DioException.connectionError(requestOptions: o, reason: 'offline');
    return ResponseBody.fromString(jsonEncode(structureJson(Riwaya.hafs)), 200,
        headers: {Headers.contentTypeHeader: ['application/json']});
  }

  @override
  void close({bool force = false}) {}
}

Widget _app(_Net net, Future<Database> db, SharedPreferences prefs) => ProviderScope(
  retry: appRetry,
  overrides: [
    httpClientAdapterProvider.overrideWithValue(net),
    sharedPreferencesProvider.overrideWithValue(prefs),
    localDbProvider.overrideWithValue(db),
  ],
  child: MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(
      body: QuranStructureBuilder(riwaya: Riwaya.hafs, builder: (_, q) => Text('ayahs ${q.ayahCount}')),
    ),
  ),
);

void main() {
  testWidgets('offline with an empty cache shows the localized error and retries', (tester) async {
    final net = _Net(offline: true);
    final db = databaseFactoryMemory.openDatabase('b-${DateTime.now().microsecondsSinceEpoch}');
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_app(net, db, await SharedPreferences.getInstance()));
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizations.of(tester.element(find.byType(Scaffold))).quranLoadFailed), findsOneWidget);

    net.offline = false;
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('ayahs 6236'), findsOneWidget);
  });
}
