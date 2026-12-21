import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/time/institution_today.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';

const schedulePath = '/api/v1/institutions/i1/classes/c1/schedule';

Map<String, Object?> prayer(String p) => {'prayer': p};
Map<String, Object?> clock(String t) => {'time': t};
Map<String, Object?> slot(int weekday, Map<String, Object?> start, [Map<String, Object?>? end]) => {
  'weekday': weekday,
  'start': start,
  'end': end,
};

/// Fourteen valid slots, two a day, with the longest texts.
final fourteenSlots = [
  for (var day = 1; day <= 7; day++) ...[
    slot(day, clock('10:00'), prayer('DHUHR')),
    slot(day, prayer('MAGHRIB'), prayer('ISHA')),
  ],
];

/// A backend whose class c1 has [slots]; the user holds [roles] in i1.
FakeBackend scheduleBackend(
  List<Map<String, Object?>> slots, {
  List<String> roles = const ['ADMIN'],
  String? wilaya = '16',
  String locale = 'ar',
}) {
  final b = FakeBackend()..me = {...FakeBackend.meJson, 'locale': locale};
  b.prayerSettings = {...b.prayerSettings, 'wilaya': wilaya};
  b.institutions[0] = {...b.institutions[0], 'roles': roles};
  b.classes[0] = {...b.classes[0], 'schedule': b.scheduled(slots)};
  return b;
}

/// The real UI font: the test font is far wider and would overflow anywhere.
Future<void> loadUiFont() async {
  final loader = FontLoader('IBMPlexSansArabic')
    ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-SemiBold.ttf'));
  await loader.load();
}

Future<Harness> openAt(
  WidgetTester tester,
  String path,
  FakeBackend backend, {
  Size size = const Size(400, 1000),
  double textScale = 1,
  String language = 'ar',
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final h = await startApp(
    tester,
    path,
    backend: backend,
    refreshToken: 'r1',
    prefs: {'app_language': language},
    overrides: [clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 21, 9))],
  );
  await waitForLoad(tester);
  return h;
}

/// The bodies sent by `PUT` to [path], as JSON.
List<Map<String, Object?>> putsTo(FakeBackend b, String path) => [
  for (final c in b.callsTo(path))
    if (c.method == 'PUT') jsonDecode(jsonEncode(c.body)) as Map<String, Object?>,
];

/// All the text inside [finder], without the invisible direction isolates.
String textIn(WidgetTester tester, Finder finder) => [
  for (final t in tester.widgetList<Text>(find.descendant(of: finder, matching: find.byType(Text))))
    (t.data ?? '').replaceAll(RegExp('[\u2066\u2069]'), ''),
].join(' | ');
