import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/outbox/outbox_providers.dart';
import 'package:school_followup/core/outbox/outbox_store.dart';
import 'package:school_followup/core/outbox/sync_engine.dart';
import 'package:school_followup/core/time/institution_today.dart';
import 'package:school_followup/core/ui/app_theme_mode.dart';
import 'package:school_followup/core/ui/palette.dart';
import 'package:school_followup/features/recording/presentation/rating_chips.dart';
import 'package:sembast/sembast_memory.dart' show Database, databaseFactoryMemory;

import '../../core/fake_backend.dart';
import '../../core/outbox/outbox_fakes.dart';
import '../../l10n/main_screens.dart' show loadUiFont;
import '../auth/auth_harness.dart';

// Warsh hizb 59 thumn 4, Warsh hizb 60, Hafs hizb 59 rub 2 (see the structure fixtures).
const _warshNew = (5776, 5804);
const _warshRevision = (5924, 6214);
const _hafsNew = (5759, 5829);
const _hafsRub3End = 5884;

final _uuidV7 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

Map<String, Object?> _range((int, int) r, String label) => {'fromIdx': r.$1, 'toIdx': r.$2, 'label': label};

Map<String, Object?> _rosterStudent(String id, String first, String last, String riwaya) => {
  'id': id,
  'firstName': first,
  'lastName': last,
  'gender': 'MALE',
  'classId': 'c1',
  'active': true,
  'direction': 'BACKWARD',
  'effectiveRiwaya': riwaya,
  'trackingUnit': 'SMALL',
  'createdAt': '2026-01-01T00:00:00.000Z',
};

FakeBackend _backend() {
  final b = FakeBackend();
  b.students
    ..clear()
    ..addAll([
      _rosterStudent('t1', 'أحمد', 'بن علي', 'WARSH'),
      _rosterStudent('t2', 'ياسين', 'قاسم', 'WARSH'),
      _rosterStudent('t3', 'عمر', 'حداد', 'HAFS'),
    ]);
  b.templateStudents.addAll([
    {
      'studentId': 't1',
      'firstName': 'أحمد',
      'lastName': 'بن علي',
      'riwaya': 'WARSH',
      'suggestedNew': _range(_warshNew, 'الحزب 59، الثمن 4'),
      'suggestedRevision': _range(_warshRevision, 'الحزب 60'),
    },
    {
      'studentId': 't2',
      'firstName': 'ياسين',
      'lastName': 'قاسم',
      'riwaya': 'WARSH',
      'suggestedNew': null,
      'suggestedRevision': null,
    },
    {
      'studentId': 't3',
      'firstName': 'عمر',
      'lastName': 'حداد',
      'riwaya': 'HAFS',
      'suggestedNew': _range(_hafsNew, 'الحزب 59، الربع 2'),
      'suggestedRevision': null,
    },
  ]);
  return b;
}

class _Rec {
  _Rec(this.h, this.api, this.user);

  final Harness h;
  final FakeSessionsApi api;
  final _UserHolder user;

  Future<List<OutboxItem>> items(WidgetTester tester) async =>
      (await tester.runAsync(() => h.container.read(outboxStoreProvider).all()))!;

  Future<Map<String, Object?>> body(WidgetTester tester) async => (await items(tester)).single.body;
}

class _UserHolder {
  String? id = 'u1';
}

/// Settles the real-async work (Dio fake, sembast) a few rounds.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pumpAndSettle();
  }
}

/// Opens the classes page, then the recording page of class c1 (pushed, so
/// back returns to the classes page). The outbox never reaches the server:
/// every PUT fails like a dropped connection and the retry timer is fake.
Future<_Rec> _open(
  WidgetTester tester, {
  FakeBackend? backend,
  Future<Database>? db,
  Map<String, Object> prefs = const {},
}) async {
  final api = FakeSessionsApi()..script.addAll(List.filled(50, const Answer.network()));
  final time = FakeTime(DateTime.utc(2026, 12, 18, 9));
  final user = _UserHolder();
  final h = await startApp(
    tester,
    '/i/i1/classes',
    backend: backend ?? _backend(),
    refreshToken: 'r1',
    db: db,
    prefs: prefs,
    overrides: [
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 18, 9)),
      syncEngineProvider.overrideWith((ref) {
        final engine = SyncEngine(
          store: ref.watch(outboxStoreProvider),
          dio: fakeDio(api),
          currentUserId: () => user.id,
          now: time.call,
          createTimer: time.create,
        );
        ref.onDispose(engine.dispose);
        return engine;
      }),
    ],
  );
  await tester.tap(find.byKey(const Key('record-c1')));
  await _settle(tester);
  return _Rec(h, api, user);
}

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('recordSave')));
  await _settle(tester);
}

