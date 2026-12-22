import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/home_header.dart';
import 'package:school_followup/core/ui/quick_action.dart';
import 'package:school_followup/core/ui/tokens.dart';

import '../../l10n/main_screens.dart' show loadUiFont;
import 'ui_matrix.dart';

Widget _full(Look look, {VoidCallback? onProfile, void Function(String)? onTap, bool long = false}) => HomeHeader(
  name: long
      ? look.text('عبد الرحمن عبد العزيز بن عبد القادر الجزائري', 'Abdurrahman Abdulaziz Abdulqadir El Djazairi')
      : look.text('أحمد بن يوسف', 'Ahmed Ben Youcef'),
  subtitle: long
      ? look.text('مسجد الإمام مالك بن أنس الكبير بحي السلام', 'The Great Mosque of Imam Malik ibn Anas, Essalam')
      : look.text('مسجد الإمام مالك', 'Imam Malik Mosque'),
  onTap: onProfile,
  start: HeaderIconButton(
    key: const Key('settings'),
    icon: Icons.tune,
    label: look.text('الإعدادات', 'Settings'),
    onPressed: () => onTap?.call('settings'),
  ),
  end: HeaderIconButton(
    key: const Key('bell'),
    icon: Icons.notifications_outlined,
    label: look.text('الإشعارات، 120 غير مقروءة', 'Notifications, 120 unread'),
    unread: 120,
    onPressed: () => onTap?.call('bell'),
  ),
  figure: long ? look.text('128 من 1200 حصة مسجّلة', '128 of 1200 sessions') : look.text('1 من 3', '1 of 3'),
  figureLabel: look.text('حصص مسجّلة اليوم', 'sessions recorded today'),
  actions: [
    for (final (i, label) in [
      look.text('تسجيل حصة', 'Record a session'),
      look.text('طالب جديد', 'New student'),
      look.text('المتابعة', 'Follow-up'),
      look.text('المزيد', 'More'),
    ].indexed)
      QuickAction(key: Key('action-$i'), icon: Icons.add, label: label, onTap: () => onTap?.call('$i')),
  ],
);

Widget _page(Widget header) => Scaffold(
  body: ListView(padding: EdgeInsets.zero, children: [header, const SizedBox(height: 900)]),
);

