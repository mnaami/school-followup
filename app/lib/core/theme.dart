import 'package:flutter/material.dart';

const String uiFontFamily = 'IBMPlexSansArabic';
const String quranFontFamily = 'AmiriQuran';
const Color seedColor = Color(0xFF2E7D32);

/// Material 3, calm green, IBM Plex Sans Arabic for the UI.
ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
    fontFamily: uiFontFamily,
    visualDensity: VisualDensity.standard,
  );
}

/// Style for surah names and Quranic text (Amiri Quran).
TextStyle quranTextStyle(BuildContext context, {double fontSize = 22, Color? color}) {
  return TextStyle(
    fontFamily: quranFontFamily,
    fontSize: fontSize,
    height: 1.8,
    color: color ?? Theme.of(context).colorScheme.onSurface,
  );
}