Map<String, Object?> _line(Map<String, Object?> body, String sid) =>
    ((body['students'] as List).cast<Map<String, Object?>>()).singleWhere((s) => s['studentId'] == sid);

List<Map<String, Object?>> _entries(Map<String, Object?> body, String sid) =>
    ((_line(body, sid)['entries'] as List?) ?? const []).cast<Map<String, Object?>>();

Finder _inRow(String sid, Finder f) => find.descendant(of: find.byKey(Key('student-$sid')), matching: f);

Future<Database> _queuedDb(WidgetTester tester, {OutboxStatus status = OutboxStatus.pending, int? lastStatus}) async {
  final db = await tester.runAsync(() async {
    final db = await databaseFactoryMemory.openDatabase('rec-outbox-${DateTime.now().microsecondsSinceEpoch}');
    final now = DateTime.utc(2026, 12, 18, 8);
    await OutboxStore(Future.value(db)).put(
      OutboxItem(
        sessionId: 'sess-queued',
        institutionId: 'i1',
        userId: 'u1',
        status: status,
        lastStatus: lastStatus,
        attempts: 1,
        nextAttemptAt: now.add(const Duration(hours: 1)),
        updatedAt: now,
        revision: 1,
        body: {
          'classId': 'c1',
          'subjectId': FakeBackend.quranSubjectId,
          'date': '2026-12-18',
          'note': null,
          'students': [
            {
              'studentId': 't1',
              'attendance': 'PRESENT',
              'teacherNote': null,
              'privateNote': null,
              'entries': [
                {
                  'id': 'e-queued',
                  'kind': 'NEW',
                  'fromIdx': _warshNew.$1,
                  'toIdx': _warshNew.$2,
                  'ratingLevelId': 'L2',
                  'mistakesNote': null,
                  'privateNote': null,
                },
              ],
            },
          ],
        },
      ),
    );
    return db;
  });
  return db!;
}

/// [n] Warsh students `s0`…, each with a suggested NEW range.
FakeBackend _manyBackend(int n) {
  final b = FakeBackend();
  b.students
    ..clear()
    ..addAll([for (var i = 0; i < n; i++) _rosterStudent('s$i', 'طالب', 'رقم $i', 'WARSH')]);
  b.templateStudents.addAll([
    for (var i = 0; i < n; i++)
      {
        'studentId': 's$i',
        'firstName': 'طالب',
        'lastName': 'رقم $i',
        'riwaya': 'WARSH',
        'suggestedNew': _range(_warshNew, 'الحزب 59، الثمن 4'),
        'suggestedRevision': null,
      },
  ]);
  return b;
}

