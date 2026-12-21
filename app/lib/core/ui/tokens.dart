import 'package:flutter/material.dart';

export 'palette.dart';

abstract final class AppSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class AppRadius {
  /// Cards, rows, grouped lists, inputs.
  static const card = 12.0;

  /// Lower corners of the home header.
  static const header = 20.0;

  /// Status tags.
  static const tag = 6.0;

  /// Buttons, discs, chips.
  static const round = 999.0;

  /// Small tiles: hizb map cells.
  static const tile = 8.0;

  /// Legend swatches.
  static const swatch = 4.0;

  static const cardAll = BorderRadius.all(Radius.circular(card));
  static const tagAll = BorderRadius.all(Radius.circular(tag));
  static const roundAll = BorderRadius.all(Radius.circular(round));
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
  static const progressBar = 6.0;
  static const bottomBar = 72.0;

  /// Small icons inside avatars and chips.
  static const iconSm = 20.0;

  /// The icon on a topic disc.
  static const iconDisc = 22.0;

  /// The person's pill on the home header, before text scaling.
  static const headerPill = 56.0;

  /// The bar a large title shrinks into.
  static const titleBar = 56.0;

  /// A list row of a title and a second line, as skeletons show it.
  static const listRow = 77.0;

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
///
/// The first ones are the styles of `docs/design/night-day/tokens.json` (a test
/// compares them); the rest go as the screens move over to these.
abstract final class AppType {
  /// The one number of a home header.
  static const figure = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 44,
    height: 52 / 44,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
  );

  /// The large title that shrinks into the bar on scroll.
  static const screenTitle = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 30,
    height: 40 / 30,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w600,
  );
  static const barTitle = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 18,
    height: 26 / 18,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w600,
  );
  static const rowTitle = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 16,
    height: 24 / 16,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
  );
  static const rowText = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 14,
    height: 21 / 14,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
  );

  /// Buttons and chips.
  static const label = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 14,
    height: 20 / 14,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w600,
  );

  /// Bottom bar.
  static const tab = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 12,
    height: 16 / 12,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
  );

  /// Tags, and the small lines of the home header.
  static const small = TextStyle(
    fontFamily: uiFontFamily,
    fontSize: 13,
    height: 20 / 13,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
  );

  /// A surah name or range in a row (merged over `quranTextStyle`). No font: it
  /// keeps that one's.
  static const range = TextStyle(
    fontSize: 16,
    height: 30 / 16,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
  );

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
