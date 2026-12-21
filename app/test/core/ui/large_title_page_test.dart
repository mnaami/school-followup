import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/app_back_button.dart';
import 'package:school_followup/core/ui/large_title_page.dart';
import 'package:school_followup/core/ui/tokens.dart';

import '../../l10n/main_screens.dart' show loadUiFont;
import 'ui_matrix.dart';

List<Widget> _rows(int n) => [for (var i = 0; i < n; i++) SizedBox(height: 80, child: Text('row $i'))];

double _sizeOf(WidgetTester tester, Finder text) {
  final box = tester.getRect(text);
  return box.height;
}

void main() {
  setUpAll(loadUiFont);

  for (final look in looks) {
    final title = look.text('يوسف بن علي', 'Youcef Ben Ali');
    final longTitle = look.text(
      'حلقة عبد الرحمن بن عبد العزيز لتحفيظ القرآن الكريم وتجويده',
      'The Abdurrahman ibn Abdulaziz circle for memorising the Quran',
    );

    testWidgets('${look.name}: the title is large, then in the bar, and there once', (tester) async {
      final handle = tester.ensureSemantics();
      smallPhone(tester, inset: 40);
      await tester.pumpWidget(
        lookHost(
          look,
          LargeTitlePage(
            title: title,
            back: true,
            actions: [IconButton(tooltip: 'act', onPressed: () {}, icon: const Icon(Icons.edit_outlined))],
            children: _rows(30),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text(title), findsOneWidget);
      expect(tester.widget<Text>(find.text(title)).style!.fontSize, 30);
      expect(find.bySemanticsLabel(title), findsOneWidget);
      expect(tester.getSemantics(find.bySemanticsLabel(title)), containsSemantics(isHeader: true));
      final large = _sizeOf(tester, find.text(title));
      final start = tester.getRect(find.text(title));
      expect(look.rtl ? 360 - start.right : start.left, moreOrLessEquals(16));
      for (final target in [find.byType(AppBackButton), find.widgetWithIcon(IconButton, Icons.edit_outlined)]) {
        expect(tester.getSize(target).shortestSide, greaterThanOrEqualTo(48));
        expect(tester.getRect(target).top, greaterThanOrEqualTo(40));
      }

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -30));
      await tester.pump();
      expect(tester.getRect(find.text(title).first).height, lessThan(large), reason: 'it shrinks on the way');

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(title), findsOneWidget);
      expect(tester.widget<Text>(find.text(title)).style!.fontSize, 18);
      expect(find.bySemanticsLabel(title), findsOneWidget);
      expect(tester.getSemantics(find.bySemanticsLabel(title)), containsSemantics(isHeader: true));
      final bar = tester.getRect(find.text(title));
      expect(bar.top, greaterThanOrEqualTo(40));
      expect(bar.bottom, lessThanOrEqualTo(40 + 56));
      expect(find.byType(AppBackButton).hitTestable(), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 2000));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.text(title)).style!.fontSize, 30);
      handle.dispose();
    });

    testWidgets('${look.name}: a long title takes two lines, then is cut in the bar', (tester) async {
      smallPhone(tester, inset: 40);
      await tester.pumpWidget(
        lookHost(
          look,
          LargeTitlePage(title: longTitle, subtitle: look.text('التجويد', 'Tajwid'), back: true, children: _rows(30)),
        ),
      );
      expect(tester.takeException(), isNull);
      final large = tester.getRect(find.text(longTitle));
      expect(large.height, moreOrLessEquals(2 * 40 * 1.3, epsilon: 2));
      expect(large.left, greaterThanOrEqualTo(16));
      expect(large.right, lessThanOrEqualTo(344));
      final subtitle = tester.getRect(find.text(look.text('التجويد', 'Tajwid')));
      expect(subtitle.top, greaterThanOrEqualTo(large.bottom));

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
      final bar = tester.widget<Text>(find.text(longTitle));
      expect(bar.maxLines, 1);
      expect(bar.overflow, TextOverflow.ellipsis);
      expect(tester.getSize(find.text(longTitle)).height, lessThan(40));
      expect(find.text(look.text('التجويد', 'Tajwid')), findsNothing);
    });
  }

  final ar = looks.first;

  testWidgets('without buttons the title starts 32 below the status bar', (tester) async {
    smallPhone(tester, textScale: 1, inset: 40);
    await tester.pumpWidget(lookHost(ar, LargeTitlePage(title: 'المزيد', children: _rows(2))));
    expect(tester.getRect(find.text('المزيد')).top, 72);
    expect(tester.getRect(find.text('row 0')).top, 128);
  });

  testWidgets('pull to refresh works on a short page', (tester) async {
    var n = 0;
    await tester.pumpWidget(
      lookHost(ar, LargeTitlePage(title: 'المزيد', onRefresh: () async => n++, children: _rows(1))),
    );
    await tester.fling(find.text('row 0'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(n, 1);
  });

  testWidgets('it takes slivers and passes the button and the bar on', (tester) async {
    await tester.pumpWidget(
      lookHost(
        ar,
        LargeTitlePage(
          title: 'المزيد',
          floatingActionButton: const Text('fab'),
          bottomNavigationBar: const Text('bar'),
          slivers: const [SliverFillRemaining(hasScrollBody: false, child: Center(child: Text('empty')))],
        ),
      ),
    );
    for (final t in ['fab', 'bar', 'empty']) {
      expect(find.text(t), findsOneWidget);
    }
  });

  testWidgets('the content is capped on a wide screen', (tester) async {
    smallPhone(tester, textScale: 1, size: const Size(1400, 900));
    await tester.pumpWidget(lookHost(ar, LargeTitlePage(title: 'المزيد', children: _rows(3))));
    final rect = tester.getRect(find.byType(CustomScrollView));
    expect(rect.width, AppSize.pageMaxWidth);
    expect(rect.center.dx, 700);
  });

  testWidgets('ensureVisible brings a row out from under the bar', (tester) async {
    smallPhone(tester, inset: 40);
    await tester.pumpWidget(lookHost(ar, LargeTitlePage(title: 'المزيد', back: true, children: _rows(30))));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    final hidden = find.text('row 9', skipOffstage: false);
    await tester.ensureVisible(hidden);
    await tester.pumpAndSettle();
    expect(tester.getRect(hidden).top, greaterThanOrEqualTo(96));
  });

  testWidgets('a line parts the bar from the content that is under it', (tester) async {
    smallPhone(tester, inset: 40);
    final picture = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: picture,
        child: lookHost(ar, LargeTitlePage(title: 'المزيد', back: true, children: _rows(30))),
      ),
    );
    BorderSide line() => (tester
            .widget<Material>(find.ancestor(of: find.byType(AppBackButton), matching: find.byType(Material)).first)
            .shape! as Border)
        .bottom;
    expect(line(), BorderSide.none);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(line().color, ar.palette.line);
    // And it is seen, at the lower edge of the bar.
    final seen = await tester.runAsync(() async {
      final image = await (picture.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      final bytes = (await image.toByteData())!;
      final at = (95 * image.width + 180) * 4;
      return Color.fromARGB(255, bytes.getUint8(at), bytes.getUint8(at + 1), bytes.getUint8(at + 2));
    });
    expect(seen, ar.palette.line);
  });

  for (final look in looks) {
    testWidgets('${look.name}: halfway, a long title is not under the buttons', (tester) async {
      for (final title in [
        look.text('حلقة عبد الرحمن بن عبد العزيز للتحفيظ', 'Abdurrahman ibn Abdulaziz memorisation'),
        look.text('حلقة عمر بن الخطاب', 'Omar ibn al-Khattab'),
        look.text('يوسف', 'Youcef'),
      ]) {
        smallPhone(tester, textScale: 1, inset: 40);
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        await tester.pumpWidget(
          lookHost(
            look,
            LargeTitlePage(
              key: ValueKey(title),
              title: title,
              back: true,
              controller: scroll,
              actions: [
                for (final icon in [Icons.edit_outlined, Icons.more_vert])
                  IconButton(onPressed: () {}, icon: Icon(icon)),
              ],
              children: _rows(30),
            ),
          ),
        );
        final large = find.byWidgetPredicate((w) => w is Text && w.data == title && w.style!.fontSize == 30);
        final range = tester.getRect(large).bottom + 16 - 96;
        for (final part in [0.0, 0.25, 0.5, 0.7]) {
          scroll.jumpTo(range * part);
          await tester.pump();
          // What is seen of it: its box within the clip around it.
          final clip = tester.getRect(find.ancestor(of: large, matching: find.byType(ClipRect)).first);
          final seen = tester.getRect(large).intersect(clip);
          expect(seen.isEmpty, isFalse, reason: '$title at $part');
          for (final button in find.byType(IconButton).evaluate()) {
            final glyph = tester.getRect(find.descendant(of: find.byWidget(button.widget), matching: find.byType(Icon)));
            expect(seen.overlaps(glyph), isFalse, reason: '$title at $part: $seen on $glyph');
          }
        }
      }
    });
  }

  testWidgets('no second inset for the navigation bar over a bar of its own', (tester) async {
    smallPhone(tester, textScale: 1);
    tester.view.padding = const FakeViewPadding(bottom: 34);
    double contentHeight() {
      final view = tester.state<ScrollableState>(find.byType(Scrollable)).position;
      return view.maxScrollExtent + view.viewportDimension;
    }

    Widget page(Widget? bar) => lookHost(
      ar,
      LargeTitlePage(title: 'المزيد', bottomNavigationBar: bar, children: _rows(30)),
    );
    await tester.pumpWidget(page(null));
    final plain = contentHeight();
    await tester.pumpWidget(page(const SizedBox(height: 80)));
    expect(contentHeight(), plain - 34);
  });

  testWidgets('the way back is one chevron, mirrored, with its label on Android', (tester) async {
    for (final look in looks) {
      await tester.pumpWidget(lookHost(look, LargeTitlePage(title: 't', back: true, children: _rows(1))));
      final icon = tester.widget<Icon>(find.descendant(of: find.byType(AppBackButton), matching: find.byType(Icon)));
      expect(icon.icon, Icons.chevron_left);
      expect(icon.icon!.matchTextDirection, isTrue);
      final label = MaterialLocalizations.of(tester.element(find.byType(AppBackButton))).backButtonTooltip;
      expect(icon.semanticLabel, defaultTargetPlatform == TargetPlatform.android ? label : isNull);
    }
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));
}
