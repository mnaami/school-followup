import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/l10n/app_language.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'core/ui/tokens.dart';
import 'l10n/app_localizations.dart';

export 'core/router.dart' show routerProvider;

/// The theme of the whole app.
final appThemeProvider = Provider<ThemeData>((ref) => buildTheme(AppPalette.day, Brightness.light));

class SchoolFollowupApp extends ConsumerWidget {
  const SchoolFollowupApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      routerConfig: ref.watch(routerProvider),
      theme: ref.watch(appThemeProvider),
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
