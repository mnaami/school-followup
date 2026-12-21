import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/status_pill.dart';

import '../../core/fake_backend.dart';
import '../children/children_fixtures.dart';
import '../roster/schedule_fixtures.dart' show loadUiFont, textIn;
import 'home_fixtures.dart';

/// Today is Tuesday 2026-12-22.
Map<String, Object?> _maghrib([String date = '2026-12-22']) =>
    occurrenceJson(date, 'MAGHRIB', end: 'ISHA', startsAt: '17:39', endsAt: '19:03');

FakeBackend _teacher(List<Map<String, Object?>> classes, {int? expected, int recorded = 0}) => staffBackend(
  home: homeJson(
    teacher: teacherSectionJson(classes: classes, expectedTodayCount: expected, recordedTodayCount: recorded),
  ),
);

Finder _row(String id) => find.byKey(Key('homeClass-$id'));

Future<void> _small(WidgetTester tester, {double scale = 1}) async {
  await loadUiFont();
  tester.view.physicalSize = const Size(360, 900);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

void main() {
  group('teacher class rows', () {
    testWidgets('on today and not recorded: the slot and a warning pill', (tester) async {
      await startHome(tester, _teacher([homeClassJson('c1', 'حلقة أ', today: [_maghrib()], next: _maghrib())]));
      expect(textIn(tester, _row('c1')), contains('اليوم بعد المغرب (17:39) إلى العشاء'));
      expect(find.descendant(of: _row('c1'), matching: find.text('لم تُسجَّل اليوم')), findsOneWidget);
    });

    testWidgets('on today and never recorded: same pill', (tester) async {
      await startHome(
        tester,
        _teacher([homeClassJson('c1', 'حلقة أ', lastSessionDate: null, today: [_maghrib()])]),
      );
      expect(find.descendant(of: _row('c1'), matching: find.text('لم تُسجَّل اليوم')), findsOneWidget);
      expect(find.descendant(of: _row('c1'), matching: find.text('لا حصص بعد')), findsNothing);
    });

    testWidgets('on today and recorded: the slot and «تمّ اليوم»', (tester) async {
      await startHome(
        tester,
        _teacher([homeClassJson('c1', 'حلقة أ', recordedToday: true, today: [_maghrib()])]),
      );
      expect(textIn(tester, _row('c1')), contains('اليوم بعد المغرب (17:39) إلى العشاء'));
      expect(find.descendant(of: _row('c1'), matching: find.text('تمّ اليوم')), findsOneWidget);
    });

    testWidgets('recorded though not on today: line as now, «تمّ اليوم»', (tester) async {
      await startHome(
        tester,
        _teacher([
          homeClassJson('c1', 'حلقة أ', recordedToday: true, lastSessionDate: '2026-12-22', next: _maghrib('2026-12-27')),
        ]),
      );
      final t = textIn(tester, _row('c1'));
      expect(t, contains('14 طالبًا · آخر حصة اليوم'));
      expect(t, isNot(contains('المغرب')));
      expect(find.descendant(of: _row('c1'), matching: find.text('تمّ اليوم')), findsOneWidget);
    });

    testWidgets('a schedule but not on today, not recorded: the next slot, no pill', (tester) async {
      await startHome(tester, _teacher([homeClassJson('c1', 'حلقة أ', next: _maghrib('2026-12-27'))]));
      expect(textIn(tester, _row('c1')), contains('الأحد بعد المغرب (17:39) إلى العشاء'));
      expect(find.descendant(of: _row('c1'), matching: find.byType(StatusPill)), findsNothing);
      for (final p in ['لم تُسجَّل اليوم', 'تمّ اليوم', 'لا حصص بعد']) {
        expect(find.descendant(of: _row('c1'), matching: find.text(p)), findsNothing);
      }
    });

    testWidgets('the pill finder does find a pill in a row that has one', (tester) async {
      await startHome(tester, _teacher([homeClassJson('c1', 'حلقة أ', today: [_maghrib()])]));
      expect(find.descendant(of: _row('c1'), matching: find.byType(StatusPill)), findsOneWidget);
    });

    testWidgets('no schedule: exactly as before', (tester) async {
      await startHome(
        tester,
        _teacher([homeClassJson('c1', 'حلقة أ'), homeClassJson('c2', 'حلقة ب', lastSessionDate: null)]),
      );
      expect(textIn(tester, _row('c1')), contains('14 طالبًا · آخر حصة أمس'));
      expect(find.descendant(of: _row('c1'), matching: find.text('لم تُسجَّل اليوم')), findsOneWidget);
      expect(find.descendant(of: _row('c2'), matching: find.text('لا حصص بعد')), findsOneWidget);
    });

    testWidgets('a prayer without a calculated hour has no parentheses', (tester) async {
      await startHome(
        tester,
        _teacher([
          homeClassJson('c1', 'حلقة أ', today: [occurrenceJson('2026-12-22', 'FAJR')]),
        ]),
      );
      final t = textIn(tester, _row('c1'));
      expect(t, contains('اليوم بعد الفجر'));
      expect(t, isNot(contains('(')));
    });

    testWidgets('a clock slot today', (tester) async {
      await startHome(
        tester,
        _teacher([
          homeClassJson('c1', 'حلقة أ', today: [occurrenceJson('2026-12-22', '18:00', end: '19:00')]),
        ]),
      );
      expect(textIn(tester, _row('c1')), contains('اليوم من 18:00 إلى 19:00'));
    });

    testWidgets('two today: the first and a count, never overflowing at 360 and 1.3', (tester) async {
      await _small(tester, scale: 1.3);
      await startHome(
        tester,
        _teacher([
          homeClassJson(
            'c1',
            'حلقة عمر بن الخطاب للكبار',
            today: [
              occurrenceJson('2026-12-22', 'FAJR', end: 'DHUHR', startsAt: '06:23', endsAt: '12:30'),
              _maghrib(),
            ],
          ),
        ]),
      );
      expect(textIn(tester, _row('c1')), contains('اليوم بعد الفجر (06:23) إلى الظهر · +1'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the «+1» is isolated left to right and not cut off at 360 and 1.3', (tester) async {
      await _small(tester, scale: 1.3);
      await startHome(
        tester,
        _teacher([
          homeClassJson(
            'c1',
            'حلقة عمر بن الخطاب للكبار',
            today: [
              occurrenceJson('2026-12-22', 'FAJR', end: 'DHUHR', startsAt: '06:23', endsAt: '12:30'),
              _maghrib(),
            ],
          ),
        ]),
      );
      final subtitle = find.descendant(of: _row('c1'), matching: find.textContaining('·'));
      expect(tester.widget<Text>(subtitle).data, endsWith('\u2066+1\u2069'));
      final paragraph = tester.renderObject<RenderParagraph>(subtitle);
      expect(paragraph.didExceedMaxLines, isFalse, reason: 'the count is the end of the line: an ellipsis would eat it');
    });

    testWidgets('three today in English: the count stays isolated', (tester) async {
      await startHome(
        tester,
        _teacher([
          homeClassJson('c1', 'A', today: [_maghrib(), _maghrib(), _maghrib()]),
        ]),
        locale: const Locale('en'),
      );
      final subtitle = find.descendant(of: _row('c1'), matching: find.textContaining('·'));
      expect(tester.widget<Text>(subtitle).data, endsWith('\u2066+2\u2069'));
    });

    testWidgets('rows keep the server order', (tester) async {
      await startHome(
        tester,
        _teacher([
          homeClassJson('c2', 'ب', today: [_maghrib()]),
          homeClassJson('c1', 'أ'),
        ]),
      );
      expect(tester.getTopLeft(_row('c2')).dy, lessThan(tester.getTopLeft(_row('c1')).dy));
    });

    testWidgets('English', (tester) async {
      await startHome(
        tester,
        _teacher([
          homeClassJson('c1', 'A', today: [_maghrib()]),
          homeClassJson('c2', 'B', next: _maghrib('2026-12-27')),
        ]),
        locale: const Locale('en'),
      );
      expect(textIn(tester, _row('c1')), contains('Today after Maghrib (17:39) to Isha'));
      expect(textIn(tester, _row('c1')), contains('Not recorded today'));
      expect(textIn(tester, _row('c2')), contains('Sunday after Maghrib (17:39) to Isha'));
    });
  });

  group('a row with a tag at 360 and 1.3', () {
    for (final en in [false, true]) {
      testWidgets('${en ? 'English' : 'Arabic'}: the longest line and «not recorded» keep title and slot whole', (
        tester,
      ) async {
        await _small(tester, scale: 1.3);
        final name = en ? 'Omar ibn al-Khattab' : 'حلقة عمر بن الخطاب';
        await startHome(
          tester,
          _teacher([
            homeClassJson(
              'c1',
              name,
              today: [
                occurrenceJson('2026-12-22', 'MAGHRIB', end: 'ISHA', startsAt: '17:39', endsAt: '19:03'),
                occurrenceJson('2026-12-22', 'ISHA', end: '21:00', startsAt: '19:03'),
              ],
            ),
          ]),
          locale: Locale(en ? 'en' : 'ar'),
        );
        await tester.scrollUntilVisible(_row('c1'), 200);
        expect(tester.takeException(), isNull);
        final pill = find.descendant(of: _row('c1'), matching: find.text(en ? 'Not recorded today' : 'لم تُسجَّل اليوم'));
        expect(pill, findsOneWidget);
        final title = find.descendant(of: _row('c1'), matching: find.text(name));
        expect(tester.renderObject<RenderParagraph>(title).didExceedMaxLines, isFalse, reason: 'title cut');
        final subtitle = find.descendant(of: _row('c1'), matching: find.textContaining('·'));
        expect(tester.widget<Text>(subtitle).data, contains(en ? 'to Isha' : 'إلى العشاء'));
        expect(tester.renderObject<RenderParagraph>(subtitle).didExceedMaxLines, isFalse, reason: 'slot cut');
        // The tag went under the lines, at the start.
        expect(tester.getRect(pill).top, greaterThan(tester.getRect(subtitle).bottom - 1));
      });
    }

    testWidgets('a typical scheduled row at 360 and 1.0 in Arabic keeps its tag at the end', (tester) async {
      await _small(tester, scale: 1);
      await startHome(
        tester,
        _teacher([
          homeClassJson('c1', 'حلقة عمر بن الخطاب', today: [_maghrib()], next: _maghrib()),
        ]),
      );
      await tester.scrollUntilVisible(_row('c1'), 200);
      final pill = find.descendant(of: _row('c1'), matching: find.text('لم تُسجَّل اليوم'));
      final title = find.descendant(of: _row('c1'), matching: find.text('حلقة عمر بن الخطاب'));
      final subtitle = find.descendant(of: _row('c1'), matching: find.textContaining('إلى العشاء'));
      expect(pill, findsOneWidget);
      expect(tester.renderObject<RenderParagraph>(subtitle).didExceedMaxLines, isFalse, reason: 'slot cut');
      // Beside the lines, at the end (left in RTL), not under them.
      expect(tester.getRect(pill).right, lessThan(tester.getRect(title).left));
      expect(tester.getRect(pill).right, lessThan(tester.getRect(subtitle).left));
      expect(tester.getRect(pill).top, lessThan(tester.getRect(subtitle).bottom));
    });

    testWidgets('a short row keeps its tag at the end', (tester) async {
      await _small(tester, scale: 1);
      await startHome(tester, _teacher([homeClassJson('c1', 'حلقة أ', lastSessionDate: null)]));
      final pill = find.descendant(of: _row('c1'), matching: find.text('لا حصص بعد'));
      final title = find.descendant(of: _row('c1'), matching: find.text('حلقة أ'));
      expect(tester.getRect(pill).right, lessThan(tester.getRect(title).left));
      expect(tester.getRect(pill).center.dy, moreOrLessEquals(tester.getRect(_row('c1')).center.dy, epsilon: 2));
    });
  });

  group('KPI', () {
    testWidgets('recorded out of expected today', (tester) async {
      await startHome(tester, _teacher([homeClassJson('c1', 'أ'), homeClassJson('c2', 'ب')], expected: 2, recorded: 1));
      expect(find.text('1 من 2'), findsOneWidget);
    });

    testWidgets('expected comes from the server, not the class count', (tester) async {
      await startHome(
        tester,
        _teacher([homeClassJson('c1', 'أ'), homeClassJson('c2', 'ب'), homeClassJson('c3', 'ج')], expected: 1, recorded: 1),
      );
      expect(find.text('1 من 1'), findsOneWidget);
    });

    testWidgets('none expected: «لا حلقات اليوم», readable at 360 and 1.3', (tester) async {
      await _small(tester, scale: 1.3);
      await startHome(tester, _teacher([homeClassJson('c1', 'أ')], expected: 0, recorded: 0));
      expect(find.text('لا حلقات اليوم'), findsOneWidget);
      expect(find.text('0 من 0'), findsNothing);
      expect(tester.takeException(), isNull);
      final style = tester.widget<Text>(find.text('لا حلقات اليوم')).style!;
      expect(style.fontSize! * 1.3, greaterThanOrEqualTo(16));
    });

    testWidgets('none expected in English', (tester) async {
      await startHome(tester, _teacher([homeClassJson('c1', 'A')], expected: 0), locale: const Locale('en'));
      expect(find.text('No classes today'), findsOneWidget);
    });
  });

  group('parent card', () {
    FakeBackend parent(Map<String, Object?>? next) {
      final b = parentBackend([childJson('s1', 'محمد', 'الأمين')]);
      b.childCards['s1'] = {
        'hizbMemorized': 37.0,
        'hizbTotal': 60,
        'percent': 0.62,
        'lastSessionDate': '2026-12-21',
        'attendanceRate30d': 0.95,
        'nextClass': next,
      };
      return b;
    }

    Finder card() => find.byKey(const Key('childCard-s1'));

    testWidgets('a later day', (tester) async {
      await startHome(tester, parent(_maghrib('2026-12-27')), iid: null);
      expect(textIn(tester, card()), contains('الحلقة القادمة: الأحد بعد المغرب (17:39) إلى العشاء'));
    });

    testWidgets('today', (tester) async {
      await startHome(tester, parent(_maghrib()), iid: null);
      expect(textIn(tester, card()), contains('الحلقة القادمة: اليوم بعد المغرب (17:39) إلى العشاء'));
    });

    testWidgets('no nextClass, no line', (tester) async {
      await startHome(tester, parent(null), iid: null);
      expect(textIn(tester, card()), isNot(contains('الحلقة القادمة')));
    });

    testWidgets('English', (tester) async {
      await startHome(tester, parent(_maghrib('2026-12-27')), iid: null, locale: const Locale('en'));
      expect(textIn(tester, card()), contains('Next class: Sunday after Maghrib (17:39) to Isha'));
    });

    testWidgets('360 dp and 1.3 scale without overflow', (tester) async {
      await _small(tester, scale: 1.3);
      await startHome(tester, parent(_maghrib('2026-12-27')), iid: null);
      expect(textIn(tester, card()), contains('الحلقة القادمة'));
      expect(tester.takeException(), isNull);
    });
  });
}
