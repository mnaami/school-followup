import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/quick_action.dart';

import 'ui_matrix.dart';

void main() {
  final look = looks.firstWhere((l) => !l.palette.isNight && l.rtl);
  final p = look.palette;

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    lookHost(
      look,
      Scaffold(
        backgroundColor: p.headerFrom,
        body: Center(
          child: SizedBox(
            width: 90,
            child: QuickAction(key: const Key('qa'), icon: Icons.add, label: 'تسجيل حصة', onTap: () {}),
          ),
        ),
      ),
    ),
  );

  /// The circle around the icon: its fill, if any.
  Color? circleFill(WidgetTester tester) {
    final circle = tester
        .widgetList<Container>(find.descendant(of: find.byKey(const Key('qa')), matching: find.byType(Container)))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .singleWhere((d) => d.shape == BoxShape.circle);
    return circle.color;
  }

  testWidgets('hover and press light the circle, not a square around the action', (tester) async {
    await pump(tester);
    final ink = tester.widget<InkWell>(find.descendant(of: find.byKey(const Key('qa')), matching: find.byType(InkWell)));
    // The ink of the whole column draws nothing of its own.
    for (final state in [WidgetState.hovered, WidgetState.pressed, WidgetState.focused]) {
      final overlay = ink.overlayColor?.resolve({state});
      expect(overlay == null || overlay.a == 0, isTrue, reason: '$state: no overlay on the column');
    }
    expect(ink.splashFactory, NoSplash.splashFactory, reason: 'no splash over the column');
    expect(circleFill(tester), anyOf(isNull, Colors.transparent));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byIcon(Icons.add)));
    await tester.pumpAndSettle();
    expect(circleFill(tester), p.onHeader.withValues(alpha: 0.12), reason: 'hovered: the circle lights');

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(circleFill(tester), anyOf(isNull, Colors.transparent), reason: 'left: dark again');

    final touch = await tester.startGesture(tester.getCenter(find.text('تسجيل حصة')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(circleFill(tester), p.onHeader.withValues(alpha: 0.12), reason: 'pressed on the label: the circle lights');
    await touch.up();
    await tester.pumpAndSettle();
  });
}
