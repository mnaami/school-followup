import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../../../core/ui/format_number.dart';
import '../../../core/ui/format_percent.dart';
import '../../../core/ui/grouped_card.dart';
import '../../../core/ui/initial_avatar.dart';
import '../../../core/ui/progress_bars.dart';
import '../../../core/ui/riwaya_badge.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../../roster/data/roster_repository.dart' show isoDate;
import 'hizb_map.dart';
import 'history_timeline.dart';

/// A student's progress, read-only, as in the approved picture: the progress
/// card (initial, total, percent and target bars), the facts (reached, next,
/// riwaya, 30-day attendance), then the hizb map, the revision list and the
/// recent sessions. Shared by the staff student page and the parent's child
/// page, which put it under their large title; private notes only appear with
/// [showPrivateNotes] (staff).
class ProgressView extends StatelessWidget {
  const ProgressView({
    super.key,
    required this.name,
    required this.progress,
    required this.history,
    required this.onRetryHistory,
    this.levels = const [],
    this.showPrivateNotes = false,
    this.today,
  });

  final String name;
  final ProgressResponse progress;

  /// Entries and attendance; loads (and may fail) apart from [progress].
  final AsyncValue<TimelineHistory> history;
  final VoidCallback onRetryHistory;

  /// Rating levels, for chip colours (empty: neutral chips).
  final List<RatingLevelResponse> levels;
  final bool showPrivateNotes;

  /// Today's calendar day, for the history's relative day headers and the
  /// 30-day attendance.
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = progress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProgressCard(name: name, progress: p),
        const SizedBox(height: AppSpace.lg),
        _Facts(progress: p, history: history.value, today: today),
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
    );
  }
}

/// The ground and outline of a card.
class ProgressCardBox extends StatelessWidget {
  const ProgressCardBox({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.card,
    shape: RoundedRectangleBorder(
      borderRadius: AppRadius.cardAll,
      side: context.colors.cardSide,
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

/// «الحفظ الكلي» with the student's initial and «N من 60 حزبًا», then the
/// percent and, when set, the target as bars.
class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.name, required this.progress});

  final String name;
  final ProgressResponse progress;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final p = progress;
    final hizbCount = p.hizbs.length;
    return ProgressCardBox(
      key: const Key('totalHizbs'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                InitialAvatar(name),
                const SizedBox(width: AppSpace.lg),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpace.md,
                    children: [
                      Text(
                        l.progressTotal,
                        style: AppType.rowTitle.copyWith(color: c.ink),
                      ),
                      Text(
                        l.hizbOfTotal(
                          formatHizb(p.percent.toDouble() * hizbCount),
                          hizbCount,
                        ),
                        style: AppType.rowText.copyWith(color: c.inkSoft),
                      ),
                    ],
                  ),
                ),
              ],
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
          ],
        ),
      ),
    );
  }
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
                  style: AppType.rowText.copyWith(
                    color: context.colors.inkSoft,
                  ),
                ),
              ),
              Text(
                formatPercent(value, l),
                style: AppType.label.copyWith(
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

/// The facts under the progress: label over value, one per row.
class _Facts extends StatelessWidget {
  const _Facts({required this.progress, required this.history, this.today});

  final ProgressResponse progress;
  final TimelineHistory? history;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final h = history;
    final attendance = h == null || today == null
        ? null
        : attendanceLast30(h.attendance, today!);
    return GroupedCard(
      discs: false,
      children: [
        _Fact(
          key: const Key('factReached'),
          label: l.progressReached,
          range: progress.reached?.label,
          fallback: l.progressNothingYet,
        ),
        _Fact(
          key: const Key('factNext'),
          label: l.progressNext,
          range: progress.nextNew?.label,
          fallback: l.progressNothingYet,
        ),
        _Fact(
          key: const Key('factRiwaya'),
          label: l.riwayaLabel,
          value: Align(
            alignment: AlignmentDirectional.centerStart,
            child: RiwayaBadge.fromApi(progress.riwaya.name),
          ),
        ),
        _Fact(
          key: const Key('factAttendance'),
          label: l.classAttendance30,
          fallback: attendance == null
              ? l.noValue
              : formatPercent(attendance, l, decimals: 0),
          tag: h != null && absentLastTwo(h.attendance)
              ? StatusPill(label: l.followUpPillAbsent, tone: PillTone.bad)
              : null,
        ),
      ],
    );
  }
}

/// One fact: its label over a Quranic [range] (in the Quran font), a [value]
/// widget, or the plain [fallback]; a [tag] at the end.
class _Fact extends StatelessWidget {
  const _Fact({
    super.key,
    required this.label,
    this.range,
    this.value,
    this.fallback,
    this.tag,
  });

  final String label;
  final String? range;
  final Widget? value;
  final String? fallback;
  final Widget? tag;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppType.rowText.copyWith(color: c.inkSoft)),
                const SizedBox(height: AppSpace.xs),
                if (range != null)
                  Text(
                    range!,
                    style: quranTextStyle(context, color: c.ink).merge(AppType.range),
                  )
                else
                  value ??
                      Text(
                        fallback ?? '',
                        style: AppType.rowTitle.copyWith(color: c.ink),
                      ),
              ],
            ),
          ),
          if (tag != null) ...[
            const SizedBox(width: AppSpace.md),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width / 2),
              child: tag,
            ),
          ],
        ],
      ),
    );
  }
}

/// Attended (present or late) over counted (absent too; excused left out) in
/// the 30 days that end [today], as the server counts a class's
/// «الحضور (30 يومًا)»; null when nothing was counted.
double? attendanceLast30(List<TimelineAttendance> all, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  final from = day.subtract(const Duration(days: 29));
  var attended = 0;
  var counted = 0;
  for (final a in all) {
    final d = a.date.toDateTime();
    final date = DateTime(d.year, d.month, d.day);
    if (date.isBefore(from) || date.isAfter(day)) continue;
    switch (a.status) {
      case TimelineAttendanceStatus.present || TimelineAttendanceStatus.late:
        attended++;
        counted++;
      case TimelineAttendanceStatus.absent:
        counted++;
      case TimelineAttendanceStatus.excused:
        break;
    }
  }
  return counted == 0 ? null : attended / counted;
}

/// The two most recent sessions on record were both missed: the «غياب» tag.
bool absentLastTwo(List<TimelineAttendance> all) {
  final sorted = [...all]..sort((a, b) => b.date.compareTo(a.date));
  return sorted.length >= 2 &&
      sorted.take(2).every((a) => a.status == TimelineAttendanceStatus.absent);
}

class _Revision extends StatelessWidget {
  const _Revision({required this.items});

  final List<RevisionDto> items;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l.revisionTitle),
        const SizedBox(height: AppSpace.sm),
        if (items.isEmpty)
          Text(l.revisionEmpty, style: AppType.rowText.copyWith(color: c.inkSoft))
        else
          GroupedCard(
            discs: false,
            children: [
              for (final r in items)
                Padding(
                  key: Key('revision-${r.fromIdx}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: AppSpace.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.label,
                              style: quranTextStyle(context, color: c.ink).merge(AppType.quranLabel),
                            ),
                            Text(
                              l.revisionSince(isoDate(r.since.toDateTime())),
                              style: AppType.rowText.copyWith(color: c.inkSoft),
                            ),
                          ],
                        ),
                      ),
                      if (r.weak) ...[
                        const SizedBox(width: AppSpace.md),
                        StatusPill(label: l.weakMarker, tone: PillTone.bad),
                      ],
                    ],
                  ),
                ),
            ],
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
