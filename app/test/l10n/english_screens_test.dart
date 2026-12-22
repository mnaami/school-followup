import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'main_screens.dart';

final _arabic = RegExp('[\u0600-\u06FF]');

void main() {
  setUpAll(loadUiFont);

  for (final (i, (path, backend, expected)) in mainScreens.indexed) {
    testWidgets('$i $path in English: LTR, no Arabic, no overflow', (tester) async {
      await openScreen(tester, path, backend);

      expect(Directionality.of(tester.element(find.byType(Scaffold).last)), TextDirection.ltr);
      expect(find.textContaining(expected, skipOffstage: false), findsWidgets);
      final shown = <String>[
        for (final o in tester.allRenderObjects)
          if (o is RenderParagraph) o.text.toPlainText(),
        for (final t in tester.widgetList<Tooltip>(find.byType(Tooltip))) t.message ?? '',
      ];
      // The language picker names Arabic in Arabic, on purpose.
      expect(shown.where((s) => _arabic.hasMatch(s) && s != 'العربية'), isEmpty);
    });
  }
}
