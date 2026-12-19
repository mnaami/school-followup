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
  Future<void> extendsBySmallUnit(WidgetTester tester, Riwaya riwaya, DivisionKind kind) async {
    final q = loadStructure(riwaya);
    final d = q.divisions(kind);
    const i = 100;
    final result = await _open(tester, q: q, unit: TrackingUnit.small, from: d[i].startIdx, to: d[i].endIdx);

    final label = RangeFormatter.format(q, TrackingUnit.small, d[i].startIdx, d[i].endIdx);
    expect(find.text(label), findsOneWidget);

    await tester.tap(find.byKey(const Key('end-plus')));
    await tester.pumpAndSettle();
    expect(find.text(RangeFormatter.format(q, TrackingUnit.small, d[i].startIdx, d[i + 1].endIdx)), findsOneWidget);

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
}
