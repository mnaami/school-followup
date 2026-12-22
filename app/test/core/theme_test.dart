import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/theme.dart';
import 'package:school_followup/core/ui/tokens.dart';

void main() {
  test('schemeComesFromTokens', () {
    final t = buildTheme(AppPalette.day, Brightness.light);
    expect(t.colorScheme.primary, AppPalette.day.accent);
    expect(t.colorScheme.secondary, AppPalette.day.accent);
    expect(t.scaffoldBackgroundColor, AppPalette.day.page);
  });

  test('cardsAreRoundedAndFlat', () {
    final card = buildTheme(AppPalette.day, Brightness.light).cardTheme;
    final shape = card.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(12));
    expect(card.elevation, 0);
  });

  test('buttonsAreAtLeast48', () {
    final size = buildTheme(AppPalette.day, Brightness.light).filledButtonTheme.style!.minimumSize!.resolve({});
    expect(size!.height, 48);
  });

  test('buttons and chips are fully round', () {
    final t = buildTheme(AppPalette.day, Brightness.light);
    for (final style in [
      t.filledButtonTheme.style!,
      t.elevatedButtonTheme.style!,
      t.outlinedButtonTheme.style!,
      t.textButtonTheme.style!,
    ]) {
      expect(style.shape!.resolve({}), const StadiumBorder());
      expect(style.textStyle!.resolve({}), AppType.label);
    }
    expect(t.chipTheme.shape, const StadiumBorder());
  });

  test('uiFontIsPlex', () {
    expect(buildTheme(AppPalette.day, Brightness.light).textTheme.bodyMedium!.fontFamily, uiFontFamily);
  });

  testWidgets('plainMaterialWidgetsLookLikeB', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(AppPalette.day, Brightness.light),
        home: Scaffold(
          appBar: AppBar(title: const Text('t')),
          body: const Card(child: Text('c')),
          bottomNavigationBar: NavigationBar(
            selectedIndex: 0,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home), label: 'a'),
              NavigationDestination(icon: Icon(Icons.list), label: 'b'),
            ],
          ),
        ),
      ),
    );
    Material materialOf(Finder f) => tester.widget<Material>(
      find.descendant(of: f, matching: find.byType(Material)).first,
    );
    // Bars sit on the page ground, as the large-title bar does.
    expect(materialOf(find.byType(AppBar)).color, AppPalette.day.page);
    expect(materialOf(find.byType(Card)).color, AppPalette.day.card);
    expect(
      tester.getSize(find.byType(NavigationBar)).height,
      greaterThanOrEqualTo(AppSize.bottomBar),
    );
  });

  testWidgets('selected chip and tonal button use the soft teal', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(AppPalette.day, Brightness.light),
        home: Scaffold(
          body: RepaintBoundary(
            key: key,
            child: Column(
              children: [
                ChoiceChip(
                  label: const Text('c'),
                  selected: true,
                  onSelected: (_) {},
                ),
                FilledButton.tonal(onPressed: () {}, child: const Text('t')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final button = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(FilledButton),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(button.color, AppPalette.day.accentSoft);

    // The chip paints its fill itself, so sample a pixel just inside it.
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final rect = tester.getRect(find.byType(ChoiceChip));
    final origin = boundary.localToGlobal(Offset.zero);
    final px = await tester.runAsync(() async {
      final img = await boundary.toImage();
      final data = (await img.toByteData())!;
      final x = (rect.right - origin.dx - 6).round();
      final y = (rect.center.dy - origin.dy).round();
      final i = (y * img.width + x) * 4;
      return Color.fromARGB(
        255,
        data.getUint8(i),
        data.getUint8(i + 1),
        data.getUint8(i + 2),
      );
    });
    expect(px, AppPalette.day.accentSoft);
  });

  for (final (name, p, b) in [('day', AppPalette.day, Brightness.light), ('night', AppPalette.night, Brightness.dark)]) {
    test('the $name theme carries its palette and brightness', () {
      final t = buildTheme(p, b);
      expect(t.extension<AppPalette>(), same(p));
      expect(t.brightness, b);
      expect(t.colorScheme.primary, p.accent);
      expect(t.colorScheme.onPrimary, p.onAccent);
      expect(t.scaffoldBackgroundColor, p.page);
      expect(t.cardTheme.color, p.card);
      expect((t.cardTheme.shape! as RoundedRectangleBorder).side, p.cardSide);
    });

    test('inputs and outlined buttons of the $name theme have the control line', () {
      final t = buildTheme(p, b);
      expect(t.inputDecorationTheme.enabledBorder!.borderSide.color, p.controlLine);
      expect(t.inputDecorationTheme.border!.borderSide.color, p.controlLine);
      final side = t.outlinedButtonTheme.style!.side!;
      expect(side.resolve({})!.color, p.controlLine);
      expect(side.resolve({WidgetState.focused})!.color, p.accent);
    });

    test('what Material derives is readable in the $name theme', () {
      final t = buildTheme(p, b);
      final s = t.colorScheme;
      final selection = Color.alphaBlend(t.textSelectionTheme.selectionColor!, p.card);
      final pairs = <String, (Color, Color)>{
        'snack bar text': (s.onInverseSurface, t.snackBarTheme.backgroundColor!),
        'snack bar action': (s.inversePrimary, t.snackBarTheme.backgroundColor!),
        'dialog': (s.onSurface, t.dialogTheme.backgroundColor!),
        'sheet': (s.onSurface, t.bottomSheetTheme.backgroundColor!),
        'sheet, second line': (s.onSurfaceVariant, t.bottomSheetTheme.backgroundColor!),
        'date and time picker': (s.onSurface, s.surfaceContainerHigh),
        'picker header': (s.onSurfaceVariant, s.surfaceContainerHigh),
        'picked day': (s.onPrimary, s.primary),
        'today': (s.primary, s.surfaceContainerHigh),
        'picked hour': (s.onPrimaryContainer, s.primaryContainer),
        'picked half of the day': (s.onTertiaryContainer, s.tertiaryContainer),
        'time dial': (s.onSurface, s.surfaceContainerHighest),
        'menu': (s.onSurface, t.popupMenuTheme.color!),
        'dropdown list': (s.onSurface, t.canvasColor),
        'chip': (t.chipTheme.labelStyle!.color!, p.card),
        'selected chip': (t.chipTheme.labelStyle!.color!, s.secondaryContainer),
        'selected segment': (s.onSecondaryContainer, s.secondaryContainer),
        'error': (s.onError, s.error),
        'selected text': (s.onSurface, selection),
      };
      pairs.forEach((what, c) {
        expect(contrastRatio(c.$1, c.$2), greaterThanOrEqualTo(4.5), reason: what);
      });
      final controls = <String, (Color, Color)>{
        'switch, on': (s.onPrimary, s.primary),
        'switch track, on': (s.primary, p.card),
        'progress': (t.progressIndicatorTheme.color!, t.progressIndicatorTheme.linearTrackColor!),
        'spinner': (t.progressIndicatorTheme.color!, p.page),
        'cursor': (t.textSelectionTheme.cursorColor!, p.card),
        'switch, off': (s.outline, s.surfaceContainerHighest),
      };
      controls.forEach((what, c) {
        expect(contrastRatio(c.$1, c.$2), greaterThanOrEqualTo(3), reason: what);
      });
    });

    testWidgets('a tooltip of the $name theme is readable', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(p, b),
          home: const Scaffold(body: Center(child: Tooltip(message: 'tip', child: Text('x')))),
        ),
      );
      await tester.longPress(find.text('x'));
      await tester.pumpAndSettle();
      final tip = find.text('tip');
      final ground = tester
          .widgetList<DecoratedBox>(find.ancestor(of: tip, matching: find.byType(DecoratedBox)))
          .map((d) => (d.decoration as BoxDecoration).color!)
          .first;
      final text = tester.renderObject<RenderParagraph>(tip).text.style!.color!;
      expect(contrastRatio(text, Color.alphaBlend(ground, p.page)), greaterThanOrEqualTo(4.5));
    });
  }

  testWidgets('menu and snack bar follow the night theme', (tester) async {
    const p = AppPalette.night;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(p, Brightness.dark),
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('snack'))),
                  child: const Text('show'),
                ),
                PopupMenuButton<int>(itemBuilder: (_) => const [PopupMenuItem(value: 1, child: Text('item'))]),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    expect(tester.renderObject<RenderParagraph>(find.text('snack')).text.style!.color, p.card);
    await tester.tap(find.byType(PopupMenuButton<int>));
    await tester.pumpAndSettle();
    expect(tester.renderObject<RenderParagraph>(find.text('item')).text.style!.color, p.ink);
    final menu = tester.widget<Material>(find.ancestor(of: find.text('item'), matching: find.byType(Material)).last);
    expect(menu.color, isNot(p.page));
  });
}
