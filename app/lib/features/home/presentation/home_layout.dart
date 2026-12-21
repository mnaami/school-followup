import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';

import '../../../core/outbox/outbox_badge.dart';
import '../../../core/ui/app_logo.dart';
import '../../../core/ui/format_percent.dart';
import '../../../core/ui/kpi_card.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';

/// Room left under a home list so the last row clears the extended FAB.
const homeBottomPadding = AppSize.fabClearance;

/// The home's top: a small line (date, role), a big title and the logo.
/// Staff homes add the outbox badge (unsent and refused saves), as on the
/// classes page.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.overline, required this.title, this.showOutbox = false});

  final String overline;
  final String title;
  final bool showOutbox;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                overline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.titleLarge.copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
        if (showOutbox) const OutboxBadge(),
        const SizedBox(width: AppSpace.md),
        const AppLogo(size: AppSize.headerLogo),
      ],
    );
  }
}

/// KPI cards two per row, each row as tall as its tallest card.
class KpiGrid extends StatelessWidget {
  const KpiGrid({super.key, required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += 2) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpace.sm));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cards[i]),
              const SizedBox(width: AppSpace.sm),
              Expanded(child: i + 1 < cards.length ? cards[i + 1] : const SizedBox()),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

/// A 7-day attendance KPI: the rate as a whole percent or «—», and the
/// change from the previous week in whole points when both are known.
KpiCard attendanceKpi(AppLocalizations l, num? rate, {num? previous, bool withDelta = false}) {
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
  return KpiCard(
    label: l.homeKpiAttendance7d,
    value: rate == null ? l.noValue : formatPercent(rate.toDouble(), l, decimals: 0),
    delta: delta,
    deltaTone: tone,
  );
}

/// The API's date-only value as a local calendar day.
DateTime dayOf(Date d) => d.toDateTime();

/// «الثلاثاء» for [d].
String weekdayName(DateTime d, AppLocalizations l) => switch (d.weekday) {
  DateTime.monday => l.weekdayMonday,
  DateTime.tuesday => l.weekdayTuesday,
  DateTime.wednesday => l.weekdayWednesday,
  DateTime.thursday => l.weekdayThursday,
  DateTime.friday => l.weekdayFriday,
  DateTime.saturday => l.weekdaySaturday,
  _ => l.weekdaySunday,
};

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

/// Vertical gap between home sections.
const homeSectionGap = SizedBox(height: AppSpace.xl);

/// Vertical gap between rows of a section.
const homeRowGap = SizedBox(height: AppSpace.sm);
