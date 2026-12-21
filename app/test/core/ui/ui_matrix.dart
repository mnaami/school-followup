import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/theme.dart';
import 'package:school_followup/core/ui/theme_chrome.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/l10n/app_localizations.dart';

/// One corner of the looks a shared component must survive.
typedef Look = ({String name, AppPalette palette, Brightness brightness, Locale locale});

/// Night and day, right to left and left to right.
final looks = <Look>[
  for (final (theme, palette, brightness) in [
    ('night', AppPalette.night, Brightness.dark),
    ('day', AppPalette.day, Brightness.light),
  ])
    for (final language in ['ar', 'en'])
      (name: '$theme $language', palette: palette, brightness: brightness, locale: Locale(language)),
];

extension LookSide on Look {
  bool get rtl => locale.languageCode == 'ar';

  /// [ar] or [en], by the look's language.
  String text(String ar, String en) => rtl ? ar : en;
}

/// A phone of 360 dp whose user asked for text 1.3 times as large.
void smallPhone(WidgetTester tester, {double textScale = 1.3, Size size = const Size(360, 740), double inset = 0}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.padding = FakeViewPadding(top: inset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The app around [home] in [look], as in `app.dart`.
Widget lookHost(Look look, Widget home) => MaterialApp(
  debugShowCheckedModeBanner: false,
  locale: look.locale,
  theme: buildTheme(look.palette, look.brightness),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  builder: (_, child) => ThemeChrome(child: child!),
  home: home,
);
