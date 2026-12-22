import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart' show sharedPreferencesProvider;

/// Which theme the user wants: day, night, or whatever the phone has.
///
/// Kept on the device only (never sent to the account, and kept after a
/// sign-out, like the phone's own setting). Read at start from the same
/// `SharedPreferences` as the language, so the first frame already has it.
class AppThemeModeController extends Notifier<ThemeMode> {
  /// Read by the script in `web/index.html` too (the splash color).
  static const key = 'app_theme';

  static const _names = {
    ThemeMode.system: 'system',
    ThemeMode.light: 'day',
    ThemeMode.dark: 'night',
  };

  /// An unknown or missing value is "follow the phone".
  static ThemeMode parse(String? value) {
    for (final MapEntry(key: mode, value: name) in _names.entries) {
      if (name == value) return mode;
    }
    return ThemeMode.system;
  }

  @override
  ThemeMode build() =>
      parse(ref.read(sharedPreferencesProvider).getString(key));

  /// Applied at once, then kept.
  Future<void> choose(ThemeMode mode) async {
    state = mode;
    await ref.read(sharedPreferencesProvider).setString(key, _names[mode]!);
  }
}

final appThemeModeProvider =
    NotifierProvider<AppThemeModeController, ThemeMode>(
      AppThemeModeController.new,
    );
