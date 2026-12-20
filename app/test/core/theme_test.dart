import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/theme.dart';
import 'package:school_followup/core/ui/tokens.dart';

void main() {
  test('schemeComesFromTokens', () {
    final t = buildTheme();
    expect(t.colorScheme.primary, AppColors.primary);
    expect(t.colorScheme.secondary, AppColors.accent);
    expect(t.scaffoldBackgroundColor, AppColors.background);
  });

  test('cardsAreRoundedAndFlat', () {
    final card = buildTheme().cardTheme;
    final shape = card.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(16));
    expect(card.elevation, 0);
  });

  test('buttonsAreAtLeast48', () {
    final size = buildTheme().filledButtonTheme.style!.minimumSize!.resolve({});
    expect(size!.height, 48);
  });

  test('uiFontIsPlex', () {
    expect(buildTheme().textTheme.bodyMedium!.fontFamily, uiFontFamily);
  });

  testWidgets('plainMaterialWidgetsLookLikeB', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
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
    expect(materialOf(find.byType(AppBar)).color, AppColors.surface);
    expect(materialOf(find.byType(Card)).color, AppColors.surface);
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
        theme: buildTheme(),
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
    expect(button.color, AppColors.primarySoft);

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
    expect(px, AppColors.primarySoft);
  });
}
