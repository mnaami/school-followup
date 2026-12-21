import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/format_percent.dart';
import '../../../core/ui/progress_bars.dart';
import '../../../core/ui/riwaya_badge.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../../roster/data/roster_repository.dart' show classesProvider, isoDate;
import '../data/progress_repository.dart';
import 'rating_pill.dart';
import '../../../core/ui/app_back_button.dart';

class ClassOverviewPage extends ConsumerWidget {
  const ClassOverviewPage({super.key, required this.iid, required this.cid});

  final String iid;
  final String cid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rows = ref.watch(classOverviewProvider(iid, cid));
    final levels =
        ref.watch(progressRatingLevelsProvider(iid)).value ??
        const <RatingLevelResponse>[];
    final className = ref
        .watch(classesProvider(iid))
        .value
        ?.where((c) => c.id == cid)
        .firstOrNull
        ?.name;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          className == null
              ? l.overviewTitle
              : '${l.overviewTitle} — $className',
        ),
      ),
      body: rows.when(
        loading: () => const SkeletonList(),
        error: (e, _) => LoadError(
          error: e,
          onRetry: () => ref.invalidate(classOverviewProvider(iid, cid)),
        ),
        data: (list) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(classOverviewProvider(iid, cid));
            try {
              await ref.read(classOverviewProvider(iid, cid).future);
            } catch (_) {
              // the page shows the error state itself
            }
          },
          child: list.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpace.xxl),
                      child: Center(
                        child: Text(
                          l.studentsEmpty,
                          key: const Key('overviewEmpty'),
                        ),
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpace.md),
                  itemCount: list.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpace.sm),
                  itemBuilder: (_, i) =>
                      _OverviewRow(iid: iid, entry: list[i], levels: levels),
                ),
        ),
      ),
    );
  }
}

class _OverviewRow extends StatelessWidget {
  const _OverviewRow({
    required this.iid,
    required this.entry,
    required this.levels,
  });

  final String iid;
  final OverviewEntry entry;
  final List<RatingLevelResponse> levels;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final warn = entry.absentStreak >= 2;
    final streakText = warn
        ? l.overviewStreakAbsent(entry.absentStreak)
        : l.overviewStreakPresent(entry.attendanceStreak);
    final last = entry.lastResult;
    final small = AppType.bodySmall.copyWith(color: AppColors.textSecondary);
    return Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.rowAll,
        side: BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('overviewRow-${entry.studentId}'),
        onTap: () => context.push('/i/$iid/students/${entry.studentId}'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.minTouch),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${entry.firstName} ${entry.lastName}',
                        style: AppType.titleMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    RiwayaBadge.fromApi(entry.riwaya.name),
                    if (entry.needsRevisionCount > 0) ...[
                      const SizedBox(width: AppSpace.sm),
                      StatusPill(
                        key: Key('revisionBadge-${entry.studentId}'),
                        label: l.overviewRevisionCount(
                          entry.needsRevisionCount,
                        ),
                        tone: PillTone.warn,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpace.sm),
                Row(
                  children: [
                    Expanded(
                      child: AppProgressBar(value: entry.percent.toDouble()),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Text(
                      formatPercent(entry.percent.toDouble(), l),
                      style: AppType.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                if (entry.reached != null) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    entry.reached!.label,
                    style: quranTextStyle(context).merge(AppType.quranLabel),
                  ),
                ],
                const SizedBox(height: AppSpace.xs),
                Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: AppSpace.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (last?.ratingLabel != null)
                      RatingPill(
                        label: last!.ratingLabel!,
                        level: findLevel(levels, label: last.ratingLabel),
                      ),
                    Text(
                      last != null
                          ? isoDate(last.date.toDateTime())
                          : l.overviewNoResult,
                      style: small,
                    ),
                    Text(
                      streakText,
                      style: warn
                          ? AppType.labelMedium.copyWith(color: AppColors.warn)
                          : small,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
