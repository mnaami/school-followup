import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Colors of the design system. Body text on its background is >= 4.5:1.
abstract final class AppColors {
  /// Brand teal: logo, splash, icon background, progress fills. White on it is
  /// only 3.7:1, so never put small text on it.
  static const accent = Color(0xFF0D9488);

  /// Buttons, links, the selected tab, the highlighted KPI (white on it 5.5:1).
  static const primary = Color(0xFF0F766E);
  static const primarySoft = Color(0xFFCCFBF1);
  static const onPrimarySoft = Color(0xFF115E59);

  static const gold = Color(0xFFF59E0B);
  static const goldOnTeal = Color(0xFFFCD34D);

  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF1F5F9);

  static const border = Color(0xFFE2E8F0);
  static const borderStrong = Color(0xFFCBD5E1);

  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF475569);

  /// On `surface` only.
  static const textMuted = Color(0xFF64748B);

  static const ok = Color(0xFF166534);
  static const okSoft = Color(0xFFDCFCE7);

  static const warn = Color(0xFF92400E);
  static const warnSoft = Color(0xFFFEF3C7);

  /// Icons and bars, not small text.
  static const warnStrong = Color(0xFFB45309);

  static const bad = Color(0xFFB91C1C);
  static const badSoft = Color(0xFFFEE2E2);
}

abstract final class AppSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class AppRadius {
  static const card = 16.0;
  static const row = 14.0;
  static const input = 12.0;
  static const pill = 999.0;

  /// Small tiles: hizb map cells.
  static const tile = 8.0;

  /// Legend swatches.
  static const swatch = 4.0;

  static const cardAll = BorderRadius.all(Radius.circular(card));
  static const rowAll = BorderRadius.all(Radius.circular(row));
  static const inputAll = BorderRadius.all(Radius.circular(input));
  static const pillAll = BorderRadius.all(Radius.circular(pill));
  static const tileAll = BorderRadius.all(Radius.circular(tile));
  static const swatchAll = BorderRadius.all(Radius.circular(swatch));
}

abstract final class AppElevation {
  /// Cards use a 1 px border instead of a shadow.
  static const flat = 0.0;

  /// FAB, sticky action bar.
  static const raised = 2.0;

  /// Dialogs, sheets.
  static const overlay = 6.0;
}

abstract final class AppSize {
  static const minTouch = 48.0;
  static const avatar = 40.0;
  static const progressBar = 8.0;
  static const bottomBar = 72.0;

  /// Small icons inside avatars and chips.
  static const iconSm = 20.0;

  /// The logo beside a screen header.
  static const headerLogo = 40.0;

  /// Space under a scrolling list so its last row clears an extended FAB.
  static const fabClearance = 96.0;

  /// A color square in a chart legend.
  static const swatch = 16.0;

  /// Room for an inline error with its retry button inside a scrolling page.
  static const errorBlock = 160.0;

  /// The widest a form or settings column grows on a wide screen.
  static const contentMaxWidth = 480.0;

  /// The widest a home or list page grows on a wide screen (`PageWidth`).
  static const pageMaxWidth = 720.0;

  /// The widest the sign-in card grows: narrower than a form page.
  static const authCardMaxWidth = 420.0;

  /// The width of a dialog holding a list (e.g. a class's teachers).
  static const dialogMaxWidth = 360.0;

  /// The label column beside a stepper row (the range picker's start/end).
  static const stepperLabel = 72.0;

  /// The day column of a weekly schedule («Wednesday»), before text scaling.
  static const weekdayLabel = 84.0;

  /// The icon above an empty or error state's title.
  static const stateIcon = 48.0;

  /// A rating chip: its side padding, outline and the check of the chosen one.
  static const chipPadding = 14.0;
  static const chipBorder = 2.0;
  static const chipCheck = 18.0;
}

/// The bundled UI font (IBM Plex Sans Arabic).
const String uiFontFamily = 'IBMPlexSansArabic';

/// Text styles without a color: the theme colors them. Weights: w400/w600.
/// Each names the font: buttons, chips and the app bar replace the inherited
/// style, and on the web text without a bundled font shows as boxes until the
/// browser has downloaded one.
abstract final class AppType {
  static const kpiValue = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.1,
  );
  static const titleLarge = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );
  static const titleMedium = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  static const bodyLarge = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );
  static const bodyMedium = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );
  static const bodySmall = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
  );
  static const labelLarge = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );
  static const labelMedium = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
  );

  /// A short Quran range in a compact stat (merged over `quranTextStyle`):
  /// smaller and tighter than running Quran text. No font: it keeps that one's.
  static const quranLabel = TextStyle(fontSize: 15, height: 1.3);
}

/// WCAG contrast ratio between two colors. Used by the contrast test only.
double contrastRatio(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

double _luminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}
