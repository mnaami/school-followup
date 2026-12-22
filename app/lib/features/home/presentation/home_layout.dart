import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/outbox/outbox_badge.dart';
import '../../../core/ui/format_date.dart';
import '../../../core/ui/format_percent.dart';
import '../../../core/ui/home_header.dart';
import '../../../core/ui/kpi_card.dart';
import '../../../core/ui/quick_action.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';

/// A home's page: [header] full width from the top of the screen (it runs
/// under the status bar), then [children] one under the other, at most
/// [AppSize.pageMaxWidth] wide. Pulled down, it calls [onRefresh]; the
/// indicator comes out under the status bar, over the header.
class HomeScroll extends StatelessWidget {
  const HomeScroll({super.key, this.header, required this.children, required this.onRefresh});

  final Widget? header;
  final List<Widget> children;
  final RefreshCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return RefreshIndicator(
      onRefresh: onRefresh,
      edgeOffset: header == null ? 0 : padding.top,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        // No top padding: the header fills the status bar itself.
        padding: EdgeInsets.only(top: header == null ? AppSpace.lg : 0, bottom: AppSpace.xl + padding.bottom),
        children: [
          ?header,
          for (final child in children) HomeColumn(child: child),
        ],
      ),
    );
  }
}

/// One part of a home's column: the screen's margins, and centered on a wide
/// screen.
class HomeColumn extends StatelessWidget {
  const HomeColumn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSize.pageMaxWidth),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
          child: child,
        ),
      ),
    ),
  );
}

/// The header of a teacher or admin home: the person and the institution
/// (tapped: the institutions, to switch), the settings (admins) at the start,
/// the unsent saves and the notifications with their unread count at the end.
/// Both sides take the same room, so the pill stays in the middle.
class StaffHomeHeader extends ConsumerWidget {
  const StaffHomeHeader({
    super.key,
    required this.iid,
    required this.name,
    required this.subtitle,
    required this.isAdmin,
    required this.unread,
    this.figure,
    this.figureLabel,
    this.actions = const [],
  });

  static const bellKey = Key('homeBell');
  static const settingsKey = Key('homeSettings');

  final String iid;
  final String name;
  final String subtitle;
  final bool isAdmin;
  final int unread;
  final String? figure;
  final String? figureLabel;
  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // Two buttons at the end while saves wait: as much room at the start.
    final side = (outboxBadgeShown(ref) ? 2 : 1) * AppSize.minTouch;
    return HomeHeader(
      name: name,
      subtitle: subtitle,
      // «المزيد» offers every staff member the institutions, to switch.
      onTap: () => context.push('/institutions'),
      start: SizedBox(
        width: side,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: isAdmin
              ? HeaderIconButton(
                  key: settingsKey,
                  icon: Icons.tune,
                  label: l.settingsTitle,
                  onPressed: () => context.push('/i/$iid/settings'),
                )
              : null,
        ),
      ),
      end: SizedBox(
        width: side,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [const HeaderOutboxBadge(), HomeBellButton(unread: unread)],
          ),
        ),
      ),
      figure: figure,
      figureLabel: figureLabel,
      actions: actions,
    );
  }
}

/// The notifications on a home header, with the [unread] count that came with
/// the home (the bottom bar's count is read from it too).
class HomeBellButton extends StatelessWidget {
  const HomeBellButton({super.key = StaffHomeHeader.bellKey, required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    return HeaderIconButton(
      icon: Icons.notifications_outlined,
      label: AppLocalizations.of(context).notificationsBellLabel(unread),
      unread: unread,
      // A tab of the shell: `go`, never `push`.
      onPressed: () => context.go('/notifications'),
    );
  }
}

/// [OutboxBadge] in the header's colors: nothing while nothing waits.
class HeaderOutboxBadge extends StatelessWidget {
  const HeaderOutboxBadge({super.key});

  @override
  Widget build(BuildContext context) => IconButtonTheme(
    data: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: context.colors.onHeader)),
    child: const OutboxBadge(onHeader: true),
  );
}

/// The 7-day attendance figure: the rate as a whole percent or «—», and
/// the change from the previous week in whole points when both are known.
KpiFigure attendanceFigure(AppLocalizations l, num? rate, {num? previous, bool withDelta = false}) {
  String? delta;
  var tone = KpiTone.neutral;
  if (withDelta && rate != null && previous != null) {
    final points = ((rate - previous) * 100).round();
    delta = l.percentValue('${points.abs()}');
    tone = points > 0
        ? KpiTone.up
        : points < 0
        ? KpiTone.down
        : KpiTone.neutral;
  }
  return KpiFigure(
    label: l.homeKpiAttendance7d,
    value: rate == null ? l.noValue : formatPercent(rate.toDouble(), l, decimals: 0),
    delta: delta,
    deltaTone: tone,
  );
}

/// The API's date-only value as a local calendar day.
DateTime dayOf(Date d) => d.toDateTime();

/// «الثلاثاء» for [d].
String weekdayName(DateTime d, AppLocalizations l) => weekdayLabel(d.weekday, l);

/// «الثلاثاء 22 ديسمبر».
String dayLine(DateTime d, AppLocalizations l) => l.homeDayLine(weekdayName(d, l), d.day, monthName(d, l));

/// «ديسمبر» for [d].
String monthName(DateTime d, AppLocalizations l) => switch (d.month) {
  1 => l.monthJanuary,
  2 => l.monthFebruary,
  3 => l.monthMarch,
  4 => l.monthApril,
  5 => l.monthMay,
  6 => l.monthJune,
  7 => l.monthJuly,
  8 => l.monthAugust,
  9 => l.monthSeptember,
  10 => l.monthOctober,
  11 => l.monthNovember,
  _ => l.monthDecember,
};

/// Between the header and the first section.
const homeHeaderGap = SizedBox(height: AppSpace.lg);

/// Vertical gap between home sections.
const homeSectionGap = SizedBox(height: AppSpace.xl);

/// Vertical gap between rows of a section.
const homeRowGap = SizedBox(height: AppSpace.sm);
