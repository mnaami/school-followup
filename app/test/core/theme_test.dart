import 'package:flutter/material.dart';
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
    await tester.pumpWidget(MaterialApp(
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
    ));
    Material materialOf(Finder f) => tester.widget<Material>(
        find.descendant(of: f, matching: find.byType(Material)).first);
    expect(materialOf(find.byType(AppBar)).color, AppColors.surface);
    expect(materialOf(find.byType(Card)).color, AppColors.surface);
    expect(tester.getSize(find.byType(NavigationBar)).height,
        greaterThanOrEqualTo(AppSize.bottomBar));
  });
}
