import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/features/progress/presentation/history_timeline.dart';
import 'package:school_followup/features/progress/presentation/progress_view.dart';
import 'package:school_followup/core/time/institution_today.dart';
import 'package:school_followup/core/ui/large_title_page.dart';
import 'package:school_followup/core/ui/status_pill.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/core/ui/topic_disc.dart';

import '../../core/fake_backend.dart';
import '../../core/ui/ui_matrix.dart';
import '../../l10n/main_screens.dart' show loadUiFont;
import '../auth/auth_harness.dart';
import '../children/children_fixtures.dart';

const _long = 'عبدالرحمنبنعبداللهالمصطفىالأمي';
const _longEn = 'AbdurrahmanibnAbdullahalMustafa';

Map<String, Object?> _progress() => {
  ...childProgressJson(),
  'targetPercent': 0.5,
  'hizbs': [
    for (var n = 1; n <= 60; n++)
      {'number': n, 'memorizedFraction': n <= 3 ? 1.0 : (n == 4 ? 0.125 : 0.0), 'needsRevision': n == 2},
  ],
};

Map<String, Object?> _entry(String id, String kind, String date, {String? rating}) => {
  'id': id,
  'kind': kind,
  'fromIdx': 1,
  'toIdx': 20,
  'label': 'سورة البقرة 1-20',
  'date': date,
  'ratingLevelId': rating,
  'ratingLabel': rating == null ? null : 'ممتاز',
};

Map<String, Object?> _attendance(String session, String date, String status) => {
  'sessionId': session,
  'date': date,
  'classId': 'c1',
  'subjectId': FakeBackend.quranSubjectId,
  'attendance': status,
};

/// A staff backend whose student s1 has progress and a short history.
FakeBackend _staff({String first = 'يوسف', String last = 'بن علي', List<Map<String, Object?>>? attendance}) {
  final b = FakeBackend()
    ..progress = _progress()
    ..history = {
      'entries': [_entry('e1', 'NEW', '2026-12-19', rating: 'L1'), _entry('e2', 'REVISION', '2026-12-17')],
      'attendance':
          attendance ??
          [
            _attendance('x1', '2026-12-19', 'PRESENT'),
            _attendance('x2', '2026-12-17', 'LATE'),
            _attendance('x3', '2026-12-15', 'ABSENT'),
            _attendance('x4', '2026-12-13', 'EXCUSED'),
            _attendance('x5', '2026-12-11', 'PRESENT'),
            // Older than 30 days: not counted.
            _attendance('x6', '2026-11-01', 'ABSENT'),
          ],
    };
  b.students[0] = {...b.students[0], 'firstName': first, 'lastName': last};
  return b;
}

Future<Harness> _open(
  WidgetTester tester,
  String path,
  FakeBackend backend, {
  bool night = false,
  bool en = false,
  Size size = const Size(400, 2400),
  double scale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  if (en) backend.me = {...backend.me, 'locale': 'en'};
  return startApp(
    tester,
    path,
    backend: backend,
    refreshToken: 'r1',
    prefs: {'app_language': en ? 'en' : 'ar', 'app_theme': night ? 'night' : 'day'},
    overrides: [clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 21, 9))],
  );
}

