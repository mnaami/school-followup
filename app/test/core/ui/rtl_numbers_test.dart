import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/theme.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/core/ui/kpi_card.dart';
import 'package:school_followup/l10n/app_localizations.dart';

final l = lookupAppLocalizations(const Locale('ar'));

Widget _host(Widget child) => MaterialApp(
  locale: const Locale('ar'),
  theme: buildTheme(AppPalette.day, Brightness.light),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('countOfReadsDoneThenTotalInRtl', (t) async {
    final text = l.countOf(1, 3);
    await t.pumpWidget(_host(KpiFigure(label: 'x', value: text)));
    expect(text, '1 من 3');
    final p = t.renderObject<RenderParagraph>(find.text(text));
    final one = p
        .getBoxesForSelection(const TextSelection(baseOffset: 0, extentOffset: 1))
        .single;
    final three = p
        .getBoxesForSelection(
          TextSelection(baseOffset: text.length - 1, extentOffset: text.length),
        )
        .single;
    expect(one.left, greaterThan(three.left)); // "1" is read first, on the right
  });

  testWidgets('hizbOfTotalReadsCountFirst', (t) async {
    final text = l.hizbOfTotal('37', 60);
    await t.pumpWidget(_host(Text(text)));
    final p = t.renderObject<RenderParagraph>(find.text(text));
    final a = text.indexOf('37');
    final b = text.indexOf('60');
    final first = p
        .getBoxesForSelection(TextSelection(baseOffset: a, extentOffset: a + 2))
        .single;
    final total = p
        .getBoxesForSelection(TextSelection(baseOffset: b, extentOffset: b + 2))
        .single;
    expect(first.left, greaterThan(total.left));
  });

  test('arbHasNoSlashFractions', () {
    final arb = File('lib/l10n/app_ar.arb').readAsStringSync();
    expect(RegExp(r'\}\s*/\s*\{').hasMatch(arb), isFalse);
  });
}
