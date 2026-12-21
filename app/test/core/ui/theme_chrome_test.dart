import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/theme.dart';
import 'package:school_followup/core/ui/theme_chrome.dart';
import 'package:school_followup/core/ui/tokens.dart';

void main() {
  testWidgets('theme-color is written once per theme, not on every frame of the change', (tester) async {
    final writes = <Color>[];
    var mode = ThemeMode.light;
    late StateSetter set;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return MaterialApp(
            theme: buildTheme(AppPalette.day, Brightness.light),
            darkTheme: buildTheme(AppPalette.night, Brightness.dark),
            themeMode: mode,
            builder: (_, child) => ThemeChrome(writePage: writes.add, child: child!),
            home: const Scaffold(),
          );
        },
      ),
    );
    expect(writes, [AppPalette.day.page]);

    set(() => mode = ThemeMode.dark);
    // Through the whole animation, frame by frame.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    expect(writes, [AppPalette.day.page, AppPalette.night.page]);

    set(() => mode = ThemeMode.light);
    // The animation's first frame still shows the old theme; its second a blend.
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    expect(writes.last, AppPalette.day.page, reason: 'the target at once, not a shade on the way');
    await tester.pumpAndSettle();
    expect(writes, [AppPalette.day.page, AppPalette.night.page, AppPalette.day.page]);
  });
}
