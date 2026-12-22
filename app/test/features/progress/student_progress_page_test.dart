import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:school_followup/core/time/institution_today.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/features/progress/presentation/hizb_map.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';

final _orange = AppPalette.day.warnStrong;

Map<String, Object?> _progress({List<Map<String, Object?>>? needsRevision}) => {
  'riwaya': 'WARSH',
  'direction': 'BACKWARD',
  'trackingUnit': 'SURAH',
  'percent': 0.0188,
  'targetPercent': 0.5,
  'reached': {'fromIdx': 10, 'toIdx': 20, 'label': 'سورة الناس'},
  'nextNew': {'fromIdx': 21, 'toIdx': 30, 'label': 'سورة الفلق'},
  'needsRevision':
      needsRevision ??
      [
        {
          'fromIdx': 6,
          'toIdx': 9,
          'label': 'سورة المسد',
          'since': '2026-10-01',
          'weak': false,
        },
        {
          'fromIdx': 1,
          'toIdx': 5,
          'label': 'سورة الإخلاص',
          'since': '2026-11-01',
          'weak': true,
        },
      ],
  'hizbs': [
    for (var n = 1; n <= 60; n++)
      {
        'number': n,
        'memorizedFraction': n == 1 || n == 4 ? 1.0 : (n == 2 ? 0.5 : 0.0),
        'needsRevision': n == 4 || n == 3,
      },
  ],
  'memorized': <Object?>[],
};

Future<FakeBackend> _open(
  WidgetTester tester, {
  Map<String, Object?>? progress,
  Map<String, Object?>? history,
  List<Override> overrides = const [],
  bool night = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 3200);
  addTearDown(tester.view.reset);
  final backend = FakeBackend()
    ..progress = progress ?? _progress()
    ..history = history ?? {'entries': <Object?>[], 'attendance': <Object?>[]};
  await startApp(
    tester,
    '/i/i1/students/s1',
    backend: backend,
    refreshToken: 'r1',
    overrides: overrides,
    prefs: {if (night) 'app_theme': 'night'},
  );
  return backend;
}

BoxDecoration _deco(WidgetTester tester, int n) =>
    tester.widget<Container>(find.byKey(Key('hizb-$n'))).decoration!
        as BoxDecoration;

