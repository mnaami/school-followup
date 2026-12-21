import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ui/tokens.dart';

export 'ui/tokens.dart' show uiFontFamily;

const String quranFontFamily = 'AmiriQuran';

/// The Android status and navigation bars (the iOS status bar too) for a page
/// on [p]'s ground: transparent, so the page shows behind them, with icons that
/// read on it. The one place that decides it: `AppBarTheme` and the
/// `ThemeChrome` around the app both use it.
SystemUiOverlayStyle systemOverlayStyleOf(AppPalette p) {
  final icons = p.isNight ? Brightness.light : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: icons,
    // iOS names the brightness of the page, not of the icons.
    statusBarBrightness: p.isNight ? Brightness.dark : Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: icons,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarContrastEnforced: false,
  );
}

/// Material 3 themed from the palette [p], IBM Plex Sans Arabic for the UI.
ThemeData buildTheme(AppPalette p, Brightness b) {
  final scheme = ColorScheme(
    brightness: b,
    primary: p.accent,
    onPrimary: p.onAccent,
    primaryContainer: p.accentSoft,
    onPrimaryContainer: p.onAccentSoft,
    secondary: p.accent,
    onSecondary: p.onAccent,
    secondaryContainer: p.accentSoft,
    onSecondaryContainer: p.onAccentSoft,
    tertiary: p.gold,
    tertiaryContainer: p.accentSoft,
    onTertiaryContainer: p.onAccentSoft,
    error: p.bad,
    onError: p.onAccent,
    surface: p.card,
    surfaceTint: Colors.transparent,
    surfaceContainerLowest: p.card,
    surfaceContainerLow: p.page,
    surfaceContainer: p.menu,
    surfaceContainerHigh: p.cardSoft,
    surfaceContainerHighest: p.cardSoft,
    onSurface: p.ink,
    onSurfaceVariant: p.inkSoft,
    outline: p.borderStrong,
    outlineVariant: p.line,
    inverseSurface: p.ink,
    onInverseSurface: p.card,
    inversePrimary: p.onAccent,
  );

  TextStyle t(TextStyle s, [Color? c]) => s.copyWith(color: c ?? p.ink);
  final textTheme = TextTheme(
    // Material's roles in the styles of tokens.json.
    titleLarge: t(AppType.barTitle),
    // Dropdowns show their value in this one: as a typed value, not bold.
    titleMedium: t(AppType.rowTitle),
    bodyLarge: t(AppType.rowTitle),
    bodyMedium: t(AppType.rowText),
    bodySmall: t(AppType.small, p.inkSoft),
    labelLarge: t(AppType.label),
    labelMedium: t(AppType.tabStrong),
  );

  OutlineInputBorder outline(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: AppRadius.cardAll,
        borderSide: BorderSide(color: color, width: width),
      );

  const filledStyle = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(64, AppSize.minTouch)),
    shape: WidgetStatePropertyAll(StadiumBorder()),
    textStyle: WidgetStatePropertyAll(AppType.label),
  );
  const minButton = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(48, AppSize.minTouch)),
    shape: WidgetStatePropertyAll(StadiumBorder()),
    textStyle: WidgetStatePropertyAll(AppType.label),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    extensions: [p],
    fontFamily: uiFontFamily,
    visualDensity: VisualDensity.standard,
    scaffoldBackgroundColor: p.page,
    canvasColor: p.dropdown,
    textTheme: textTheme,
    // As the bar of `LargeTitlePage`: page ground, accent icons.
    appBarTheme: AppBarTheme(
      backgroundColor: p.page,
      iconTheme: IconThemeData(color: p.accent),
      actionsIconTheme: IconThemeData(color: p.accent),
      surfaceTintColor: Colors.transparent,
      elevation: AppElevation.flat,
      scrolledUnderElevation: 0,
      titleTextStyle: t(AppType.barTitle),
      centerTitle: false,
      systemOverlayStyle: systemOverlayStyleOf(p),
    ),
    cardTheme: CardThemeData(
      color: p.card,
      surfaceTintColor: Colors.transparent,
      elevation: AppElevation.flat,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardAll,
        side: p.cardSide,
      ),
    ),
    listTileTheme: const ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardAll),
      minVerticalPadding: AppSpace.sm,
      contentPadding: EdgeInsets.symmetric(horizontal: AppSpace.lg),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.card,
      contentPadding: const EdgeInsets.all(AppSpace.lg),
      border: outline(p.controlLine),
      enabledBorder: outline(p.controlLine),
      focusedBorder: outline(p.accent, 2),
      errorBorder: outline(p.bad),
      focusedErrorBorder: outline(p.bad, 2),
    ),
    filledButtonTheme: const FilledButtonThemeData(style: filledStyle),
    elevatedButtonTheme: const ElevatedButtonThemeData(style: filledStyle),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: minButton.copyWith(
        side: WidgetStateProperty.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.disabled)
                ? p.ink.withValues(alpha: 0.12)
                : states.contains(WidgetState.focused)
                ? p.accent
                : p.controlLine,
          ),
        ),
      ),
    ),
    textButtonTheme: const TextButtonThemeData(style: minButton),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      labelStyle: AppType.tabStrong.copyWith(color: p.ink),
    ),
    // «‹», mirrored by direction.
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) => Icon(
        Icons.chevron_left,
        size: AppSize.backIcon,
        // As the SDK's own icon does: Android wants it beside the tooltip.
        semanticLabel: defaultTargetPlatform == TargetPlatform.android
            ? MaterialLocalizations.of(context).backButtonTooltip
            : null,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: AppSize.bottomBar,
      backgroundColor: p.card,
      surfaceTintColor: Colors.transparent,
      // The color alone marks the active tab.
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? p.accent
              : p.inkMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => AppType.tab.copyWith(
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : null,
          color: states.contains(WidgetState.selected)
              ? p.accent
              : p.inkMuted,
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: p.accent,
      foregroundColor: p.onAccent,
      elevation: AppElevation.raised,
      shape: const StadiumBorder(),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.card,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardAll),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.card,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.ink,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardAll),
    ),
    popupMenuTheme: PopupMenuThemeData(color: p.menu),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.accent,
      selectionColor: p.accent.withValues(alpha: 0.4),
      selectionHandleColor: p.accent,
    ),
    segmentedButtonTheme: const SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(48, AppSize.minTouch)),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: p.accent,
      linearTrackColor: p.cardSoft,
    ),
    dividerTheme: DividerThemeData(color: p.line),
  );
}

/// The font of surah names and range labels: Amiri Quran in Arabic, the UI font
/// for the Latin names of any other language.
String labelFontFamily(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar' ? quranFontFamily : uiFontFamily;

/// Style for surah names and range labels.
TextStyle quranTextStyle(
  BuildContext context, {
  double fontSize = 22,
  Color? color,
}) {
  return TextStyle(
    fontFamily: labelFontFamily(context),
    fontSize: fontSize,
    height: 1.8,
    color: color ?? Theme.of(context).colorScheme.onSurface,
  );
}