void main() {
  setUpAll(loadUiFont);

  for (final look in looks) {
    testWidgets('${look.name}: a full header with long names fits 360 dp at 1.3', (tester) async {
      smallPhone(tester, inset: 40);
      final taps = <String>[];
      await tester.pumpWidget(
        lookHost(look, _page(_full(look, long: true, onProfile: () => taps.add('pill'), onTap: taps.add))),
      );
      expect(tester.takeException(), isNull);

      final header = tester.getRect(find.byType(HomeHeader));
      expect(header.topLeft, Offset.zero, reason: 'the ground runs under the status bar');
      expect(header.width, 360);
      for (final key in ['settings', 'bell', 'action-0', 'action-1', 'action-2', 'action-3']) {
        final target = tester.getRect(find.byKey(Key(key)));
        expect(target.width, greaterThanOrEqualTo(48), reason: key);
        expect(target.height, greaterThanOrEqualTo(48), reason: key);
        expect(target.top, greaterThanOrEqualTo(40), reason: '$key is below the status bar');
        expect(target.left, greaterThanOrEqualTo(0));
        expect(target.right, lessThanOrEqualTo(360));
        await tester.tap(find.byKey(Key(key)));
      }
      expect(tester.getSize(find.byKey(HomeHeader.pillKey)).height, greaterThanOrEqualTo(48));
      await tester.tap(find.byKey(HomeHeader.pillKey));
      expect(taps, ['settings', 'bell', '0', '1', '2', '3', 'pill']);

      final widths = {for (var i = 0; i < 4; i++) tester.getSize(find.byKey(Key('action-$i'))).width};
      expect(widths, hasLength(1), reason: 'equal widths');
      // The figure is scaled down on one line.
      final figure = find.text(look.text('128 من 1200 حصة مسجّلة', '128 of 1200 sessions'));
      final seen = tester.getRect(figure);
      // Text edges carry floating-point noise that differs by platform.
      expect(seen.left, greaterThanOrEqualTo(16 - precisionErrorTolerance));
      expect(seen.right, lessThanOrEqualTo(344 + precisionErrorTolerance));
      expect(tester.widget<Text>(figure).maxLines, 1);
      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('${look.name}: start and end follow the direction', (tester) async {
      smallPhone(tester, textScale: 1);
      await tester.pumpWidget(lookHost(look, _page(_full(look, onProfile: () {}))));
      final settings = tester.getCenter(find.byKey(const Key('settings'))).dx;
      final bell = tester.getCenter(find.byKey(const Key('bell'))).dx;
      expect(settings > bell, look.rtl);
      final first = tester.getCenter(find.byKey(const Key('action-0'))).dx;
      final last = tester.getCenter(find.byKey(const Key('action-3'))).dx;
      expect(first > last, look.rtl);
      expect(tester.getCenter(find.byKey(HomeHeader.pillKey)).dx, moreOrLessEquals(180, epsilon: 1));
      final ground = tester.widget<DecoratedBox>(find.byKey(HomeHeader.groundKey)).decoration as BoxDecoration;
      expect((ground.gradient! as LinearGradient).colors, [look.palette.headerFrom, look.palette.headerTo]);
      expect(ground.borderRadius, const BorderRadius.vertical(bottom: Radius.circular(20)));
    });

    testWidgets('${look.name}: light status bar icons, given back on the next page', (tester) async {
      smallPhone(tester, inset: 40);
      await tester.pumpWidget(lookHost(look, _page(_full(look))));
      await tester.pumpAndSettle();
      final page = look.brightness == Brightness.dark ? Brightness.light : Brightness.dark;
      expect(SystemChrome.latestStyle!.statusBarIconBrightness, Brightness.light);
      expect(SystemChrome.latestStyle!.statusBarBrightness, Brightness.dark);
      expect(SystemChrome.latestStyle!.statusBarColor, Colors.transparent);
      expect(SystemChrome.latestStyle!.systemNavigationBarIconBrightness, page, reason: 'over the page');

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('next'))));
      await tester.pumpAndSettle();
      expect(SystemChrome.latestStyle!.statusBarIconBrightness, page);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(SystemChrome.latestStyle!.statusBarIconBrightness, Brightness.light);

      // Scrolled away, the page is behind the status bar.
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(SystemChrome.latestStyle!.statusBarIconBrightness, page);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }

  final ar = looks.first;

  testWidgets('screen readers hear buttons with their labels', (tester) async {
    final handle = tester.ensureSemantics();
    smallPhone(tester);
    await tester.pumpWidget(lookHost(ar, _page(_full(ar, onProfile: () {}))));
    expect(
      tester.getSemantics(find.byKey(HomeHeader.pillKey)),
      containsSemantics(label: 'أحمد بن يوسف\nمسجد الإمام مالك', isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('action-0'))),
      containsSemantics(label: 'تسجيل حصة', isButton: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel(RegExp('99')), findsNothing, reason: 'the count is in the button\'s own label');
    expect(find.bySemanticsLabel('1 من 3\nحصص مسجّلة اليوم'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('without a tap the pill has no chevron and is no button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(lookHost(ar, _page(const HomeHeader(name: 'أحمد', subtitle: 'ولي'))));
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(tester.getSemantics(find.byKey(HomeHeader.pillKey)), isNot(containsSemantics(isButton: true)));
    await tester.pumpWidget(lookHost(ar, _page(HomeHeader(name: 'أحمد', subtitle: 'ولي', onTap: () {}))));
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the compact header has neither figure, rule nor actions', (tester) async {
    smallPhone(tester);
    await tester.pumpWidget(lookHost(ar, _page(const HomeHeader(name: 'أحمد بن يوسف', subtitle: 'ولي أمر'))));
    expect(tester.takeException(), isNull);
    expect(find.byKey(HomeHeader.ruleKey), findsNothing);
    expect(find.byType(QuickAction), findsNothing);
    expect(tester.getSize(find.byType(HomeHeader)).height, lessThan(120));
  });

  testWidgets('on a wide screen the ground is full width, its content is not', (tester) async {
    smallPhone(tester, textScale: 1, size: const Size(1400, 900));
    await tester.pumpWidget(lookHost(ar, _page(_full(ar))));
    expect(tester.getSize(find.byKey(HomeHeader.groundKey)).width, 1400);
    final rule = tester.getRect(find.byKey(HomeHeader.ruleKey));
    expect(rule.width, lessThanOrEqualTo(AppSize.pageMaxWidth));
    expect(rule.center.dx, 700);
  });
}