void main() {
  testWidgets('showsPercentWithOneDecimal', (tester) async {
    await _open(tester);
    expect(find.text('يوسف بن علي'), findsOneWidget);
    expect(find.text('1.9٪'), findsOneWidget);
    expect(find.text('50.0٪'), findsOneWidget);
    expect(find.text('سورة الناس'), findsOneWidget);
    expect(find.text('سورة الفلق'), findsOneWidget);
  });

  testWidgets('targetPercent is hidden when absent', (tester) async {
    await _open(tester, progress: {..._progress(), 'targetPercent': null});
    expect(find.byKey(const Key('targetBar')), findsNothing);
    expect(find.byKey(const Key('percentBar')), findsOneWidget);
  });

  testWidgets('hizbMapHas60CellsColouredByStatus', (tester) async {
    await _open(tester);
    for (var n = 1; n <= 60; n++) {
      expect(find.byKey(Key('hizb-$n')), findsOneWidget, reason: 'hizb $n');
    }
    final scheme = Theme.of(
      tester.element(find.byKey(const Key('hizb-1'))),
    ).colorScheme;
    final full = _deco(tester, 1);
    final partial = _deco(tester, 2);
    final none = _deco(tester, 5);
    expect(full.color, scheme.primary);
    expect(partial.color, isNot(scheme.primary));
    expect(partial.color, isNot(none.color));
    expect(none.border, isNull);
    // needs revision: orange 2dp outline on top of the fill colour
    final revFull = _deco(tester, 4);
    expect(revFull.color, scheme.primary);
    expect((revFull.border! as Border).top.color, _orange);
    expect((revFull.border! as Border).top.width, 2);
    expect((_deco(tester, 3).border! as Border).top.color, _orange);
    // hizb 1 is at the start (right in RTL)
    expect(
      tester.getTopRight(find.byKey(const Key('hizb-1'))).dx,
      greaterThan(tester.getTopRight(find.byKey(const Key('hizb-2'))).dx),
    );
    expect(
      tester.getSize(find.byKey(const Key('hizb-1'))).shortestSide,
      greaterThanOrEqualTo(40),
    );
    // tap → info
    await tester.tap(find.byKey(const Key('hizb-2')));
    await tester.pumpAndSettle();
    expect(find.text('الحزب 2 — نسبة الحفظ 50.0٪'), findsOneWidget);
  });

  testWidgets('revisions keep the server order within weak and non-weak', (
    tester,
  ) async {
    Map<String, Object?> r(int i, bool weak) => {
      'fromIdx': i,
      'toIdx': i,
      'label': 'مقطع$i',
      'since': '2026-11-01',
      'weak': weak,
    };
    await _open(
      tester,
      progress: _progress(
        needsRevision: [for (var i = 1; i <= 30; i++) r(i, i % 3 == 0)],
      ),
    );
    final order = [3, 6, 9, 12, 15, 18, 21, 24, 27, 30, 1, 2, 4, 5, 7, 8];
    final ys = [
      for (final i in order) tester.getTopLeft(find.text('مقطع$i')).dy,
    ];
    expect(ys, orderedEquals([...ys]..sort()));
  });

  testWidgets('revisionListWeakFirst', (tester) async {
    await _open(tester);
    final weak = tester.getTopLeft(find.text('سورة الإخلاص')).dy;
    final other = tester.getTopLeft(find.text('سورة المسد')).dy;
    expect(weak, lessThan(other));
    expect(find.text('ضعيف'), findsOneWidget);
    expect(find.text('منذ 2026-11-01'), findsOneWidget);
  });

  testWidgets(
    'history merges entries and attendance, newest first, private note is staff-only',
    (tester) async {
      await _open(
        tester,
        history: {
          'entries': [
            {
              'id': 'e1',
              'kind': 'NEW',
              'fromIdx': 1,
              'toIdx': 2,
              'label': 'سورة الناس',
              'date': '2026-12-10',
              'ratingLevelId': 'L1',
              'ratingLabel': 'ممتاز',
              'mistakesNote': 'خطأ في الآية',
              'privateNote': 'سرّي',
            },
            {
              'id': 'e2',
              'kind': 'BASELINE',
              'fromIdx': 3,
              'toIdx': 4,
              'label': 'سورة الفلق',
              'date': '2026-11-01',
            },
          ],
          'attendance': [
            {
              'sessionId': 'x',
              'date': '2026-12-15',
              'classId': 'c1',
              'subjectId': 's',
              'attendance': 'ABSENT',
              'teacherNote': 'مريض',
            },
          ],
        },
      );
      expect(find.text('حفظ جديد'), findsOneWidget);
      expect(find.text('نقطة البداية'), findsOneWidget);
      expect(find.text('غائب'), findsOneWidget);
      expect(find.text('ممتاز'), findsOneWidget);
      expect(find.byKey(const Key('staffOnly-e1')), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(find.text('ملاحظة خاصة: سرّي'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('غائب')).dy,
        lessThan(tester.getTopLeft(find.text('حفظ جديد')).dy),
      );
      expect(
        tester.getTopLeft(find.text('حفظ جديد')).dy,
        lessThan(tester.getTopLeft(find.text('نقطة البداية')).dy),
      );
    },
  );

  testWidgets('history shows 100 items then more on demand', (tester) async {
    await _open(
      tester,
      history: {
        'entries': [
          for (var i = 0; i < 130; i++)
            {
              'id': 'e$i',
              'kind': 'REVISION',
              'fromIdx': 1,
              'toIdx': 2,
              'label': 'ق$i',
              'date': '2026-01-01',
            },
        ],
        'attendance': <Object?>[],
      },
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('historyMore')),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    // Clear of the pinned title bar.
    await Scrollable.ensureVisible(tester.element(find.byKey(const Key('historyMore'))), alignment: 0.5);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('historyItem-e99')), findsOneWidget);
    expect(find.byKey(const Key('historyItem-e100')), findsNothing);
    await tester.tap(find.byKey(const Key('historyMore')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('historyItem-e129')), findsOneWidget);
    expect(find.byKey(const Key('historyMore')), findsNothing);
  });

  testWidgets('pull to refresh reloads the progress', (tester) async {
    final backend = await _open(tester);
    expect(find.text('1.9٪'), findsOneWidget);
    backend.progress = {..._progress(), 'percent': 0.25};
    // The page is 3200 high: the pull has to be a sixth of it.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 800));
    await tester.pumpAndSettle();
    expect(find.text('25.0٪'), findsOneWidget);
    expect(find.text('1.9٪'), findsNothing);
  });

  testWidgets('a failed load shows retry', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 3200);
    addTearDown(tester.view.reset);
    final backend = FakeBackend(); // no progress → 404
    await startApp(
      tester,
      '/i/i1/students/s1',
      backend: backend,
      refreshToken: 'r1',
    );
    expect(find.byKey(const Key('loadError')), findsOneWidget);
    backend.progress = _progress();
    await tester.tap(find.byKey(const Key('retry')));
    await tester.pumpAndSettle();
    expect(find.text('1.9٪'), findsOneWidget);
  });

  testWidgets('bigHizbNumber', (tester) async {
    await _open(tester, progress: {..._progress(), 'percent': 0.6167});
    expect(find.text('الحفظ الكلي'), findsOneWidget);
    expect(find.text('37 من 60 حزبًا'), findsOneWidget);
  });

  testWidgets('mapLegendColorsFromTokens', (tester) async {
    await _open(tester);
    BoxDecoration swatch(String key) =>
        tester.widget<Container>(find.byKey(Key(key))).decoration!
            as BoxDecoration;
    // The legend is drawn like the cells it explains.
    expect(find.text('محفوظ'), findsOneWidget);
    expect(find.text('محفوظ جزئيًا'), findsOneWidget);
    expect(find.text('يحتاج مراجعة'), findsOneWidget);
    expect(find.text('لم يُحفظ'), findsOneWidget);
    expect(swatch('legend-memorized').color, _deco(tester, 1).color);
    expect(swatch('legend-partial').color, _deco(tester, 2).color);
    expect(swatch('legend-none').color, AppPalette.day.cardSoft);
    expect(swatch('legend-none').color, _deco(tester, 5).color);
    final revision = swatch('legend-revision');
    expect(revision.color, AppPalette.day.cardSoft);
    expect((revision.border! as Border).top.color, AppPalette.day.warnStrong);
    expect((revision.border! as Border).top.width, 2);
  });

  testWidgets('the legend matches the cells at night', (tester) async {
    await _open(tester, night: true);
    const p = AppPalette.night;
    BoxDecoration swatch(String key) =>
        tester.widget<Container>(find.byKey(Key(key))).decoration! as BoxDecoration;
    expect(_deco(tester, 1).color, p.accent);
    expect(swatch('legend-memorized').color, _deco(tester, 1).color);
    expect(swatch('legend-partial').color, _deco(tester, 2).color);
    expect(swatch('legend-none').color, p.cardSoft);
    expect(swatch('legend-none').color, _deco(tester, 5).color);
    final revision = swatch('legend-revision');
    expect(revision.color, p.cardSoft);
    expect((revision.border! as Border).top.color, p.warnStrong);
    expect((revision.border! as Border).top.color, (_deco(tester, 4).border! as Border).top.color);
    expect((revision.border! as Border).top.width, 2);
    Finder mark(String of) => find.descendant(of: find.byKey(Key(of)), matching: find.byIcon(hizbRevisionIcon));
    expect(mark('legend-revision'), findsOneWidget);
    expect(mark('hizbCell-4'), findsOneWidget);
  });

  testWidgets('a hizb needing revision carries a mark besides its color, as its legend does', (tester) async {
    await _open(tester);
    Finder mark(String of) => find.descendant(of: find.byKey(Key(of)), matching: find.byIcon(hizbRevisionIcon));
    // hizb 4 is fully memorized and needs revision: the fill alone is the
    // same as a memorized one.
    expect(_deco(tester, 4).color, _deco(tester, 1).color);
    expect(mark('hizbCell-4'), findsOneWidget);
    expect(mark('hizbCell-3'), findsOneWidget);
    expect(mark('hizbCell-1'), findsNothing);
    expect(mark('hizbCell-2'), findsNothing);
    expect(mark('legend-revision'), findsOneWidget);
    for (final key in ['legend-memorized', 'legend-partial', 'legend-none']) {
      expect(mark(key), findsNothing, reason: key);
    }
    // The mark reads on the fill it sits on.
    final p = AppPalette.day;
    final icon = tester.widget<Icon>(mark('hizbCell-4'));
    expect(contrastRatio(icon.color!, p.accent), greaterThanOrEqualTo(3));
  });

  testWidgets('surahLabelsUseQuranFont', (tester) async {
    await _open(
      tester,
      history: {
        'entries': [
          {
            'id': 'e1',
            'kind': 'NEW',
            'fromIdx': 1,
            'toIdx': 2,
            'label': 'سورة يس',
            'date': '2026-12-10',
            'ratingLevelId': 'L1',
            'ratingLabel': 'ممتاز',
          },
        ],
        'attendance': <Object?>[],
      },
    );
    expect(find.text('آخر الحصص'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('سورة يس')).style?.fontFamily,
      'AmiriQuran',
    );
    final pill = find
        .ancestor(of: find.text('ممتاز'), matching: find.byType(DecoratedBox))
        .first;
    final shape =
        (tester.widget<DecoratedBox>(pill).decoration as ShapeDecoration).shape;
    expect(shape, isA<StadiumBorder>(), reason: 'StatusPill-shaped');
  });

  testWidgets('history day headers are relative: today, yesterday, weekday, date', (tester) async {
    Map<String, Object?> entry(String id, String date) =>
        {'id': id, 'kind': 'NEW', 'fromIdx': 1, 'toIdx': 2, 'label': 'سورة $id', 'date': date};
    await _open(
      tester,
      // Saturday 2026-12-19, 11:00 in Algiers.
      overrides: [clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 19, 10))],
      history: {
        'entries': [
          entry('a', '2026-12-19'),
          entry('b', '2026-12-18'),
          entry('c', '2026-12-16'),
          entry('d', '2026-11-01'),
        ],
        'attendance': <Object?>[],
      },
    );
    expect(find.text('اليوم'), findsOneWidget);
    expect(find.text('أمس'), findsOneWidget);
    expect(find.text('الأربعاء'), findsOneWidget);
    expect(find.text('2026-11-01'), findsOneWidget);
    expect(find.text('2026-12-19'), findsNothing);
  });
}
