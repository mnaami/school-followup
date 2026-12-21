import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/theme.dart';
import 'package:school_followup/core/ui/app_list_row.dart';
import 'package:school_followup/core/ui/format_date.dart';
import 'package:school_followup/core/ui/format_number.dart';
import 'package:school_followup/core/ui/initial_avatar.dart';
import 'package:school_followup/core/ui/kpi_card.dart';
import 'package:school_followup/core/ui/progress_bars.dart';
import 'package:school_followup/core/ui/section_header.dart';
import 'package:school_followup/core/ui/states.dart';
import 'package:school_followup/core/ui/status_pill.dart';
import 'package:school_followup/core/ui/sticky_action_bar.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

final l = lookupAppLocalizations(const Locale('ar'));

Widget host(Widget child, {Widget? bottom}) => MaterialApp(
  locale: const Locale('ar'),
  theme: buildTheme(AppPalette.day, Brightness.light),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child, bottomNavigationBar: bottom),
);

void main() {
  testWidgets('kpiCardShowsLabelValueDelta', (t) async {
    await t.pumpWidget(host(const KpiCard(
      label: 'حصص',
      value: '128',
      delta: '+4',
      deltaTone: KpiTone.up,
    )));
    expect(find.text('حصص'), findsOneWidget);
    expect(find.text('128'), findsOneWidget);
    expect(find.text('▲ +4'), findsOneWidget);
    final delta = t.widget<Text>(find.text('▲ +4'));
    expect(delta.style?.color, AppPalette.day.ok);
  });

  testWidgets('highlightedKpiIsPrimaryWithWhiteText', (t) async {
    await t.pumpWidget(host(const KpiCard(
      label: 'حصص',
      value: '128',
      highlighted: true,
    )));
    final box = t.widget<Material>(
      find.descendant(of: find.byType(KpiCard), matching: find.byType(Material)).first,
    );
    expect(box.color, AppPalette.day.accent);
    expect(t.widget<Text>(find.text('128')).style?.color, Colors.white);
  });

  testWidgets('kpiCardFitsAt360', (t) async {
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(host(GridView.count(
      crossAxisCount: 2,
      padding: const EdgeInsets.all(AppSpace.lg),
      mainAxisSpacing: AppSpace.md,
      crossAxisSpacing: AppSpace.md,
      childAspectRatio: 1.6,
      children: List.generate(
        4,
        (_) => const KpiCard(label: 'حصص مسجّلة اليوم', value: '128'),
      ),
    )));
    expect(t.takeException(), isNull);
  });

  testWidgets('pillTonesUseTokenPairs', (t) async {
    final pairs = {
      PillTone.ok: (AppPalette.day.ok, AppPalette.day.okSoft),
      PillTone.warn: (AppPalette.day.warn, AppPalette.day.warnSoft),
      PillTone.bad: (AppPalette.day.bad, AppPalette.day.badSoft),
      PillTone.muted: (AppPalette.day.inkSoft, AppPalette.day.cardSoft),
    };
    for (final e in pairs.entries) {
      await t.pumpWidget(host(StatusPill(label: 'x', tone: e.key)));
      expect(t.widget<Text>(find.text('x')).style?.color, e.value.$1);
      final deco = t.widget<DecoratedBox>(
        find.descendant(of: find.byType(StatusPill), matching: find.byType(DecoratedBox)).first,
      );
      expect((deco.decoration as ShapeDecoration).color, e.value.$2);
    }
  });

  testWidgets('listRowShowsInitialAvatarAndEllipsizesLongTitle', (t) async {
    final title = 'ع' * 60;
    await t.pumpWidget(host(Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: 300,
        child: AppListRow(avatarText: 'أحمد', title: title, subtitle: 'فرعي'),
      ),
    )));
    expect(t.takeException(), isNull);
    expect(find.byType(InitialAvatar), findsOneWidget);
    expect(find.text('أ'), findsOneWidget);
    final text = t.widget<Text>(find.text(title));
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(t.getSize(find.byType(AppListRow)).height, greaterThanOrEqualTo(56));
  });

  testWidgets('sectionHeaderActionFires', (t) async {
    var n = 0;
    await t.pumpWidget(host(SectionHeader(
      title: 'قسم',
      actionLabel: l.seeAll,
      onAction: () => n++,
      actionKey: const Key('act'),
    )));
    await t.tap(find.byKey(const Key('act')));
    expect(n, 1);
  });

  testWidgets('progressBarFillsFromStartInRtl', (t) async {
    await t.pumpWidget(host(const Center(
      child: SizedBox(
        width: 200,
        child: AppProgressBar(key: Key('bar'), value: 0.25),
      ),
    )));
    final track = t.getRect(find.byKey(const Key('bar')));
    final fill = t.getRect(find.byKey(const Key('progressFill')));
    expect(fill.right, track.right);
    expect(fill.width, closeTo(50, 0.01));
  });

  testWidgets('segmentedBarClampsOverflow', (t) async {
    await t.pumpWidget(host(const Center(
      child: SizedBox(
        width: 200,
        child: SegmentedProgressBar(
          key: Key('seg'),
          segments: [
            ProgressSegment(0.7, PillTone.ok),
            ProgressSegment(0.6, PillTone.bad),
          ],
        ),
      ),
    )));
    expect(t.takeException(), isNull);
    final track = t.getRect(find.byKey(const Key('seg')));
    final first = t.getRect(find.byKey(const Key('segment-0')));
    final second = t.getRect(find.byKey(const Key('segment-1')));
    expect(first.right, track.right);
    expect(first.width, closeTo(140, 0.01));
    expect(second.width, closeTo(60, 0.01));
    expect(second.left, closeTo(track.left, 0.01));
  });

  testWidgets('emptyStateActionFires', (t) async {
    var n = 0;
    await t.pumpWidget(host(EmptyState(
      icon: Icons.inbox,
      title: 'لا شيء',
      message: 'رسالة',
      actionLabel: 'أضف',
      onAction: () => n++,
      actionKey: const Key('empty-act'),
    )));
    expect(find.text('لا شيء'), findsOneWidget);
    await t.tap(find.byKey(const Key('empty-act')));
    expect(n, 1);
  });

  testWidgets('emptyStateBusyShowsSpinnerAndIgnoresTaps', (t) async {
    var n = 0;
    await t.pumpWidget(host(EmptyState(
      icon: Icons.wifi_off,
      title: 'لا اتصال',
      actionLabel: 'إعادة المحاولة',
      onAction: () => n++,
      actionKey: const Key('empty-act'),
      loading: true,
    )));
    expect(
      find.descendant(
        of: find.byKey(const Key('empty-act')),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('إعادة المحاولة'), findsOneWidget);
    await t.tap(find.byKey(const Key('empty-act')));
    expect(n, 0);
  });

  testWidgets('skeletonSettles', (t) async {
    await t.pumpWidget(host(const SkeletonList()));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel(l.loading), findsOneWidget);
  });

  testWidgets('errorStateRetryFires', (t) async {
    var n = 0;
    await t.pumpWidget(host(ErrorState(message: 'خطأ', onRetry: () => n++)));
    expect(find.text('خطأ'), findsOneWidget);
    await t.tap(find.byKey(const Key('retry')));
    expect(n, 1);
  });

  testWidgets('stickyBarIsAtLeast48AndKeepsLabelWhenBusy', (t) async {
    await t.pumpWidget(host(
      const SizedBox(),
      bottom: StickyActionBar(label: 'حفظ', onPressed: () {}, buttonKey: const Key('go')),
    ));
    expect(t.getSize(find.byKey(const Key('go'))).height, greaterThanOrEqualTo(48));
    await t.pumpWidget(host(
      const SizedBox(),
      bottom: StickyActionBar(label: 'حفظ', onPressed: () {}, busy: true, buttonKey: const Key('go')),
    ));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('حفظ'), findsOneWidget);
    expect(t.widget<FilledButton>(find.byKey(const Key('go'))).onPressed, isNull);
  });

  test('formatHizbDropsTrailingZero', () {
    expect(formatHizb(37.0), '37');
    expect(formatHizb(2.55), '2.6');
    expect(formatHizb(2.5), '2.5');
    expect(formatHizb(0), '0');
  });

  test('relativeDates', () {
    final today = DateTime(2026, 12, 20); // Sunday
    expect(formatRelativeDate(today, today, l), l.dateToday);
    expect(formatRelativeDate(DateTime(2026, 12, 19), today, l), l.dateYesterday);
    expect(formatRelativeDate(DateTime(2026, 12, 18), today, l), l.weekdayFriday);
    expect(formatRelativeDate(DateTime(2026, 12, 14), today, l), l.weekdayMonday);
    expect(formatRelativeDate(DateTime(2026, 12, 13), today, l), '2026-12-13');
  });
}
