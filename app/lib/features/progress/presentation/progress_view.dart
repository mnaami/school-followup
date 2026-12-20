import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/format_percent.dart';
import '../../../core/ui/riwaya_badge.dart';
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = progress;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(name: name, riwaya: p.riwaya.name),
            const SizedBox(height: 16),
            PercentBar(
              key: const Key('percentBar'),
              label: l.progressPercentLabel,
              value: p.percent.toDouble(),
            ),
            if (p.targetPercent != null) ...[
              const SizedBox(height: 12),
              PercentBar(
                key: const Key('targetBar'),
                label: l.progressTargetLabel,
                value: p.targetPercent!.toDouble(),
                secondary: true,
              ),
            ],
            const SizedBox(height: 16),
            _Labelled(
              l.progressReached,
              p.reached?.label ?? l.progressNothingYet,
            ),
            _Labelled(
              l.progressNext,
              p.nextNew?.label ?? l.progressNothingYet,
            ),
            const SizedBox(height: 16),
            HizbMap(hizbs: p.hizbs.toList()),
            const SizedBox(height: 24),
            _Revision(items: weakFirst(p.needsRevision)),
            const SizedBox(height: 24),
            Text(
              l.historyTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            history.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SizedBox(
                height: 160,
                child: LoadError(error: e, onRetry: onRetryHistory),
              ),
              data: (h) => HistoryTimeline(
                history: h,
                levels: levels,
                showPrivateNotes: showPrivateNotes,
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
        child: Text(name, style: Theme.of(context).textTheme.headlineSmall),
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
    final scheme = Theme.of(context).colorScheme;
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
              Expanded(child: Text(label)),
              Text(
                formatPercent(value, l),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              minHeight: 10,
              color: secondary ? scheme.tertiary : scheme.primary,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

class _Labelled extends StatelessWidget {
  const _Labelled(this.title, this.value);

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$title: ', style: Theme.of(context).textTheme.labelLarge),
        Expanded(child: Text(value)),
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
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.revisionTitle, style: theme.textTheme.titleMedium),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(l.revisionEmpty),
          ),
        for (final r in items)
          ListTile(
            key: Key('revision-${r.fromIdx}'),
            contentPadding: EdgeInsets.zero,
            title: Text(r.label),
            subtitle: Text(l.revisionSince(isoDate(r.since.toDateTime()))),
            trailing: r.weak
                ? Chip(
                    label: Text(l.weakMarker),
                    backgroundColor: theme.colorScheme.errorContainer,
                    labelStyle: TextStyle(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  )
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
