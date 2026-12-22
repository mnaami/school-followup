import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast.dart' show Database;
import 'package:school_followup/core/time/institution_today.dart';

import '../core/fake_backend.dart';
import '../features/auth/auth_harness.dart';
import '../features/children/children_fixtures.dart';
import '../features/home/home_fixtures.dart' hide settleHome;
import '../features/notifications/notifications_fixtures.dart' show notificationJson;

/// The fakes hold Arabic names: with those replaced, any Arabic left on a
/// screen is the interface's own.
class LatinData implements HttpClientAdapter {
  LatinData(this.inner);
  final HttpClientAdapter inner;

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async {
    final res = await inner.fetch(o, s, c);
    final bytes = <int>[await for (final chunk in res.stream) ...chunk];
    final text = utf8.decode(bytes).replaceAll(RegExp('[\u0600-\u06FF]+'), 'Name');
    return ResponseBody.fromString(text, res.statusCode, headers: res.headers);
  }

  @override
  void close({bool force = false}) => inner.close(force: force);
}

FakeBackend _staff(List<String> roles) {
  final b = staffBackend(
    roles: roles,
    home: homeJson(
      teacher: roles.contains('TEACHER') ? teacherSectionJson() : null,
      admin: roles.contains('ADMIN') ? adminSectionJson() : null,
    ),
  );
  b
    ..progress = childProgressJson()
    ..linkedParents.add({
      'userId': 'u7',
      'displayName': 'Name',
      'email': 'p@example.com',
      'relation': 'FATHER',
      'createdAt': '2026-01-01T00:00:00.000Z',
    });
  b.invitations.add({
    'id': 'inv1',
    'email': 'new@example.com',
    'role': 'TEACHER',
    'expiresAt': '2027-01-01T00:00:00.000Z',
  });
  b.prayerSettings = {...b.prayerSettings, 'wilaya': '16'};
  b.classes[0] = {
    ...b.classes[0],
    'schedule': b.scheduled([
      {'weekday': 7, 'start': {'prayer': 'MAGHRIB'}, 'end': {'prayer': 'ISHA'}},
      {'weekday': 2, 'start': {'time': '18:00'}, 'end': {'time': '19:00'}},
    ]),
  };
  b.templateStudents.add({
    'studentId': 's1',
    'firstName': 'Name',
    'lastName': 'Name',
    'riwaya': 'WARSH',
    'suggestedNew': {'fromIdx': 5729, 'toIdx': 5923, 'label': 'x'},
    'suggestedRevision': null,
  });
  return b;
}

/// A teacher's class of four, each a template student, so that the recording
/// page can show every state of a row.
FakeBackend recordingBackend() {
  final b = _staff(['TEACHER']);
  b.templateStudents.addAll([
    for (final id in ['s2', 's3', 's4'])
      {
        'studentId': id,
        'firstName': 'Name',
        'lastName': id,
        'riwaya': 'WARSH',
        'suggestedNew': null,
        'suggestedRevision': null,
      },
  ]);
  return b;
}

/// A teacher or admin (by [roles]) of the main screens' institution.
FakeBackend staffScreensBackend(List<String> roles) => _staff(roles);

FakeBackend _parent() => parentBackend([childJson('s1', 'Name', 'Name')])
  ..notifications = [notificationJson('n1', createdAt: DateTime.utc(2026, 12, 21))];

/// The real UI font: the test font is far wider and would overflow anywhere.
Future<void> loadUiFont() async {
  final loader = FontLoader('IBMPlexSansArabic')
    ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-SemiBold.ttf'));
  await loader.load();
}

/// Keys to tap once the screen is open, to reach a sheet over it.
const _taps = {
  'schedule sheet': ['scheduleEdit'],
  'slot choices': ['scheduleEdit', 'slotEnd-0'],
  'wilaya picker': ['wilaya'],
  'theme sheet': ['moreTheme'],
  'language sheet': ['moreLanguage'],
  'member sheet': ['member-m1'],
  'new class dialog': ['newClass'],
};


