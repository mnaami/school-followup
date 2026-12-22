import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/auth/auth_controller.dart' show sharedPreferencesProvider;
import 'package:school_followup/core/theme.dart';
import 'package:school_followup/core/ui/app_theme_mode.dart';
import 'package:school_followup/core/ui/palette.dart';
import 'package:school_followup/core/ui/select_chip.dart';

import '../../features/auth/auth_harness.dart';
import '../../l10n/main_screens.dart' show loadUiFont;

const _more = {
  'current_institution_id': 'i1',
  'current_institution_user': 'u1',
};

void main() {
  setUpAll(loadUiFont);

  Future<Harness> start(
    WidgetTester tester, {
    String location = '/login',
    Map<String, Object> prefs = const {},
    String? refreshToken,
  }) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final h = await startApp(
      tester,
      location,
      prefs: prefs,
      refreshToken: refreshToken,
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    return h;
  }

  ThemeMode mode(Harness h) => h.container.read(appThemeModeProvider);
  String? stored(Harness h) =>
      h.container.read(sharedPreferencesProvider).getString('app_theme');
  Brightness shown(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness;
  AppPalette palette(WidgetTester tester) =>
      tester.element(find.byType(Scaffold).first).colors;
  MaterialApp app(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp));

  testWidgets('follows the phone until chosen: day on a day phone', (
    tester,
  ) async {
    final h = await start(tester);
    expect(mode(h), ThemeMode.system);
    expect(app(tester).themeMode, ThemeMode.system);
    expect(shown(tester), Brightness.light);
    expect(palette(tester).page, AppPalette.day.page);
    expect(stored(h), isNull, reason: 'nothing is written until a choice');
  });

  testWidgets('follows the phone: night on a night phone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    final h = await start(tester);
    expect(mode(h), ThemeMode.system);
    expect(shown(tester), Brightness.dark);
    expect(palette(tester).page, AppPalette.night.page);
  });

  testWidgets('MaterialApp has the day theme, the night theme and the mode', (
    tester,
  ) async {
    await start(tester);
    expect(
      app(tester).theme!.extension<AppPalette>()!.page,
      AppPalette.day.page,
    );
    expect(
      app(tester).darkTheme!.extension<AppPalette>()!.page,
      AppPalette.night.page,
    );
  });

  for (final (choice, value, brightness) in [
    (ThemeMode.light, 'day', Brightness.light),
    (ThemeMode.dark, 'night', Brightness.dark),
    (ThemeMode.system, 'system', Brightness.light),
  ]) {
    testWidgets('choosing $value applies at once and is kept on the device', (
      tester,
    ) async {
      // A night phone, so that "day" and "system" differ.
      tester.platformDispatcher.platformBrightnessTestValue =
          choice == ThemeMode.system ? Brightness.light : Brightness.dark;
      final h = await start(tester);
      await h.container.read(appThemeModeProvider.notifier).choose(choice);
      await tester.pumpAndSettle();
      expect(mode(h), choice);
      expect(stored(h), value);
      expect(shown(tester), brightness);
    });
  }

  testWidgets(
    'a choice survives a restart, with no first frame in the other theme',
    (tester) async {
      final h = await start(tester, prefs: {'app_theme': 'night'});
      expect(mode(h), ThemeMode.dark);
      expect(shown(tester), Brightness.dark);
      await tester.pumpWidget(const SizedBox());
      final again = await start(tester, prefs: {'app_theme': 'day'});
      expect(mode(again), ThemeMode.light);
      expect(shown(tester), Brightness.light);
    },
  );

  testWidgets('the first frame already has the stored theme', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await startApp(
      tester,
      '/login',
      prefs: {'app_theme': 'night'},
      settle: false,
    );
    expect(shown(tester), Brightness.dark);
  });

  testWidgets('an unknown stored value is "follow the phone"', (tester) async {
    for (final bad in ['xx', '', 'dark', 'ThemeMode.dark']) {
      final h = await start(tester, prefs: {'app_theme': bad});
      expect(mode(h), ThemeMode.system, reason: bad);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'the phone going dark while on "follow the phone" rebuilds at once',
    (tester) async {
      final h = await start(tester);
      expect(shown(tester), Brightness.light);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      // No tap, no rebuild by hand: the next frames, and the 200 ms of the
      // theme's own cross-fade.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(shown(tester), Brightness.dark);
      expect(mode(h), ThemeMode.system);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(shown(tester), Brightness.light);
    },
  );

  for (final (stored, brightness, other) in [
    ('day', Brightness.light, Brightness.dark),
    ('night', Brightness.dark, Brightness.light),
  ]) {
    testWidgets('a phone change does nothing while on $stored', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await start(tester, prefs: {'app_theme': stored});
      tester.platformDispatcher.platformBrightnessTestValue = other;
      await tester.pumpAndSettle();
      expect(shown(tester), brightness);
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await tester.pumpAndSettle();
      expect(shown(tester), brightness);
    });
  }

  testWidgets('the choice is not sent anywhere and outlives a sign-out', (
    tester,
  ) async {
    final h = await start(
      tester,
      location: '/more',
      refreshToken: 'r1',
      prefs: _more,
    );
    await tester.tap(find.byKey(const Key('moreTheme')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('theme-night')));
    await tester.pumpAndSettle();
    expect(shown(tester), Brightness.dark);
    expect(
      h.backend.calls.where(
        (c) => c.method != 'GET' && c.path.contains('theme'),
      ),
      isEmpty,
    );
    expect(
      h.backend.calls.where((c) => c.body.toString().contains('night')),
      isEmpty,
    );
    await tester.tap(find.byKey(const Key('moreLogout')));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    expect(mode(h), ThemeMode.dark);
    expect(stored(h), 'night');
  });

  group('«المظهر» in «المزيد»', () {
    testWidgets('sits right under the language, shows the choice, in Arabic', (
      tester,
    ) async {
      await start(tester, location: '/more', refreshToken: 'r1', prefs: _more);
      final language = tester
          .getTopLeft(find.byKey(const Key('moreLanguage')))
          .dy;
      final theme = tester.getTopLeft(find.byKey(const Key('moreTheme'))).dy;
      final logout = tester.getTopLeft(find.byKey(const Key('moreLogout'))).dy;
      expect(language, lessThan(theme));
      expect(theme, lessThan(logout));
      expect(
        find.descendant(
          of: find.byKey(const Key('moreTheme')),
          matching: find.text('المظهر'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('moreTheme')),
          matching: find.text('حسب الهاتف'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('moreTheme')));
      await tester.pumpAndSettle();
      expect(find.text('حسب الهاتف'), findsWidgets);
      expect(find.text('نهاري'), findsOneWidget);
      expect(find.text('ليلي'), findsOneWidget);
      await tester.tap(find.byKey(const Key('theme-day')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('theme-night')),
        findsNothing,
        reason: 'the sheet closes like the language one',
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('moreTheme')),
          matching: find.text('نهاري'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('and in English', (tester) async {
      await start(
        tester,
        location: '/more',
        refreshToken: 'r1',
        prefs: {..._more, 'app_language': 'en'},
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('moreTheme')),
          matching: find.text('Appearance'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('moreTheme')),
          matching: find.text('Follow phone'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('moreTheme')));
      await tester.pumpAndSettle();
      expect(find.text('Day'), findsOneWidget);
      expect(find.text('Night'), findsOneWidget);
      await tester.tap(find.byKey(const Key('theme-night')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('moreTheme')),
          matching: find.text('Night'),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'a user with no institution has it too; the login page has none',
      (tester) async {
        await start(tester, location: '/more', refreshToken: 'r1');
        expect(find.byKey(const Key('moreLanguage')), findsOneWidget);
        expect(find.byKey(const Key('moreTheme')), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await start(tester, location: '/login');
        expect(find.byKey(const Key('moreTheme')), findsNothing);
        expect(find.byKey(const Key('theme-night')), findsNothing);
      },
    );

    testWidgets('the options are at least 48 dp and say which is chosen', (
      tester,
    ) async {
      await start(tester, location: '/more', refreshToken: 'r1', prefs: _more);
      await tester.tap(find.byKey(const Key('moreTheme')));
      await tester.pumpAndSettle();
      for (final k in ['theme-system', 'theme-day', 'theme-night']) {
        expect(
          tester.getSize(find.byKey(Key(k))).height,
          greaterThanOrEqualTo(48),
          reason: k,
        );
      }
      expect(
        tester
            .widget<SelectChip>(find.byKey(const Key('theme-system')))
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<SelectChip>(find.byKey(const Key('theme-night')))
            .selected,
        isFalse,
      );
    });
  });

  group('the Android bars follow the theme', () {
    test('the style per theme', () {
      final day = systemOverlayStyleOf(AppPalette.day);
      final night = systemOverlayStyleOf(AppPalette.night);
      expect(day.statusBarColor, Colors.transparent);
      expect(night.statusBarColor, Colors.transparent);
      expect(day.systemNavigationBarColor, Colors.transparent);
      expect(night.systemNavigationBarColor, Colors.transparent);
      expect(day.statusBarIconBrightness, Brightness.dark);
      expect(day.systemNavigationBarIconBrightness, Brightness.dark);
      expect(night.statusBarIconBrightness, Brightness.light);
      expect(night.systemNavigationBarIconBrightness, Brightness.light);
      expect(
        day.statusBarBrightness,
        Brightness.light,
        reason: 'iOS names the page, not the icons',
      );
      expect(night.statusBarBrightness, Brightness.dark);
      expect(day.systemNavigationBarContrastEnforced, isFalse);
      expect(night.systemNavigationBarContrastEnforced, isFalse);
    });

    /// The style the status bar gets: the nearest region around the app bar's
    /// own, else the one around the page.
    SystemUiOverlayStyle seen(WidgetTester tester) {
      final bar = find.byType(AppBar);
      final regions = bar.evaluate().isNotEmpty
          ? find.descendant(of: bar, matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>))
          : find.ancestor(of: find.byType(Scaffold).first, matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>));
      return tester.widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(regions).first.value;
    }

    for (final (path, label) in [
      ('/login', 'a page without an app bar'),
      ('/more', 'a page with an app bar'),
    ]) {
      testWidgets('on $label, live', (tester) async {
        final h = await start(
          tester,
          location: path,
          refreshToken: path == '/more' ? 'r1' : null,
          prefs: path == '/more' ? _more : const {},
        );
        expect(seen(tester).statusBarIconBrightness, Brightness.dark);
        await h.container
            .read(appThemeModeProvider.notifier)
            .choose(ThemeMode.dark);
        await tester.pumpAndSettle();
        expect(seen(tester).statusBarIconBrightness, Brightness.light);
        expect(
          seen(tester).systemNavigationBarIconBrightness,
          Brightness.light,
        );
        await h.container
            .read(appThemeModeProvider.notifier)
            .choose(ThemeMode.light);
        await tester.pumpAndSettle();
        expect(seen(tester).statusBarIconBrightness, Brightness.dark);
      });
    }

    testWidgets(
      'the app bar theme carries it too, so a page with a bar cannot override it',
      (tester) async {
        expect(
          buildTheme(
            AppPalette.night,
            Brightness.dark,
          ).appBarTheme.systemOverlayStyle,
          systemOverlayStyleOf(AppPalette.night),
        );
        expect(
          buildTheme(
            AppPalette.day,
            Brightness.light,
          ).appBarTheme.systemOverlayStyle,
          systemOverlayStyleOf(AppPalette.day),
        );
      },
    );
  });
}
