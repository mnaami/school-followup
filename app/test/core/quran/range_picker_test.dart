import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/quran/quran_structure.dart';
import 'package:school_followup/core/quran/range_formatter.dart';
import 'package:school_followup/core/quran/range_picker.dart';
import 'package:school_followup/l10n/app_localizations.dart';

import 'structure_fixtures.dart';

Future<ValueNotifier<(int, int)?>> _open(
  WidgetTester tester, {
  required QuranStructure q,
  required TrackingUnit unit,
  required int from,
  required int to,
}) async {
  final result = ValueNotifier<(int, int)?>(null);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            key: const Key('open'),
            onPressed: () async =>
                result.value = await showRangePicker(context, q: q, unit: unit, from: from, to: to),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open')));
  await tester.pumpAndSettle();
  return result;
}

Future<void> _confirm(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('range-confirm')));
  await tester.pumpAndSettle();
}

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  Future<void> extendsBySmallUnit(WidgetTester tester, Riwaya riwaya, DivisionKind kind) async {
    final q = loadStructure(riwaya);
    final d = q.divisions(kind);
    const i = 100;
    final result = await _open(tester, q: q, unit: TrackingUnit.small, from: d[i].startIdx, to: d[i].endIdx);

    final label = RangeFormatter.format(q, TrackingUnit.small, d[i].startIdx, d[i].endIdx, ar);
    expect(find.text(label), findsOneWidget);

    await tester.tap(find.byKey(const Key('end-plus')));
    await tester.pumpAndSettle();
    expect(find.text(RangeFormatter.format(q, TrackingUnit.small, d[i].startIdx, d[i + 1].endIdx, ar)), findsOneWidget);

    await tester.tap(find.byKey(const Key('start-minus')));
    await tester.pumpAndSettle();
    await _confirm(tester);
    expect(result.value, (d[i - 1].startIdx, d[i + 1].endIdx));
  }

  testWidgets('stepperExtendsByThumnForWarsh', (tester) => extendsBySmallUnit(tester, Riwaya.warsh, DivisionKind.thumn));

  testWidgets('stepperExtendsByRubForHafs', (tester) => extendsBySmallUnit(tester, Riwaya.hafs, DivisionKind.rub));

  testWidgets('cannotExtendPastLastAyah', (tester) async {
    final q = loadStructure(Riwaya.warsh);
    final last = q.divisions(DivisionKind.thumn).last;
    await _open(tester, q: q, unit: TrackingUnit.small, from: last.startIdx, to: q.ayahCount);
    final plus = tester.widget<IconButton>(find.byKey(const Key('end-plus')));
    expect(plus.onPressed, isNull);
    // The start cannot cross the end either: one unit left, so "+" on start is disabled.
    expect(tester.widget<IconButton>(find.byKey(const Key('start-plus'))).onPressed, isNull);
    expect(tester.widget<IconButton>(find.byKey(const Key('end-minus'))).onPressed, isNull);
  });

  testWidgets('cancel returns null and steppers are at least 48dp', (tester) async {
    final q = loadStructure(Riwaya.hafs);
    final result = await _open(tester, q: q, unit: TrackingUnit.hizb, from: 1, to: q.divisions(DivisionKind.hizb)[0].endIdx);
    for (final k in ['start-minus', 'start-plus', 'end-minus', 'end-plus']) {
      final size = tester.getSize(find.byKey(Key(k)));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    await tester.tap(find.byKey(const Key('range-cancel')));
    await tester.pumpAndSettle();
    expect(result.value, isNull);
  });

  testWidgets('custom tab picks surah and ayah', (tester) async {
    final q = loadStructure(Riwaya.warsh);
    final result = await _open(tester, q: q, unit: TrackingUnit.surah, from: 1, to: 7);
    await tester.tap(find.byKey(const Key('tab-custom')));
    await tester.pumpAndSettle();
    // End ayah field: set to 3 (Al-Fatiha 1..3).
    await tester.enterText(find.byKey(const Key('end-ayah')), '3');
    await tester.pumpAndSettle();
    await _confirm(tester);
    expect(result.value, (1, 3));
  });

  bool enabled(WidgetTester t, String k) => t.widget<IconButton>(find.byKey(Key(k))).onPressed != null;

  testWidgets('mid-unit range snaps to its own unit start and end first', (tester) async {
    final q = loadStructure(Riwaya.warsh);
    final d = q.divisions(DivisionKind.thumn);
    const i = 100;
    final from = d[i].startIdx + 1;
    final to = d[i + 1].endIdx - 1;
    final result = await _open(tester, q: q, unit: TrackingUnit.small, from: from, to: to);
    await tester.tap(find.byKey(const Key('start-minus')));
    await tester.tap(find.byKey(const Key('end-plus')));
    await tester.pumpAndSettle();
    await _confirm(tester);
    expect(result.value, (d[i].startIdx, d[i + 1].endIdx));
  });

  testWidgets('start plus and end minus shrink by one unit; start plus is guarded', (tester) async {
    final q = loadStructure(Riwaya.hafs);
    final d = q.divisions(DivisionKind.rub);
    const i = 50;
    final result = await _open(tester, q: q, unit: TrackingUnit.small, from: d[i].startIdx, to: d[i + 2].endIdx);
    await tester.tap(find.byKey(const Key('start-plus')));
    await tester.tap(find.byKey(const Key('end-minus')));
    await tester.pumpAndSettle();
    // Now exactly one rub (i+1): neither can shrink further.
    expect(enabled(tester, 'start-plus'), isFalse);
    expect(enabled(tester, 'end-minus'), isFalse);
    await _confirm(tester);
    expect(result.value, (d[i + 1].startIdx, d[i + 1].endIdx));
  });

  testWidgets('start minus is disabled at ayah 1', (tester) async {
    final q = loadStructure(Riwaya.warsh);
    await _open(tester, q: q, unit: TrackingUnit.small, from: 1, to: q.divisions(DivisionKind.thumn)[0].endIdx);
    expect(enabled(tester, 'start-minus'), isFalse);
    expect(enabled(tester, 'end-plus'), isTrue);
  });

  for (final (unit, kind) in [(TrackingUnit.juz, DivisionKind.juz), (TrackingUnit.hizb, DivisionKind.hizb)]) {
    testWidgets('${unit.name} stepping moves by one ${kind.name}', (tester) async {
      final q = loadStructure(Riwaya.hafs);
      final d = q.divisions(kind);
      final result = await _open(tester, q: q, unit: unit, from: d[3].startIdx, to: d[3].endIdx);
      await tester.tap(find.byKey(const Key('start-minus')));
      await tester.tap(find.byKey(const Key('end-plus')));
      await tester.pumpAndSettle();
      await _confirm(tester);
      expect(result.value, (d[2].startIdx, d[4].endIdx));
    });
  }

  testWidgets('surah stepping moves by one surah', (tester) async {
    final q = loadStructure(Riwaya.warsh);
    final s = q.surahs;
    final result = await _open(tester, q: q, unit: TrackingUnit.surah, from: s[66].firstIdx, to: s[66].lastIdx);
    await tester.tap(find.byKey(const Key('start-minus')));
    await tester.tap(find.byKey(const Key('end-plus')));
    await tester.pumpAndSettle();
    await _confirm(tester);
    expect(result.value, (s[65].firstIdx, s[67].lastIdx));
  });

  testWidgets('an invalid ayah can be corrected and then confirmed', (tester) async {
    final q = loadStructure(Riwaya.warsh);
    final result = await _open(tester, q: q, unit: TrackingUnit.surah, from: 1, to: 7);
    await tester.tap(find.byKey(const Key('tab-custom')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('end-ayah')), '300');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.byKey(const Key('range-confirm'))).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('end-ayah')), '');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('end-ayah')), '3');
    await tester.pumpAndSettle();
    await _confirm(tester);
    expect(result.value, (1, 3));
  });
}