/// The main screens: path (`> name` opens a sheet of [_taps]), its backend
/// (null when signed out) and a text it shows in English.
final mainScreens = <(String, FakeBackend? Function(), String)>[
  ('/login', () => null, 'Sign in'),
  ('/register', () => null, 'Create account'),
  ('/forgot', () => null, 'Send link'),
  ('/', () => _staff(['TEACHER']), 'Recorded today'),
  ('/', () => _staff(['ADMIN']), 'Sessions this week'),
  ('/', _parent, 'Your children'),
  ('/children/s1', _parent, 'Hizb map'),
  ('/notifications', _parent, 'Notifications'),
  ('/more', () => _staff(['ADMIN']), 'Sign out'),
  ('/institutions', () => _staff(['ADMIN']), 'Create institution'),
  ('/institutions/new', () => _staff(['ADMIN']), 'New institution'),
  ('/i/i1/classes', () => _staff(['ADMIN']), 'Classes'),
  ('/i/i1/members', () => _staff(['ADMIN']), 'Members'),
  ('/i/i1/settings', () => _staff(['ADMIN']), 'Default riwaya'),
  ('/i/i1/follow-up', () => _staff(['TEACHER']), 'Need follow-up'),
  ('/i/i1/classes/c1', () => _staff(['ADMIN']), 'Students'),
  ('/i/i1/classes/c1/overview', () => _staff(['ADMIN']), 'Overview'),
  ('/i/i1/classes/c1/record', () => _staff(['TEACHER']), 'Subject'),
  ('/i/i1/classes/c1/students/new', () => _staff(['ADMIN']), 'New student'),
  ('/i/i1/students/s1', () => _staff(['ADMIN']), 'Hizb map'),
  ('/i/i1/students/s1/parents', () => _staff(['ADMIN']), 'Parents'),
  ('/i/i1/classes/c1', () => _staff(['TEACHER']), 'After Maghrib to Isha'),
  ('/i/i1/classes/c1 > schedule sheet', () => _staff(['ADMIN']), 'Add a time'),
  ('/i/i1/settings', () => _staff(['ADMIN']), 'Save prayer times'),
  ('/i/i1/settings > wilaya picker', () => _staff(['ADMIN']), 'Search by name or number'),
  ('/i/i1/classes/c1 > slot choices', () => _staff(['ADMIN']), 'Clock time'),
  ('/reset-password?token=t1', () => null, 'Set password'),
  ('/verify-email?token=t1', FakeBackend.new, 'Your email is confirmed'),
  ('/invitations/tok1', () => null, 'Invitation to join'),
  ('/offline', () => FakeBackend()..refreshNetworkError = true, 'Try again now'),
  ('/children', _parent, 'My children'),
  ('/i/i1/members', () => _staff(['ADMIN']), 'Pending invitations'),
  ('/more > theme sheet', () => _staff(['ADMIN']), 'Appearance'),
  ('/more > language sheet', () => _staff(['ADMIN']), 'Language'),
  ('/i/i1/members > member sheet', () => _staff(['ADMIN']), 'Member is active'),
  ('/i/i1/classes > new class dialog', () => _staff(['ADMIN']), 'New class'),
];

/// Opens a [mainScreens] entry in English on a 360 dp phone.
Future<Harness> openScreen(
  WidgetTester tester,
  String path,
  FakeBackend? Function() backend, {
  List<Override> overrides = const [],
  List<String>? taps,
  Future<Database>? db,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 780);
  addTearDown(tester.view.reset);
  final b = backend();
  final fake = b ?? FakeBackend();
  if (b != null) b.me = {...b.me, 'locale': 'en'};
  final harness = await startApp(
    tester,
    path.split(' > ').first,
    backend: fake,
    adapter: LatinData(fake),
    refreshToken: b == null ? null : 'r1',
    db: db,
    prefs: {
      'app_language': 'en',
      if (b != null && b.institutions.isNotEmpty) ...{
        'current_institution_id': 'i1',
        'current_institution_user': 'u1',
      },
    },
    overrides: [
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 22, 10)),
      ...overrides,
    ],
  );
  await waitForLoad(tester);
  for (final key in taps ?? _taps[path.split(' > ').last] ?? const <String>[]) {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }
  return harness;
}
