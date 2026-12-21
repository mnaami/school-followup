import 'package:flutter/material.dart';

import 'ui/tokens.dart';

const String uiFontFamily = 'IBMPlexSansArabic';
const String quranFontFamily = 'AmiriQuran';

/// Material 3 themed from the design tokens, IBM Plex Sans Arabic for the UI.
ThemeData buildTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.primarySoft,
    onPrimaryContainer: AppColors.onPrimarySoft,
    secondary: AppColors.accent,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.primarySoft,
    onSecondaryContainer: AppColors.onPrimarySoft,
    tertiary: AppColors.gold,
    tertiaryContainer: AppColors.primarySoft,
    onTertiaryContainer: AppColors.onPrimarySoft,
    error: AppColors.bad,
    surface: AppColors.surface,
    surfaceTint: Colors.transparent,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainerLow: AppColors.background,
    surfaceContainer: AppColors.background,
    surfaceContainerHigh: AppColors.surfaceMuted,
    surfaceContainerHighest: AppColors.surfaceMuted,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    outline: AppColors.borderStrong,
    outlineVariant: AppColors.border,
  );

  TextStyle t(TextStyle s, [Color c = AppColors.textPrimary]) =>
      s.copyWith(color: c);
  final textTheme = TextTheme(
    titleLarge: t(AppType.titleLarge),
    titleMedium: t(AppType.titleMedium),
    bodyLarge: t(AppType.bodyLarge),
    bodyMedium: t(AppType.bodyMedium),
    bodySmall: t(AppType.bodySmall, AppColors.textSecondary),
    labelLarge: t(AppType.labelLarge),
    labelMedium: t(AppType.labelMedium),
  );

  OutlineInputBorder outline(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: AppRadius.inputAll,
        borderSide: BorderSide(color: color, width: width),
      );

  final filledStyle = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(64, AppSize.minTouch)),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: AppRadius.inputAll),
    ),
    textStyle: const WidgetStatePropertyAll(AppType.labelLarge),
  );
  const minButton = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(48, AppSize.minTouch)),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: uiFontFamily,
    visualDensity: VisualDensity.standard,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: AppElevation.flat,
      scrolledUnderElevation: 0,
      titleTextStyle: t(AppType.titleLarge),
      centerTitle: false,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: AppElevation.flat,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardAll,
        side: BorderSide(color: AppColors.border),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.rowAll),
      minVerticalPadding: AppSpace.sm,
      contentPadding: EdgeInsets.symmetric(horizontal: AppSpace.lg),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.all(AppSpace.lg),
      border: outline(AppColors.border),
      enabledBorder: outline(AppColors.border),
      focusedBorder: outline(AppColors.primary, 2),
      errorBorder: outline(AppColors.bad),
      focusedErrorBorder: outline(AppColors.bad, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(style: filledStyle),
    elevatedButtonTheme: ElevatedButtonThemeData(style: filledStyle),
    outlinedButtonTheme: const OutlinedButtonThemeData(style: minButton),
    textButtonTheme: const TextButtonThemeData(style: minButton),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      labelStyle: AppType.labelMedium.copyWith(color: AppColors.textPrimary),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: AppSize.bottomBar,
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.primarySoft,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.textSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => AppType.labelMedium.copyWith(
          color: states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.textSecondary,
        ),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: AppElevation.raised,
      shape: StadiumBorder(),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardAll),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textPrimary,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.inputAll),
    ),
    segmentedButtonTheme: const SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(48, AppSize.minTouch)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
      linearTrackColor: AppColors.surfaceMuted,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border),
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