double _top(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;

void main() {
  setUpAll(loadUiFont);

  group('student page', () {
    testWidgets('the name is the large title, and the progress comes first', (tester) async {
      await _open(tester, '/i/i1/students/s1', _staff());
      expect(find.byType(LargeTitlePage), findsOneWidget);
      expect(find.descendant(of: find.byType(LargeTitlePage), matching: find.text('يوسف بن علي')), findsOneWidget);
      final card = find.byKey(const Key('totalHizbs'));
      expect(find.descendant(of: card, matching: find.text('الحفظ الكلي')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('15 من 60 حزبًا')), findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('ي')),
        findsOneWidget,
        reason: 'the initial',
      );
      expect(find.descendant(of: card, matching: find.byKey(const Key('percentBar'))), findsOneWidget);
      expect(find.descendant(of: card, matching: find.byKey(const Key('targetBar'))), findsOneWidget);
      // Today's order below it.
      final order = [
        card,
        find.byKey(const Key('factReached')),
        find.byKey(const Key('factAttendance')),
        find.byKey(const Key('hizb-1')),
        find.text('للمراجعة'),
        find.text('آخر الحصص'),
        find.byKey(const Key('historyItem-e1')),
      ];
      final ys = [for (final f in order) _top(tester, f)];
      expect(ys, orderedEquals([...ys]..sort()));
    });

    testWidgets('the facts: reached in the Quran font, riwaya, 30-day attendance', (tester) async {
      await _open(tester, '/i/i1/students/s1', _staff());
      final reached = find.descendant(of: find.byKey(const Key('factReached')), matching: find.text('سورة الملك'));
      expect(reached, findsOneWidget);
      expect(tester.widget<Text>(reached).style?.fontFamily, 'AmiriQuran');
      expect(
        find.descendant(of: find.byKey(const Key('factNext')), matching: find.text('سورة التحريم')),
        findsOneWidget,
      );
      expect(find.descendant(of: find.byKey(const Key('factRiwaya')), matching: find.text('ورش')), findsOneWidget);
      // Present, late and present attended; one absent; excused and the
      // November absence not counted: 3 of 4.
      final attendance = find.byKey(const Key('factAttendance'));
      expect(find.descendant(of: attendance, matching: find.text('الحضور (30 يومًا)')), findsOneWidget);
      expect(find.descendant(of: attendance, matching: find.text('75٪')), findsOneWidget);
      expect(find.descendant(of: attendance, matching: find.byType(StatusPill)), findsNothing);
    });

    testWidgets('two missed sessions in a row add no tag: the figure alone', (tester) async {
      await _open(
        tester,
        '/i/i1/students/s1',
        _staff(
          attendance: [
            _attendance('x1', '2026-12-19', 'ABSENT'),
            _attendance('x2', '2026-12-17', 'ABSENT'),
            _attendance('x3', '2026-12-15', 'PRESENT'),
          ],
        ),
      );
      final attendance = find.byKey(const Key('factAttendance'));
      expect(find.descendant(of: attendance, matching: find.text('33٪')), findsOneWidget);
      expect(find.descendant(of: attendance, matching: find.byType(StatusPill)), findsNothing);
      expect(find.text('غياب'), findsNothing);
    });

    testWidgets('the attendance fact waits with a placeholder, and says «—» for none or an error', (tester) async {
      final progress =
          standardSerializers.deserializeWith(ProgressResponse.serializer, {..._progress(), 'studentId': 's1'})!;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 3200);
      addTearDown(tester.view.reset);
      Future<Finder> show(AsyncValue<TimelineHistory> history) async {
        await tester.pumpWidget(
          lookHost(
            looks.first,
            Scaffold(
              body: SingleChildScrollView(
                child: ProgressView(
                  name: 'يوسف',
                  progress: progress,
                  history: history,
                  onRetryHistory: () {},
                  today: DateTime(2026, 12, 21),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        return find.byKey(const Key('factAttendance'));
      }

      var fact = await show(const AsyncLoading());
      expect(find.descendant(of: fact, matching: find.byKey(const Key('factLoading'))), findsOneWidget);
      expect(find.descendant(of: fact, matching: find.text('—')), findsNothing);

      fact = await show(AsyncError(Exception('x'), StackTrace.empty));
      expect(find.descendant(of: fact, matching: find.byKey(const Key('factLoading'))), findsNothing);
      expect(find.descendant(of: fact, matching: find.text('—')), findsOneWidget);

      fact = await show(const AsyncData(TimelineHistory(entries: [], attendance: [])));
      expect(find.descendant(of: fact, matching: find.byKey(const Key('factLoading'))), findsNothing);
      expect(find.descendant(of: fact, matching: find.text('—')), findsOneWidget);
    });

    testWidgets('recent sessions are grouped by day, a disc per topic', (tester) async {
      await _open(tester, '/i/i1/students/s1', _staff());
      TopicDisc disc(String id) => tester.widget<TopicDisc>(
        find.descendant(of: find.byKey(Key('historyItem-$id')), matching: find.byType(TopicDisc)),
      );
      expect(disc('e1').topic, Topic.attendance);
      expect(disc('e1').icon, Icons.check);
      expect(disc('e2').topic, Topic.revision);
      expect(disc('e2').icon, Icons.refresh);
      expect(find.text('حفظ جديد'), findsOneWidget);
      expect(find.text('مراجعة'), findsOneWidget);
      expect(find.text('معذور'), findsOneWidget);
    });

    testWidgets('parents are one tap away, as before', (tester) async {
      final h = await _open(tester, '/i/i1/students/s1', _staff());
      await tester.tap(find.byKey(const Key('studentParents')));
      await tester.pumpAndSettle();
      expect(h.topLocation, '/i/i1/students/s1/parents');
    });
  });

  group('child page', () {
    testWidgets('the same layout as the student page, without staff actions', (tester) async {
      final b = parentBackend([childJson('s1', 'يوسف', 'بن علي')]);
      b.childAttendance['s1'] = [
        {'sessionId': 'x1', 'date': '2026-12-19', 'subjectName': 'تحفيظ', 'attendance': 'PRESENT'},
      ];
      await _open(tester, '/children/s1', b);
      expect(find.descendant(of: find.byType(LargeTitlePage), matching: find.text('يوسف بن علي')), findsOneWidget);
      expect(find.byKey(const Key('totalHizbs')), findsOneWidget);
      expect(find.byKey(const Key('factReached')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('factAttendance')), matching: find.text('100٪')), findsOneWidget);
      expect(find.byKey(const Key('studentParents')), findsNothing);
      expect(find.byType(IconButton), findsOneWidget, reason: 'back only');
    });
  });

  group('class page', () {
    testWidgets('large title, figures row, grouped students, floating record', (tester) async {
      final b = FakeBackend()
        ..overview = [
          {
            'studentId': 's1',
            'firstName': 'يوسف',
            'lastName': 'بن علي',
            'riwaya': 'WARSH',
            'percent': 0.4,
            'reached': null,
            'lastResult': null,
            'attendanceStreak': 0,
            'absentStreak': 0,
            'needsRevisionCount': 0,
            'presentLast30': 3,
            'absentLast30': 1,
            'followUp': null,
          },
        ];
      final h = await _open(tester, '/i/i1/classes/c1', b);
      expect(find.descendant(of: find.byType(LargeTitlePage), matching: find.text('القسم الأول')), findsOneWidget);
      expect(find.byKey(const Key('classAverage')), findsOneWidget);
      expect(find.byKey(const Key('classAttendance')), findsOneWidget);
      // Students share one card; each row stays dense with its bar.
      expect(
        _top(tester, find.byKey(const Key('student-s1'))),
        lessThan(_top(tester, find.byKey(const Key('student-s2')))),
      );
      expect(tester.getSize(find.byKey(const Key('student-s1'))).height, lessThanOrEqualTo(64));
      expect(
        find.descendant(of: find.byKey(const Key('student-s1')), matching: find.byKey(const Key('progressFill'))),
        findsOneWidget,
      );
      // One tap each, as before.
      await tester.tap(find.byKey(const Key('newStudent')));
      await tester.pumpAndSettle();
      expect(h.topLocation, '/i/i1/classes/c1/students/new');
    });
  });

  testWidgets('a failed sessions tab shows its error and retry whole at 360 dp', (tester) async {
    final b = FakeBackend()
      ..forcedProblems['GET /api/v1/institutions/i1/sessions'] = (status: 500, detail: 'boom');
    await _open(tester, '/i/i1/classes/c1', b, size: const Size(360, 1200));
    await tester.tap(find.byKey(const Key('classTab-sessions')));
    await waitForLoad(tester);
    expect(find.byKey(const Key('retry')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final night in [false, true]) {
    for (final en in [false, true]) {
      final look = '${night ? 'night' : 'day'} ${en ? 'en' : 'ar'}';
      testWidgets('$look: class, student, child, overview and recording fit 360 dp at 1.3 with long names', (
        tester,
      ) async {
        final name = en ? _longEn : _long;
        Future<void> through(String path, FakeBackend b, String shown) async {
          await tester.pumpWidget(const SizedBox());
          await _open(tester, path, b, night: night, en: en, size: const Size(360, 740), scale: 1.3);
          expect(tester.takeException(), isNull, reason: path);
          expect(find.byKey(Key(shown)), findsOneWidget, reason: path);
          final page = Theme.of(tester.element(find.byType(Scaffold).last));
          expect(page.brightness, night ? Brightness.dark : Brightness.light, reason: path);
          expect(
            Directionality.of(tester.element(find.byType(Scaffold).last)),
            en ? TextDirection.ltr : TextDirection.rtl,
          );
          for (var i = 0; i < 10; i++) {
            await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '$path after ${i + 1} scrolls');
          }
        }

        FakeBackend staff() {
          final b = _staff(first: name, last: name);
          b.classes[0] = {...b.classes[0], 'name': '$name $name'};
          b.overview = [
            {
              'studentId': 's1',
              'firstName': name,
              'lastName': name,
              'riwaya': 'WARSH',
              'percent': 0.4,
              'reached': {'label': 'سورة البقرة 1-20'},
              'lastResult': {'date': '2026-12-10', 'ratingLabel': 'ممتاز', 'kind': 'NEW'},
              'attendanceStreak': 0,
              'absentStreak': 3,
              'needsRevisionCount': 2,
              'presentLast30': 3,
              'absentLast30': 1,
              'followUp': 'ABSENT_TWICE',
            },
          ];
          b.templateStudents.add({
            'studentId': 's1',
            'firstName': name,
            'lastName': name,
            'riwaya': 'WARSH',
            'suggestedNew': {'fromIdx': 5729, 'toIdx': 5923, 'label': 'x'},
            'suggestedRevision': null,
          });
          return b;
        }

        await through('/i/i1/students/s1', staff(), 'totalHizbs');
        await through('/i/i1/classes/c1', staff(), 'student-s1');
        await through('/i/i1/classes/c1/overview', staff(), 'overviewRow-s1');
        await through('/i/i1/classes/c1/record', staff(), 'recordSave');
        await through('/children/s1', parentBackend([childJson('s1', name, name)]), 'totalHizbs');
      });
    }
  }

  testWidgets('the hizb map at night keeps its looks apart', (tester) async {
    await _open(tester, '/i/i1/students/s1', _staff(), night: true);
    BoxDecoration deco(int n) => tester.widget<Container>(find.byKey(Key('hizb-$n'))).decoration! as BoxDecoration;
    const p = AppPalette.night;
    Color seen(int n) => Color.alphaBlend(deco(n).color!, p.card);
    // 1/8 against none, full against partial.
    expect(contrastRatio(seen(4), seen(5)), greaterThanOrEqualTo(1.5));
    expect(seen(1), p.accent);
    expect(contrastRatio(seen(4), p.accent), greaterThan(2));
  });
}
