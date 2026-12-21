import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/tokens.dart';

import 'palette_roles.dart';

void main() {
  final json = jsonDecode(File('../docs/design/night-day/tokens.json').readAsStringSync()) as Map<String, dynamic>;
  List<Map<String, dynamic>> tokensOf(String section) =>
      ((json[section] as Map<String, dynamic>)['tokens'] as List).cast<Map<String, dynamic>>();
  final tokens = [...tokensOf('color'), ...tokensOf('app')];
  final themes = {'night': AppPalette.night, 'day': AppPalette.day};
  String hex(Color c) => '#${c.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

  themes.forEach((theme, p) {
    test('the $theme palette is tokens.json', () {
      expect(rolesOf(p).map((name, c) => MapEntry(name, hex(c))), {
        for (final t in tokens) t['name']: (t['value'] as Map<String, dynamic>)[theme],
      });
      expect(rolesOf(p).values.every((c) => c.a == 1), isTrue);
    });

    test('text of the $theme palette is at least 4.5:1', () {
      final pairs = <(String, String)>[
        for (final ground in ['page', 'card', 'card-soft']) ...[('ink', ground), ('ink-soft', ground)],
        ('ink-muted', 'card'),
        ('ink-muted', 'page'),
        for (final ground in ['page', 'card']) ...[
          ('accent', ground),
          ('ok', ground),
          ('warn', ground),
          ('bad', ground),
        ],
        ('on-accent', 'accent'),
        ('on-accent-soft', 'accent-soft'),
        for (final ground in ['header-from', 'header-to']) ...[('on-header', ground), ('on-header-soft', ground)],
        ('ok', 'ok-soft'),
        ('warn', 'warn-soft'),
        ('bad', 'bad-soft'),
        ('on-avatar', 'avatar'),
      ];
      final roles = rolesOf(p);
      for (final (fg, bg) in pairs) {
        expect(contrastRatio(roles[fg]!, roles[bg]!), greaterThanOrEqualTo(4.5), reason: '$fg on $bg');
      }
    });

    // Not here: `line` (a hairline) and `header-line` (circle outlines and the
    // dashed rule of the header) are decoration, exempt from 3:1.
    test('controls and icons of the $theme palette are at least 3:1', () {
      final pairs = <(String, String)>[
        ('control-line', 'card'),
        ('control-line', 'page'),
        ('accent', 'accent-soft'),
        ('accent', 'card-soft'),
        for (final cat in ['cat-gold', 'cat-green', 'cat-sky', 'cat-rose', 'cat-violet']) ('on-cat', cat),
        ('on-header', 'brand'),
        // The second progress bar on its track.
        ('gold', 'line'),
        for (final ground in ['page', 'card', 'card-soft']) ...[
          ('warn-strong', ground),
          ('gold', ground),
          ('border-strong', ground),
          ('brand', ground),
        ],
      ];
      final roles = rolesOf(p);
      final low = {
        for (final (fg, bg) in pairs)
          if (contrastRatio(roles[fg]!, roles[bg]!) < 3) fg,
      };
      expect(low, isEmpty);
    });
  });

  test('lerp runs from one palette to the other', () {
    expect(rolesOf(AppPalette.night.lerp(AppPalette.day, 0)), rolesOf(AppPalette.night));
    expect(rolesOf(AppPalette.night.lerp(AppPalette.day, 1)), rolesOf(AppPalette.day));
    expect(rolesOf(AppPalette.night.lerp(null, 0.5)), rolesOf(AppPalette.night));
  });

  test('copyWith changes only what it is given', () {
    expect(rolesOf(AppPalette.night.copyWith()), rolesOf(AppPalette.night));
    expect(rolesOf(AppPalette.night.copyWith(page: AppPalette.day.page)), {
      ...rolesOf(AppPalette.night),
      'page': AppPalette.day.page,
    });
    final d = AppPalette.day;
    expect(rolesOf(copyAll(AppPalette.night, d)), rolesOf(d));
  });

  test('cards have an outline by day only', () {
    expect(AppPalette.day.cardSide, BorderSide(color: AppPalette.day.line));
    expect(AppPalette.night.cardSide, BorderSide.none);
  });

  test('onFill reads on every fill', () {
    // Day: the choice the app has always made.
    expect(AppPalette.day.onFill(AppPalette.day.accent), AppPalette.day.onAccent);
    expect(AppPalette.day.onFill(AppPalette.day.cardSoft), AppPalette.day.ink);
    expect(AppPalette.night.onFill(AppPalette.night.accent), AppPalette.night.onAccent);
    expect(AppPalette.night.onFill(AppPalette.night.cardSoft), AppPalette.night.ink);
  });

  // The default scale of a new institution (backend DefaultRatingScale.java).
  const defaultScale = ['#2E7D32', '#558B2F', '#F9A825', '#EF6C00', '#C62828'];

  themes.forEach((theme, p) {
    test('onFill reads at 4.5:1 on every default rating color, $theme', () {
      for (final hex in defaultScale) {
        final fill = Color(int.parse('FF${hex.substring(1)}', radix: 16));
        expect(contrastRatio(p.onFill(fill), fill), greaterThanOrEqualTo(4.5), reason: hex);
      }
    });

    test('onFill keeps the palette pair where it reads, $theme', () {
      for (final fill in [p.accent, p.card, p.cardSoft, p.page, p.accentSoft]) {
        expect([p.ink, p.onAccent], contains(p.onFill(fill)));
      }
    });
  });

  themes.forEach((theme, p) {
    test('outlineOf shows every default rating color at 3:1 on the card, in its hue, $theme', () {
      for (final hex in defaultScale) {
        final color = Color(int.parse('FF${hex.substring(1)}', radix: 16));
        final outline = p.outlineOf(color);
        expect(contrastRatio(outline, p.card), greaterThanOrEqualTo(3), reason: hex);
        final (a, b) = (HSLColor.fromColor(color).hue, HSLColor.fromColor(outline).hue);
        final shift = (a - b).abs() % 360;
        expect(shift > 180 ? 360 - shift : shift, lessThanOrEqualTo(8), reason: '$hex hue');
      }
    });
  });

  test('onFill takes pure black where neither ink reads', () {
    const olive = Color(0xFF558B2F);
    expect(AppPalette.day.onFill(olive), const Color(0xFF000000));
    expect(AppPalette.night.onFill(olive), const Color(0xFF000000));
  });

  test('outlineOf keeps a colour that shows and lightens a dark one at night', () {
    const darkRed = Color(0xFFC62828);
    expect(AppPalette.day.outlineOf(darkRed), darkRed);
    expect(contrastRatio(darkRed, AppPalette.night.card), lessThan(3));
    expect(contrastRatio(AppPalette.night.outlineOf(darkRed), AppPalette.night.card), greaterThanOrEqualTo(3));
    const amber = Color(0xFFF9A825);
    expect(AppPalette.night.outlineOf(amber), amber);
  });

  test('theLogoKeepsTheBrandTeal', () {
    expect(AppPalette.day.brand, const Color(0xFF0D9488));
    expect(AppPalette.night.brand, const Color(0xFF0D9488));
  });

  double px(Object? v) => double.parse((v! as String).replaceFirst('px', ''));

  test('spacing is tokens.json', () {
    expect({
      'space-1': AppSpace.xs,
      'space-2': AppSpace.sm,
      'space-3': AppSpace.md,
      'space-4': AppSpace.lg,
      'space-6': AppSpace.xl,
      'space-8': AppSpace.xxl,
    }, {for (final t in tokensOf('spacing')) t['name']: px(t['value'])});
  });

  test('radii are tokens.json', () {
    expect({
      'radius-card': AppRadius.card,
      'radius-header': AppRadius.header,
      'radius-tag': AppRadius.tag,
      'radius-round': AppRadius.round,
    }, {for (final t in tokensOf('radius')) t['name']: px(t['value'])});
  });

  test('the styles of the app section are tokens.json', () {
    final styles = ((json['app'] as Map<String, dynamic>)['styles'] as List).cast<Map<String, dynamic>>();
    final ours = {'small': AppType.small, 'tab-strong': AppType.tabStrong, 'row-title-strong': AppType.rowTitleStrong};
    expect({for (final t in styles) t['name']}, ours.keys.toSet());
    for (final t in styles) {
      final style = ours[t['name']]!;
      expect(style.fontSize, px(t['fontSize']), reason: '${t['name']}');
      expect(style.height! * style.fontSize!, closeTo(px(t['lineHeight']), 0.001), reason: '${t['name']}');
      expect(style.fontWeight!.value, t['fontWeight'], reason: '${t['name']}');
      expect(style.fontFamily, uiFontFamily, reason: '${t['name']}');
    }
  });

  test('type styles are tokens.json', () {
    final styles = {
      'figure': AppType.figure,
      'screen-title': AppType.screenTitle,
      'bar-title': AppType.barTitle,
      'row-title': AppType.rowTitle,
      'row-text': AppType.rowText,
      'label': AppType.label,
      'tab': AppType.tab,
      'range': AppType.range,
    };
    final groups = ((json['type'] as Map<String, dynamic>)['groups'] as List).cast<Map<String, dynamic>>();
    final wanted = {
      for (final g in groups)
        for (final t in (g['styles'] as List).cast<Map<String, dynamic>>()) t['name'] as String: (t, g['family']),
    };
    expect(styles.keys.toSet(), wanted.keys.toSet());
    wanted.forEach((name, w) {
      final (t, family) = w;
      final style = styles[name]!;
      expect(style.fontSize, px(t['fontSize']), reason: name);
      expect(style.height! * style.fontSize!, closeTo(px(t['lineHeight']), 0.001), reason: name);
      expect(style.fontWeight!.value, t['fontWeight'], reason: name);
      // The Quran range takes its font from `quranTextStyle`, by language.
      expect(style.fontFamily, family == 'sans' ? uiFontFamily : isNull, reason: name);
    });
  });

  test('homeSizeTokens', () {
    expect(AppSize.iconSm, 20);
    expect(AppSize.fabClearance, 96);
    expect(AppType.quranLabel.fontSize, 15);
    expect(AppType.quranLabel.height, 1.3);
  });

  test('progressSizeTokens', () {
    expect(AppSize.swatch, 16);
    expect(AppSize.errorBlock, 160);
    expect(AppSize.chipPadding, 14);
    expect(AppSize.chipBorder, 2);
    expect(AppSize.chipCheck, 18);
    expect(AppRadius.tile, 8);
    expect(AppRadius.swatch, 4);
  });
}
