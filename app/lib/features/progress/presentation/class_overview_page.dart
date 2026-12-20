import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/format_percent.dart';
import '../../../core/ui/riwaya_badge.dart';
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
        loading: () => const Center(child: CircularProgressIndicator()),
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
                      padding: const EdgeInsets.all(48),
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
                  padding: const EdgeInsets.all(12),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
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
    final theme = Theme.of(context);
    final warn = entry.absentStreak >= 2;
    final streakText = warn
        ? l.overviewStreakAbsent(entry.absentStreak)
        : l.overviewStreakPresent(entry.attendanceStreak);
    final last = entry.lastResult;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        key: Key('overviewRow-${entry.studentId}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/i/$iid/students/${entry.studentId}'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${entry.firstName} ${entry.lastName}',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    RiwayaBadge.fromApi(entry.riwaya.name),
                    if (entry.needsRevisionCount > 0) ...[
                      const SizedBox(width: 8),
                      Badge(
                        key: Key('revisionBadge-${entry.studentId}'),
                        label: Text(
                          l.overviewRevisionCount(entry.needsRevisionCount),
                        ),
                        backgroundColor: AppColors.warn,
                        textColor: Colors.white,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: entry.percent.toDouble().clamp(0.0, 1.0),
                          minHeight: 8,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(formatPercent(entry.percent.toDouble(), l)),
                  ],
                ),
                if (entry.reached != null) ...[
                  const SizedBox(height: 6),
                  Text(entry.reached!.label, style: theme.textTheme.bodyMedium),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (last?.ratingLabel != null)
                      RatingPill(
                        label: last!.ratingLabel!,
                        level: findLevel(levels, label: last.ratingLabel),
                      ),
                    if (last != null)
                      Text(
                        isoDate(last.date.toDateTime()),
                        style: theme.textTheme.bodySmall,
                      )
                    else
                      Text(
                        l.overviewNoResult,
                        style: theme.textTheme.bodySmall,
                      ),
                    Text(
                      streakText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: warn
                            ? AppColors.warn
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: warn ? FontWeight.w600 : null,
                      ),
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
