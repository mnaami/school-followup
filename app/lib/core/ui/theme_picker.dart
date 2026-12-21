import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import 'app_theme_mode.dart';
import 'select_chip.dart';
import 'tokens.dart';

/// The words for each choice, in the current language.
String themeModeLabel(AppLocalizations l, ThemeMode mode) => switch (mode) {
  ThemeMode.system => l.themeSystem,
  ThemeMode.light => l.themeDay,
  ThemeMode.dark => l.themeNight,
};

/// Follow the phone, day or night.
class ThemePicker extends ConsumerWidget {
  const ThemePicker({super.key, this.onChosen});

  /// Called at once on a tap.
  final VoidCallback? onChosen;

  static const _keys = {
    ThemeMode.system: 'theme-system',
    ThemeMode.light: 'theme-day',
    ThemeMode.dark: 'theme-night',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(appThemeModeProvider);
    return Semantics(
      container: true,
      label: l.themeLabel,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpace.sm,
        children: [
          for (final mode in ThemeMode.values)
            SelectChip(
              key: Key(_keys[mode]!),
              label: themeModeLabel(l, mode),
              selected: mode == current,
              onSelected: () {
                unawaited(ref.read(appThemeModeProvider.notifier).choose(mode));
                onChosen?.call();
              },
            ),
        ],
      ),
    );
  }
}

Future<void> showThemeSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  builder: (context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppLocalizations.of(context).themeLabel,
            style: AppType.barTitle.copyWith(color: context.colors.ink),
          ),
          const SizedBox(height: AppSpace.lg),
          ThemePicker(onChosen: () => Navigator.of(context).pop()),
        ],
      ),
    ),
  ),
);