void main() {
  testWidgets('prefillsSuggestedNewPerStudent', (tester) async {
    await _open(tester);

    expect(_inRow('t1', find.text('أحمد بن علي')), findsOneWidget);
    expect(_inRow('t1', find.text('الحزب 59، الثمن 4')), findsOneWidget);
    expect(_inRow('t1', find.text('حاضر')), findsOneWidget, reason: 'everyone starts present');
    expect(
      find.descendant(of: find.byKey(const Key('newRange-t2')), matching: find.text('—')),
      findsOneWidget,
      reason: 'nothing left to memorize: no suggestion',
    );
    expect(find.byKey(const Key('revRange-t1-0')), findsNothing, reason: 'revision collapsed until + مراجعة');
    for (final level in ['ممتاز', 'جيد', 'متوسط', 'ضعيف', 'لم يحفظ']) {
      expect(_inRow('t1', find.text(level)), findsOneWidget);
    }
    expect(
      tester.widget<RatingChip>(find.byKey(const Key('rate-new-t1-L1'))).selected,
      isFalse,
      reason: 'no rating until the teacher taps one',
    );
  });

  testWidgets('oneTapRatingRecordsEntry', (tester) async {
    final r = await _open(tester);

    await _tap(tester, 'rate-new-t1-L1');
    expect(tester.widget<RatingChip>(find.byKey(const Key('rate-new-t1-L1'))).selected, isTrue);
    await _save(tester);

    expect(find.text('تم الحفظ — سيُرسل تلقائيًا'), findsOneWidget);
    final item = (await r.items(tester)).single;
    expect(item.sessionId, matches(_uuidV7));
    final body = item.body;
    expect(body['classId'], 'c1');
    expect(body['subjectId'], FakeBackend.quranSubjectId);
    expect(body['date'], '2026-12-18');
    final entry = _entries(body, 't1').single;
    expect(entry['kind'], 'NEW');
    expect(entry['ratingLevelId'], 'L1');
    expect(entry['fromIdx'], _warshNew.$1);
    expect(entry['toIdx'], _warshNew.$2);
    expect(entry['id'], matches(_uuidV7));
    expect(_line(body, 't1')['attendance'], 'PRESENT');
    expect(find.byKey(const Key('recordSave')), findsOneWidget, reason: 'stays on the page');
  });

  testWidgets('switching the theme with a half-filled page keeps the input and changes the colors', (tester) async {
    final r = await _open(tester);
    await _tap(tester, 'rate-new-t1-L1');
    Color page() => tester.element(find.byKey(const Key('recordPage'))).colors.page;
    bool chosen() => tester.widget<RatingChip>(find.byKey(const Key('rate-new-t1-L1'))).selected;
    expect(chosen(), isTrue);
    expect(page(), AppPalette.day.page);

    await r.h.container.read(appThemeModeProvider.notifier).choose(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(page(), AppPalette.night.page);
    expect(chosen(), isTrue, reason: 'the rating stays');
    expect(find.byKey(const Key('recordPage')), findsOneWidget, reason: 'the same page, not a new one');

    await _save(tester);
    final entry = _entries(await r.body(tester), 't1').single;
    expect(entry['ratingLevelId'], 'L1');
    expect(entry['kind'], 'NEW');
  });

  testWidgets('the bar sits on the page ground with an accent back, as on every other page', (tester) async {
    final r = await _open(tester);
    for (final night in [false, true]) {
      if (night) {
        await r.h.container.read(appThemeModeProvider.notifier).choose(ThemeMode.dark);
        await tester.pumpAndSettle();
      }
      final p = tester.element(find.byKey(const Key('recordPage'))).colors;
      final bar = find.byType(AppBar);
      final ground = tester.widget<Material>(find.descendant(of: bar, matching: find.byType(Material)).first);
      expect(ground.color, p.page, reason: night ? 'night' : 'day');
      Color iconColor(Finder button) => tester
          .widget<RichText>(find.descendant(of: button, matching: find.byType(RichText)).first)
          .text
          .style!
          .color!;
      expect(iconColor(find.byType(BackButton)), p.accent, reason: 'back, ${night ? 'night' : 'day'}');
      expect(iconColor(find.byKey(const Key('recordMenu'))), p.accent, reason: 'menu, ${night ? 'night' : 'day'}');
    }
  });

  testWidgets('attendanceCyclesAndAbsentCollapses', (tester) async {
    final r = await _open(tester);
    await _tap(tester, 'rate-new-t1-L2');

    await _tap(tester, 'attendance-t1');
    expect(_inRow('t1', find.text('غائب')), findsOneWidget);
    expect(find.byKey(const Key('newRange-t1')), findsNothing, reason: 'absent collapses the row');
    await _save(tester);
    var body = await r.body(tester);
    expect(_line(body, 't1')['attendance'], 'ABSENT');
    expect(_entries(body, 't1'), isEmpty, reason: 'an absent student has no entries');

    await _tap(tester, 'attendance-t1');
    expect(_inRow('t1', find.text('متأخر')), findsOneWidget);
    expect(find.byKey(const Key('newRange-t1')), findsOneWidget, reason: 'late students recite');

    await _tap(tester, 'attendance-t1');
    expect(_inRow('t1', find.text('معذور')), findsOneWidget);
    expect(find.byKey(const Key('newRange-t1')), findsNothing, reason: 'excused collapses the row');

    await _tap(tester, 'attendance-t1');
    expect(_inRow('t1', find.text('حاضر')), findsOneWidget);
    expect(find.byKey(const Key('newRange-t1')), findsOneWidget);
  });

  testWidgets('unratedEntriesNotSent', (tester) async {
    final r = await _open(tester);
    await _tap(tester, 'attendance-t2'); // a change, so there is something to save
    await _save(tester);

    final body = await r.body(tester);
    expect(body['students'], hasLength(3), reason: 'every student is sent, for attendance');
    expect(_entries(body, 't1'), isEmpty, reason: 'the suggested NEW was never rated');
    expect(_entries(body, 't3'), isEmpty);
    expect(_line(body, 't2')['attendance'], 'ABSENT');
  });

  testWidgets('addRevisionUsesSuggestion', (tester) async {
    final r = await _open(tester);

    await _tap(tester, 'addRevision-t1');
    expect(
      find.descendant(of: find.byKey(const Key('revRange-t1-0')), matching: find.text('الحزب 60')),
      findsOneWidget,
    );
    await _tap(tester, 'rate-rev-t1-0-L2');
    await _save(tester);

    final entry = _entries(await r.body(tester), 't1').single;
    expect(entry['kind'], 'REVISION');
    expect(entry['fromIdx'], _warshRevision.$1);
    expect(entry['toIdx'], _warshRevision.$2);
    expect(entry['ratingLevelId'], 'L2');
  });

  testWidgets('a mistakes note is saved on its own entry only', (tester) async {
    final r = await _open(tester);

    await _tap(tester, 'rate-new-t1-L2');
    await _tap(tester, 'addRevision-t1');
    await _tap(tester, 'rate-rev-t1-0-L2');
    expect(tester.getSize(find.byKey(const Key('mistakes-new-t1'))).shortestSide, greaterThanOrEqualTo(48));

    await _tap(tester, 'mistakes-new-t1');
    expect(find.text('الأخطاء (سيراها الولي لاحقًا)'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('mistakesNote'))).maxLength, 2000);
    await tester.enterText(find.byKey(const Key('mistakesNote')), 'أخطأ في المدّ');
    await tester.tap(find.byKey(const Key('mistakesSave')));
    await tester.pumpAndSettle();
    await _save(tester);

    final entries = _entries(await r.body(tester), 't1');
    expect(entries.firstWhere((e) => e['kind'] == 'NEW')['mistakesNote'], 'أخطأ في المدّ');
    expect(entries.firstWhere((e) => e['kind'] == 'REVISION')['mistakesNote'], isNull);
  });

  testWidgets('hafsStudentLabelledInRub', (tester) async {
    final r = await _open(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('newRange-t3')), 200);
    await _settle(tester);
    expect(
      find.descendant(of: find.byKey(const Key('newRange-t3')), matching: find.text('الحزب 59، الربع 2')),
      findsOneWidget,
    );

    // The picker steps a Hafs student by rub', not thumn.
    await _tap(tester, 'newRange-t3');
    await _settle(tester);
    await tester.tap(find.byKey(const Key('end-plus')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('range-label')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('range-label'))).data, 'الحزب 59، الربع 2–3');
    await tester.tap(find.byKey(const Key('range-confirm')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byKey(const Key('newRange-t3')), matching: find.text('الحزب 59، الربع 2–3')),
      findsOneWidget,
    );

    await _tap(tester, 'rate-new-t3-L1');
    await _save(tester);
    final entry = _entries(await r.body(tester), 't3').single;
    expect(entry['fromIdx'], _hafsNew.$1);
    expect(entry['toIdx'], _hafsRub3End);
  });

  testWidgets('reopenExistingSessionLoadsIt', (tester) async {
    final b = _backend();
    b.existingSessionIds.add('sess-old');
    b.savedSessions['sess-old'] = {
      'id': 'sess-old',
      'classId': 'c1',
      'subjectId': FakeBackend.quranSubjectId,
      'date': '2026-12-18',
      'teacherId': 'u1',
      'note': 'حصة الصباح',
      'createdAt': '2026-12-18T08:00:00.000Z',
      'updatedAt': '2026-12-18T08:00:00.000Z',
      'students': [
        {
          'studentId': 't1',
          'attendance': 'LATE',
          'teacherNote': 'أحسن',
          'privateNote': null,
          'entries': [
            {
              'id': 'e-old',
              'kind': 'NEW',
              'fromIdx': _warshNew.$1,
              'toIdx': _warshNew.$2,
              'ratingLevelId': 'L3',
              'mistakesNote': null,
              'privateNote': null,
              'recordedAt': '2026-12-18T08:00:00.000Z',
              'recordedBy': 'u1',
            },
          ],
        },
        {'studentId': 't2', 'attendance': 'ABSENT', 'entries': <Object?>[]},
      ],
    };
    final r = await _open(tester, backend: b);

    expect(find.byKey(const Key('existingBanner')), findsOneWidget);
    expect(find.text('يوجد تسجيل سابق لهذا اليوم'), findsOneWidget);
    expect(
      tester.widget<RatingChip>(find.byKey(const Key('rate-new-t1-L3'))).selected,
      isFalse,
      reason: 'not auto-opened',
    );

    await tester.tap(find.byKey(const Key('openExisting')));
    await _settle(tester);

    expect(find.byKey(const Key('existingBanner')), findsNothing);
    expect(tester.widget<RatingChip>(find.byKey(const Key('rate-new-t1-L3'))).selected, isTrue);
    expect(_inRow('t1', find.text('متأخر')), findsOneWidget);
    expect(_inRow('t2', find.text('غائب')), findsOneWidget);

    await _tap(tester, 'rate-new-t1-L1');
    await _save(tester);
    final item = (await r.items(tester)).single;
    expect(item.sessionId, 'sess-old', reason: 'saving updates the existing session');
    expect(item.body['note'], 'حصة الصباح');
    final entry = _entries(item.body, 't1').single;
    expect(entry['id'], 'e-old', reason: 'the entry keeps its id');
    expect(entry['ratingLevelId'], 'L1');
    expect(_line(item.body, 't1')['teacherNote'], 'أحسن');
  });

  testWidgets('badgeShowsPendingAfterSave', (tester) async {
    await _open(tester);
    expect(find.byKey(const Key('outboxBadge')), findsNothing);

    await _tap(tester, 'rate-new-t1-L1');
    await _save(tester);

    expect(find.byKey(const Key('outboxBadge')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('outboxBadge')), matching: find.text('1')), findsOneWidget);
  });

  testWidgets('rtlRowOrder', (tester) async {
    await _open(tester);

    final row = tester.getRect(find.byKey(const Key('student-t1')));
    final name = tester.getRect(_inRow('t1', find.text('أحمد بن علي')));
    final attendance = tester.getRect(find.byKey(const Key('attendance-t1')));
    expect(name.right, greaterThan(attendance.right), reason: 'the name comes first, on the right');
    expect(row.right - name.right, lessThan(40), reason: 'the name sits at the start (right edge) of the row');
    expect(Directionality.of(tester.element(find.byKey(const Key('student-t1')))), TextDirection.rtl);
  });

  testWidgets('chips are at least 48dp tall and labelled with the student', (tester) async {
    await _open(tester);
    expect(tester.getSize(find.byKey(const Key('rate-new-t1-L1'))).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(find.byKey(const Key('attendance-t1'))).height, greaterThanOrEqualTo(48));
    expect(find.bySemanticsLabel('ممتاز لـ أحمد بن علي'), findsOneWidget);
  });

  testWidgets('screen readers can activate the rating, attendance and revision controls', (tester) async {
    await _open(tester);
    expect(
      tester.getSemantics(find.byKey(const Key('rate-new-t1-L1'))),
      containsSemantics(label: 'ممتاز لـ أحمد بن علي', isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('attendance-t1'))),
      containsSemantics(isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('addRevision-t1'))),
      containsSemantics(label: 'إضافة مراجعة لـ أحمد بن علي', hasTapAction: true),
    );

    // Through the semantics action, as TalkBack/VoiceOver would.
    tester.semantics.tap(find.semantics.byLabel('ممتاز لـ أحمد بن علي'));
    await tester.pumpAndSettle();
    expect(tester.widget<RatingChip>(find.byKey(const Key('rate-new-t1-L1'))).selected, isTrue);
    tester.semantics.tap(find.semantics.byLabel(RegExp('^حضور أحمد بن علي')));
    await tester.pumpAndSettle();
    expect(_inRow('t1', find.text('غائب')), findsOneWidget);
  });

  testWidgets('tapping the same rating twice clears it', (tester) async {
    final r = await _open(tester);
    await _tap(tester, 'rate-new-t1-L1');
    await _tap(tester, 'rate-new-t1-L1');
    expect(tester.widget<RatingChip>(find.byKey(const Key('rate-new-t1-L1'))).selected, isFalse);
    await _tap(tester, 'attendance-t2');
    await _save(tester);
    expect(_entries(await r.body(tester), 't1'), isEmpty);
  });

  testWidgets('absent then present restores the entries', (tester) async {
    final r = await _open(tester);
    await _tap(tester, 'rate-new-t1-L1');
    await _tap(tester, 'addRevision-t1');
    await _tap(tester, 'rate-rev-t1-0-L2');
    await _save(tester);
    final before = _entries(await r.body(tester), 't1');
    expect(before, hasLength(2));

    await _tap(tester, 'attendance-t1'); // absent
    await _save(tester);
    expect(_entries(await r.body(tester), 't1'), isEmpty);

    for (var i = 0; i < 3; i++) {
      await _tap(tester, 'attendance-t1'); // late, excused, present
    }
    expect(tester.widget<RatingChip>(find.byKey(const Key('rate-new-t1-L1'))).selected, isTrue);
    await _save(tester);
    expect(_entries(await r.body(tester), 't1'), before, reason: 'same ids, ranges and ratings');
  });

  testWidgets('entry and session ids are stable across two saves', (tester) async {
    final r = await _open(tester);
    await _tap(tester, 'rate-new-t1-L1');
    await _save(tester);
    final first = (await r.items(tester)).single;

    await _tap(tester, 'rate-new-t1-L4');
    await _save(tester);
    final second = (await r.items(tester)).single;

    expect(second.sessionId, first.sessionId);
    expect(second.revision, first.revision + 1, reason: 'each save enqueues again; the last wins');
    final e1 = _entries(first.body, 't1').single;
    final e2 = _entries(second.body, 't1').single;
    expect(e2['id'], e1['id']);
    expect(e2['ratingLevelId'], 'L4');
  });

  testWidgets('a failed save keeps the draft and says so', (tester) async {
    final r = await _open(tester);
    await _tap(tester, 'rate-new-t1-L1');

    r.user.id = null; // signed out underneath: enqueue throws
    await _save(tester);
    expect(find.text('تم الحفظ — سيُرسل تلقائيًا'), findsNothing);
    expect(find.byKey(const Key('recordSaveError')), findsOneWidget);
    expect(await r.items(tester), isEmpty);
    expect(tester.widget<RatingChip>(find.byKey(const Key('rate-new-t1-L1'))).selected, isTrue, reason: 'draft kept');

    r.user.id = 'u1';
    await _save(tester);
    expect(_entries(await r.body(tester), 't1').single['ratingLevelId'], 'L1');
  });

  testWidgets('back with unsaved changes asks first', (tester) async {
    final r = await _open(tester);
    await _tap(tester, 'rate-new-t1-L1');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('تغييرات غير محفوظة'), findsOneWidget);
    await tester.tap(find.byKey(const Key('unsavedStay')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('recordSave')), findsOneWidget, reason: 'still recording');

    await _save(tester);
    await tester.tap(find.byType(BackButton));
    await _settle(tester);
    expect(find.text('تغييرات غير محفوظة'), findsNothing, reason: 'saved: leaves at once');
    expect(r.h.topLocation, '/i/i1/classes');
  });

  testWidgets('discarding unsaved changes leaves the page', (tester) async {
    final r = await _open(tester);
    await _tap(tester, 'rate-new-t1-L1');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('unsavedDiscard')));
    await _settle(tester);
    expect(r.h.topLocation, '/i/i1/classes');
    expect(await r.items(tester), isEmpty);
  });

  testWidgets('a GENERAL subject records attendance and notes only', (tester) async {
    final r = await _open(tester);
    await tester.tap(find.byKey(const Key('recordSubject')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('درس').last);
    await _settle(tester);

    expect(find.byKey(const Key('newRange-t1')), findsNothing);
    expect(find.byKey(const Key('addRevision-t1')), findsNothing);
    expect(find.byKey(const Key('attendance-t1')), findsOneWidget);
    expect(find.byKey(const Key('note-t1')), findsOneWidget);

    await _tap(tester, 'note-t1');
    await tester.enterText(find.byKey(const Key('teacherNote')), 'شارك جيدًا');
    await tester.enterText(find.byKey(const Key('privateNote')), 'متعب اليوم');
    expect(tester.widget<TextField>(find.byKey(const Key('teacherNote'))).maxLength, 2000);
    expect(tester.widget<TextField>(find.byKey(const Key('privateNote'))).maxLength, 2000);
    await tester.tap(find.byKey(const Key('notesSave')));
    await tester.pumpAndSettle();
    await _save(tester);

    final body = await r.body(tester);
    expect(body['subjectId'], FakeBackend.lessonSubjectId);
    expect(_line(body, 't1')['teacherNote'], 'شارك جيدًا');
    expect(_line(body, 't1')['privateNote'], 'متعب اليوم');
    expect(_entries(body, 't1'), isEmpty);
  });

  testWidgets('a teacher not assigned to the class gets an Arabic message', (tester) async {
    final b = _backend()
      ..forcedProblems['GET /api/v1/institutions/i1/classes/c1/session-template'] = (
        status: 403,
        detail: 'Not a teacher of this class',
      );
    await _open(tester, backend: b);
    expect(find.text('لا يمكنك تسجيل حصص هذه الحلقة إلا إذا كنت مشرفًا أو معلّمًا لها.'), findsOneWidget);
  });
  testWidgets('a save still in the outbox is offered and reopened from it', (tester) async {
    final db = await _queuedDb(tester);
    final r = await _open(tester, db: Future.value(db));

    expect(find.byKey(const Key('existingBanner')), findsOneWidget, reason: 'not on the server yet, but saved');
    await tester.tap(find.byKey(const Key('openExisting')));
    await _settle(tester);
    expect(tester.widget<RatingChip>(find.byKey(const Key('rate-new-t1-L2'))).selected, isTrue);

    await _tap(tester, 'rate-new-t1-L1');
    await _save(tester);
    final item = (await r.items(tester)).single;
    expect(item.sessionId, 'sess-queued', reason: 'the queued save is updated, not duplicated');
    expect(_entries(item.body, 't1').single['id'], 'e-queued');
  });

  testWidgets('the session note is set from the app bar menu', (tester) async {
    final r = await _open(tester);
    await tester.tap(find.byKey(const Key('recordMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menuSessionNote')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('sessionNote')), 'حصة مراجعة عامة');
    await tester.tap(find.byKey(const Key('sessionNoteSave')));
    await tester.pumpAndSettle();
    await _save(tester);
    expect((await r.body(tester))['note'], 'حصة مراجعة عامة');
  });

  testWidgets('a refused save is still offered and keeps its ids; a deleted one (410) is not', (tester) async {
    final r = await _open(
      tester,
      db: Future.value(await _queuedDb(tester, status: OutboxStatus.failed, lastStatus: 400)),
    );
    expect(find.byKey(const Key('existingBanner')), findsOneWidget);
    await tester.tap(find.byKey(const Key('openExisting')));
    await _settle(tester);
    await _tap(tester, 'rate-new-t1-L3');
    await _save(tester);
    final item = (await r.items(tester)).single;
    expect(item.sessionId, 'sess-queued');
    expect(_entries(item.body, 't1').single['id'], 'e-queued');
  });

  testWidgets('a save deleted on the server (410) is not offered', (tester) async {
    await _open(tester, db: Future.value(await _queuedDb(tester, status: OutboxStatus.failed, lastStatus: 410)));
    expect(find.byKey(const Key('existingBanner')), findsNothing);
  });

  testWidgets('without the Quran structure the server labels are shown and the picker explains', (tester) async {
    final b = _backend()..quranUnavailable = true;
    await _open(tester, backend: b);
    expect(
      find.descendant(of: find.byKey(const Key('newRange-t1')), matching: find.text('الحزب 59، الثمن 4')),
      findsOneWidget,
    );
    await _tap(tester, 'newRange-t1');
    expect(find.textContaining('تعذّر تحميل بيانات المصحف'), findsOneWidget);
    expect(find.byKey(const Key('range-confirm')), findsNothing);

    // Riverpod keeps retrying the failed structure load on a timer: unmount so it stops.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 5));
  });

  testWidgets('students no longer in the class are dropped from a reopened session, and said so', (tester) async {
    final b = _backend();
    b.existingSessionIds.add('sess-old');
    b.savedSessions['sess-old'] = {
      'id': 'sess-old',
      'classId': 'c1',
      'subjectId': FakeBackend.quranSubjectId,
      'date': '2026-12-18',
      'teacherId': 'u1',
      'createdAt': '2026-12-18T08:00:00.000Z',
      'updatedAt': '2026-12-18T08:00:00.000Z',
      'students': [
        {'studentId': 't1', 'attendance': 'PRESENT', 'entries': <Object?>[]},
        {'studentId': 'moved-away', 'attendance': 'PRESENT', 'entries': <Object?>[]},
      ],
    };
    final r = await _open(tester, backend: b);
    await tester.tap(find.byKey(const Key('openExisting')));
    await _settle(tester);
    expect(find.byKey(const Key('droppedStudents')), findsOneWidget);
    expect(find.text('تمت إزالة 1 من التلاميذ الذين لم يعودوا في هذه الحلقة'), findsOneWidget);

    await _tap(tester, 'attendance-t2');
    await _save(tester);
    final ids = ((await r.body(tester))['students'] as List).map((l) => (l as Map)['studentId']);
    expect(ids, isNot(contains('moved-away')));
  });

  testWidgets('headerShowsClassAndToday', (tester) async {
    await _open(tester);
    expect(find.text('القسم الأول · اليوم'), findsOneWidget);
    expect(find.text('تسجيل حصة'), findsOneWidget);
  });

  testWidgets('stickySaveShowsDoneOfTotal', (tester) async {
    await _open(tester, backend: _manyBackend(14));
    expect(find.text('حفظ الحصة · 0 من 14'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await _tap(tester, 'rate-new-s$i-L1');
    }
    expect(find.text('حفظ الحصة · 5 من 14'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('recordSave')), matching: find.text('حفظ الحصة · 5 من 14')),
      findsOneWidget,
    );
  });

  testWidgets('saveBarVisibleWithoutScrollingFor40Students', (tester) async {
    await _open(tester, backend: _manyBackend(40));
    final screen = Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
    final save = tester.getRect(find.byKey(const Key('recordSave')));
    expect(screen.contains(save.topLeft) && screen.contains(save.bottomRight - const Offset(1, 1)), isTrue,
        reason: 'save at $save inside $screen');
    expect(find.byKey(const Key('student-s39')), findsNothing, reason: 'the list is longer than the screen');
  });

  testWidgets('attendanceTargetsAtLeast48', (tester) async {
    await _open(tester);
    for (final sid in ['t1', 't2', 't3']) {
      await tester.ensureVisible(find.byKey(Key('attendance-$sid')));
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byKey(Key('attendance-$sid')));
      expect(size.height, greaterThanOrEqualTo(48), reason: sid);
      expect(size.width, greaterThanOrEqualTo(48), reason: sid);
    }
  });

  testWidgets('filterPendingHidesDone', (tester) async {
    await _open(tester);
    expect(find.text('الكل 3'), findsOneWidget);
    expect(find.text('لم يُسجَّل 3'), findsOneWidget);
    expect(find.text('غائبون 0'), findsOneWidget);

    await _tap(tester, 'rate-new-t1-L1'); // rated: done
    await _tap(tester, 'attendance-t2'); // absent: done
    expect(find.text('لم يُسجَّل 1'), findsOneWidget);
    expect(find.text('غائبون 1'), findsOneWidget);

    await _tap(tester, 'filter-pending');
    expect(find.byKey(const Key('student-t1')), findsNothing);
    expect(find.byKey(const Key('student-t2')), findsNothing);
    expect(find.byKey(const Key('student-t3')), findsOneWidget);

    await _tap(tester, 'filter-absent');
    expect(find.byKey(const Key('student-t1')), findsNothing);
    expect(find.byKey(const Key('student-t2')), findsOneWidget);
    expect(find.byKey(const Key('student-t3')), findsNothing);

    await _tap(tester, 'filter-all');
    for (final sid in ['t1', 't2', 't3']) {
      expect(find.byKey(Key('student-$sid')), findsOneWidget);
    }
  });

  testWidgets('recordingTapsUnchanged', (tester) async {
    final r = await _open(tester);
    // One tap marks absent, one tap saves.
    await tester.tap(find.byKey(const Key('attendance-t2')));
    await tester.pumpAndSettle();
    expect(_inRow('t2', find.text('غائب')), findsOneWidget);
    await _save(tester);
    expect(_line(await r.body(tester), 't2')['attendance'], 'ABSENT');
  });
  testWidgets('pendingFilterKeepsARowMidEntry', (tester) async {
    await _open(tester);
    await _tap(tester, 'filter-pending');
    await _tap(tester, 'rate-new-t1-L1'); // t1 is now done…
    expect(
      find.byKey(const Key('student-t1')),
      findsOneWidget,
      reason: '…but stays while the filter is on',
    );
    expect(
      find.text('لم يُسجَّل 2'),
      findsOneWidget,
      reason: 'the count is live',
    );
    await _tap(tester, 'addRevision-t1');
    await _tap(tester, 'rate-rev-t1-0-L2');
    expect(
      tester
          .widget<RatingChip>(find.byKey(const Key('rate-rev-t1-0-L2')))
          .selected,
      isTrue,
    );

    await _save(tester);
    expect(
      find.byKey(const Key('student-t1')),
      findsNothing,
      reason: 'saving takes the filter again',
    );
    expect(find.byKey(const Key('student-t2')), findsOneWidget);
  });

  /// Opens the page on a 360 dp phone, tall enough for all of it.
  Future<void> openSmall(WidgetTester tester, String language, double scale) async {
    await loadUiFont();
    tester.view.physicalSize = const Size(360, 3000);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final backend = _backend();
    backend.me = {...backend.me, 'locale': language};
    await _open(tester, backend: backend, prefs: {'app_language': language});
  }

  // Heights measured with this very code at 984ec96, before the new design.
  for (final (language, scale, openBefore) in [
    ('ar', 1.0, 276.0),
    ('ar', 1.3, 313.2),
    ('en', 1.0, 268.0),
    ('en', 1.3, 275.0),
  ]) {
    testWidgets('a row is no taller than before the new design ($language, $scale)', (tester) async {
      await openSmall(tester, language, scale);
      final row = find.byKey(const Key('student-t1'));
      final chips = find.descendant(of: row, matching: find.byType(RatingChip));
      final lines = {for (final e in chips.evaluate()) tester.getTopLeft(find.byWidget(e.widget)).dy};
      expect(lines, hasLength(2));
      // One dp more with large text: the name's line height is now a token.
      expect(tester.getSize(row).height, lessThanOrEqualTo(openBefore + 1));

      await _tap(tester, 'attendance-t1'); // absent: collapsed
      expect(tester.getSize(row).height, lessThanOrEqualTo(64));
    });
  }

  testWidgets('at twice the text size the note button is still fully on the row', (tester) async {
    await openSmall(tester, 'en', 2);
    for (final sid in ['t1', 't2', 't3']) {
      for (var i = 0; i < 4; i++) {
        expect(tester.takeException(), isNull);
        final row = tester.getRect(find.byKey(Key('student-$sid')));
        final note = tester.getRect(find.byKey(Key('note-$sid')));
        expect(note.width, greaterThanOrEqualTo(48));
        expect(note.left, greaterThanOrEqualTo(row.left));
        expect(note.right, lessThanOrEqualTo(row.right));
        await _tap(tester, 'attendance-$sid'); // each of the four labels
      }
    }
  });
}
