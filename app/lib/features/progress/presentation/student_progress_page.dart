import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/format_percent.dart';
import '../../../core/ui/riwaya_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../../roster/data/roster_repository.dart' show isoDate, studentProvider;
import '../data/progress_repository.dart';
import 'hizb_map.dart';
import 'history_timeline.dart';

class StudentProgressPage extends ConsumerWidget {
  const StudentProgressPage({super.key, required this.iid, required this.sid});

  final String iid;
  final String sid;

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(studentProgressProvider(iid, sid))
      ..invalidate(studentHistoryProvider(iid, sid))
      ..invalidate(studentProvider(iid, sid));
    try {
      await ref.read(studentProgressProvider(iid, sid).future);
    } catch (_) {
      // the page shows the error state itself
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final progress = ref.watch(studentProgressProvider(iid, sid));
    final student = ref.watch(studentProvider(iid, sid)).value;
    final name = student == null
        ? l.studentTitle
        : '${student.firstName} ${student.lastName}';
    return Scaffold(
      appBar: AppBar(
        title: Text(l.studentTitle),
        actions: [
          IconButton(
            key: const Key('studentParents'),
            tooltip: l.parentsTitle,
            icon: const Icon(Icons.family_restroom),
            onPressed: () => context.push('/i/$iid/students/$sid/parents'),
          ),
        ],
      ),
      body: progress.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => LoadError(
          error: e,
          onRetry: () => ref.invalidate(studentProgressProvider(iid, sid)),
        ),
        data: (p) => RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(name: name, riwaya: p.riwaya.name),
                const SizedBox(height: 16),
                _PercentBar(
                  key: const Key('percentBar'),
                  label: l.progressPercentLabel,
                  value: p.percent.toDouble(),
                ),
                if (p.targetPercent != null) ...[
                  const SizedBox(height: 12),
                  _PercentBar(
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
                _History(iid: iid, sid: sid),
              ],
            ),
          ),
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

class _PercentBar extends StatelessWidget {
  const _PercentBar({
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

class _History extends ConsumerWidget {
  const _History({required this.iid, required this.sid});

  final String iid;
  final String sid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(studentHistoryProvider(iid, sid));
    final levels =
        ref.watch(progressRatingLevelsProvider(iid)).value ??
        const <RatingLevelResponse>[];
    return history.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => SizedBox(
        height: 160,
        child: LoadError(
          error: e,
          onRetry: () => ref.invalidate(studentHistoryProvider(iid, sid)),
        ),
      ),
      data: (h) => HistoryTimeline(history: h, levels: levels),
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
