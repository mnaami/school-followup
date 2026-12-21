import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/format_number.dart';
import '../../../core/ui/format_percent.dart';
import '../../../core/ui/kpi_card.dart';
import '../../../core/ui/progress_bars.dart';
import '../../../core/ui/riwaya_badge.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../../roster/data/roster_repository.dart' show isoDate;
import 'hizb_map.dart';
import 'history_timeline.dart';

/// A student's progress, read-only: header, percent bars, reached / next,
/// hizb map, revision list and the history timeline. Shared by the staff
/// student page and the parent's child page; private notes only appear with
/// [showPrivateNotes] (staff).
class ProgressView extends StatelessWidget {
  const ProgressView({
    super.key,
    required this.name,
    required this.progress,
    required this.history,
    required this.onRefresh,
    required this.onRetryHistory,
    this.levels = const [],
    this.showPrivateNotes = false,
    this.today,
  });

  final String name;
  final ProgressResponse progress;

  /// Entries and attendance; loads (and may fail) apart from [progress].
  final AsyncValue<TimelineHistory> history;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetryHistory;

  /// Rating levels, for chip colours (empty: neutral chips).
  final List<RatingLevelResponse> levels;
  final bool showPrivateNotes;

  /// Today's calendar day, for the history's relative day headers.
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = progress;
    final hizbCount = p.hizbs.length;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(name: name, riwaya: p.riwaya.name),
            const SizedBox(height: AppSpace.lg),
            KpiCard(
              key: const Key('totalHizbs'),
              label: l.progressTotal,
              value: l.hizbOfTotal(
                formatHizb(p.percent.toDouble() * hizbCount),
                hizbCount,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            PercentBar(
              key: const Key('percentBar'),
              label: l.progressPercentLabel,
              value: p.percent.toDouble(),
            ),
            if (p.targetPercent != null) ...[
              const SizedBox(height: AppSpace.md),
              PercentBar(
                key: const Key('targetBar'),
                label: l.progressTargetLabel,
                value: p.targetPercent!.toDouble(),
                secondary: true,
              ),
            ],
            const SizedBox(height: AppSpace.lg),
            _Labelled(
              l.progressReached,
              p.reached?.label,
              fallback: l.progressNothingYet,
            ),
            _Labelled(
              l.progressNext,
              p.nextNew?.label,
              fallback: l.progressNothingYet,
            ),
            const SizedBox(height: AppSpace.xl),
            HizbMap(hizbs: p.hizbs.toList()),
            const SizedBox(height: AppSpace.xl),
            _Revision(items: weakFirst(p.needsRevision)),
            const SizedBox(height: AppSpace.xl),
            SectionHeader(title: l.recentSessions),
            history.when(
              loading: () => const SkeletonList(itemCount: 3, shrinkWrap: true),
              error: (e, _) => SizedBox(
                height: AppSize.errorBlock,
                child: LoadError(error: e, onRetry: onRetryHistory),
              ),
              data: (h) => HistoryTimeline(
                history: h,
                levels: levels,
                showPrivateNotes: showPrivateNotes,
                today: today,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.riwaya});

  final String name;
  final String riwaya;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          name,
          style: AppType.titleLarge.copyWith(color: context.colors.ink),
        ),
      ),
      RiwayaBadge.fromApi(riwaya),
    ],
  );
}

class PercentBar extends StatelessWidget {
  const PercentBar({
    super.key,
    required this.label,
    required this.value,
    this.secondary = false,
  });

  final String label;
  final double value;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: label,
      value: formatPercent(value, l),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppType.bodyMedium.copyWith(
                    color: context.colors.inkSoft,
                  ),
                ),
              ),
              Text(
                formatPercent(value, l),
                style: AppType.labelLarge.copyWith(
                  color: context.colors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          AppProgressBar(
            value: value,
            color: secondary ? context.colors.gold : context.colors.accent,
          ),
        ],
      ),
    );
  }
}

/// «title: range»; the range in the Quran font, [fallback] in the UI font
/// when there is none.
class _Labelled extends StatelessWidget {
  const _Labelled(this.title, this.range, {required this.fallback});

  final String title;
  final String? range;
  final String fallback;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title: ',
          style: AppType.labelLarge.copyWith(color: context.colors.inkSoft),
        ),
        Expanded(
          child: range == null
              ? Text(fallback)
              : Text(
                  range!,
                  style: quranTextStyle(context).merge(AppType.quranLabel),
                ),
        ),
      ],
    ),
  );
}

class _Revision extends StatelessWidget {
  const _Revision({required this.items});

  final List<RevisionDto> items;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l.revisionTitle),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.xs),
            child: Text(l.revisionEmpty),
          ),
        for (final r in items)
          ListTile(
            key: Key('revision-${r.fromIdx}'),
            contentPadding: EdgeInsets.zero,
            title: Text(
              r.label,
              style: quranTextStyle(context).merge(AppType.quranLabel),
            ),
            subtitle: Text(l.revisionSince(isoDate(r.since.toDateTime()))),
            trailing: r.weak
                ? StatusPill(label: l.weakMarker, tone: PillTone.bad)
                : null,
          ),
      ],
    );
  }
}

/// Weak items first; within each group the server's order is kept
/// (an index tiebreak, because `List.sort` is not guaranteed stable).
List<RevisionDto> weakFirst(Iterable<RevisionDto> items) {
  final indexed = items.toList().asMap().entries.toList()
    ..sort((a, b) {
      final w = (b.value.weak ? 1 : 0) - (a.value.weak ? 1 : 0);
      return w != 0 ? w : a.key.compareTo(b.key);
    });
  return [for (final e in indexed) e.value];
}
