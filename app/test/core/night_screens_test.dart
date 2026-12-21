import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/app_theme_mode.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/features/progress/presentation/hizb_map.dart';

import '../l10n/main_screens.dart';
import 'palette_roles.dart';

/// The color a widget paints behind its child, or null.
Color? _groundOf(BuildContext context) {
  Color? fill(Decoration? d) => switch (d) {
    BoxDecoration(:final color) => color,
    ShapeDecoration(:final color) => color,
    _ => null,
  };
  final color = switch (context.widget) {
    Material(type: MaterialType.transparency) => null,
    Material(:final color, :final type) =>
      color ?? (type == MaterialType.canvas ? Theme.of(context).canvasColor : null),
    ColoredBox(:final color) => color,
    DecoratedBox(:final decoration) => fill(decoration),
    Ink(:final decoration) => fill(decoration),
    _ => null,
  };
  return color == null || color.a == 0 ? null : color;
}

/// The opaque color seen behind [e]; null when something translucent hides it.
Color? _seenBehind(Element e) {
  final layers = <Color>[];
  e.visitAncestorElements((a) {
    final c = _groundOf(a);
    if (c != null) layers.add(c);
    return c == null || c.a < 1;
  });
  if (layers.isEmpty || layers.last.a < 1) return null;
  return layers.reversed.reduce((below, above) => Color.alphaBlend(above, below));
}

void main() {
  setUpAll(loadUiFont);

  final dayGrounds = {
    for (final MapEntry(:key, :value) in rolesOf(AppPalette.day).entries)
      if (!rolesOf(AppPalette.night).containsValue(value)) value: key,
  };

  for (final (i, (path, backend, _)) in mainScreens.indexed) {
    testWidgets('$i $path follows a change to night at once', (tester) async {
      final harness = await openScreen(tester, path, backend);
      await harness.container.read(appThemeModeProvider.notifier).choose(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final wrong = <String>[];
      var checked = 0;
      for (final e in find.byType(RichText).evaluate()) {
        final paragraph = e.renderObject! as RenderParagraph;
        final ground = _seenBehind(e);
        paragraph.text.visitChildren((span) {
          if (span is! TextSpan || (span.text ?? '').trim().isEmpty) return true;
          final style = span.style ?? paragraph.text.style;
          final color = style?.color;
          // A faded color marks a disabled control.
          if (color == null || color.a < 1 || ground == null) return true;
          checked++;
          final icon = style?.fontFamily == 'MaterialIcons';
          final ratio = contrastRatio(color, ground);
          if (ratio < (icon ? 3 : 4.5)) {
            wrong.add('${icon ? 'icon' : span.text} $color on $ground: ${ratio.toStringAsFixed(2)}');
          }
          // The day ink is also the night text on the accent, and only there.
          if (color == AppPalette.day.ink && ground.computeLuminance() < 0.2) {
            wrong.add('${icon ? 'icon' : span.text} in the day ink');
          }
          return true;
        });
      }
      for (final e in find.byWidgetPredicate((_) => true).evaluate()) {
        final role = dayGrounds[_groundOf(e)];
        if (role != null) wrong.add('${e.widget.runtimeType} painted in the day $role');
      }
      expect(checked, greaterThan(2));
      expect(wrong, isEmpty);
    });
  }

  test('a hizb number reads on every fill, and partial is not full', () {
    const p = AppPalette.night;
    for (var eighth = 0; eighth <= 8; eighth++) {
      final seen = Color.alphaBlend(hizbFill(p, eighth / 8), p.page);
      expect(contrastRatio(p.onFill(seen), seen), greaterThanOrEqualTo(4.5), reason: '$eighth/8');
    }
    final almost = Color.alphaBlend(hizbFill(p, 0.99), p.page);
    expect(contrastRatio(almost, p.accent), greaterThan(2));
  });

  for (final (theme, p) in [('night', AppPalette.night), ('day', AppPalette.day)]) {
    test('$theme: a hizb number reads on every fill of the card', () {
      for (var eighth = 0; eighth <= 8; eighth++) {
        final seen = Color.alphaBlend(hizbFill(p, eighth / 8), p.card);
        expect(contrastRatio(p.onFill(seen), seen), greaterThanOrEqualTo(4.5), reason: '$eighth/8');
      }
    });

    test('$theme: a slightly memorized hizb is told apart from an empty one', () {
      final none = Color.alphaBlend(hizbFill(p, 0), p.card);
      for (var eighth = 1; eighth < 8; eighth++) {
        final partial = Color.alphaBlend(hizbFill(p, eighth / 8), p.card);
        expect(contrastRatio(partial, none), greaterThanOrEqualTo(1.5), reason: '$eighth/8 against none');
      }
    });
  }
}
