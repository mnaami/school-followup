import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/l10n/app_language.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'core/ui/app_theme_mode.dart';
import 'core/ui/theme_chrome.dart';
import 'core/ui/tokens.dart';
import 'l10n/app_localizations.dart';

export 'core/router.dart' show routerProvider;

/// The two themes, built once. Which one shows is [appThemeModeProvider]'s
/// call (with the phone's, on "follow the phone"); no widget asks for colors
/// but through `context.colors`.
final ThemeData dayTheme = buildTheme(AppPalette.day, Brightness.light);
final ThemeData nightTheme = buildTheme(AppPalette.night, Brightness.dark);

class SchoolFollowupApp extends ConsumerWidget {
  const SchoolFollowupApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      routerConfig: ref.watch(routerProvider),
      theme: dayTheme,
      darkTheme: nightTheme,
      themeMode: ref.watch(appThemeModeProvider),
      // Below the Theme, so it sees the one that shows.
      builder: (context, child) =>
          ThemeChrome(child: child ?? const SizedBox.shrink()),
      locale: ref.watch(appLanguageProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
