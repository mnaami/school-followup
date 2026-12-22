import 'package:api_client/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/time/institution_today.dart';
import '../../../core/ui/states.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../../progress/presentation/history_timeline.dart';
import '../../progress/presentation/progress_view.dart';
import '../data/children_repository.dart';
import '../../home/data/home_repository.dart' show parentHomeProvider;
import '../../../core/ui/large_title_page.dart';
import '../../../core/ui/tokens.dart';

/// One child's progress for a parent: read-only, no private notes, no edit
/// actions. A 404 means the link was removed (or never existed).
class ChildPage extends ConsumerWidget {
  const ChildPage({super.key, required this.sid});

  final String sid;

  static DateTime _today(WidgetRef ref) {
    final now = ref.watch(clockProvider)().toLocal();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(childProgressProvider(sid))
      ..invalidate(childHistoryProvider(sid))
      ..invalidate(childAttendanceProvider(sid));
    try {
      await ref.read(childProgressProvider(sid).future);
    } catch (_) {
      // the page shows the error state itself
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final progress = ref.watch(childProgressProvider(sid));
    ChildSummaryDto? child;
    for (final c
        in ref.watch(myChildrenProvider).value ?? const <ChildSummaryDto>[]) {
      if (c.studentId == sid) child = c;
    }
    final name = child == null
        ? l.studentTitle
        : '${child.firstName} ${child.lastName}';
    return LargeTitlePage(
      title: name,
      back: true,
      onRefresh: () => _refresh(ref),
      slivers: progress.when(
        loading: () => const [SliverToBoxAdapter(child: SkeletonList(shrinkWrap: true))],
        error: (e, _) => [
          SliverFillRemaining(
            hasScrollBody: false,
            child: _isNotFound(e)
                ? const _Unlinked()
                : LoadError(
                    error: e,
                    onRetry: () => ref.invalidate(childProgressProvider(sid)),
                  ),
          ),
        ],
        data: (p) => [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.xl),
            sliver: SliverToBoxAdapter(
              child: ProgressView(
                name: name,
                progress: p,
                history: _timeline(
                  ref.watch(childHistoryProvider(sid)),
                  ref.watch(childAttendanceProvider(sid)),
                ),
                // A parent follows several institutions: the device's day.
                today: _today(ref),
                onRetryHistory: () => ref
                  ..invalidate(childHistoryProvider(sid))
                  ..invalidate(childAttendanceProvider(sid)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

bool _isNotFound(Object e) =>
    e is DioException && e.response?.statusCode == 404;

AsyncValue<TimelineHistory> _timeline(
  AsyncValue<List<ParentEntryDto>> entries,
  AsyncValue<List<ParentAttendanceDto>> attendance,
) {
  for (final v in [entries, attendance]) {
    if (v.hasError) {
      return AsyncError(v.error!, v.stackTrace ?? StackTrace.current);
    }
  }
  final e = entries.value;
  final a = attendance.value;
  if (e == null || a == null) return const AsyncLoading();
  return AsyncData(
    TimelineHistory(
      entries: [for (final x in e) TimelineEntry.fromParent(x)],
      attendance: [for (final x in a) TimelineAttendance.fromParent(x)],
    ),
  );
}

class _Unlinked extends ConsumerWidget {
  const _Unlinked();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return KeyedSubtree(
      key: const Key('childUnlinked'),
      child: EmptyState(
        icon: Icons.link_off,
        title: l.childUnlinked,
        actionLabel: l.backToChildren,
        actionKey: const Key('backToChildren'),
        onAction: () {
          // The list must drop the child that is gone.
          ref
            ..invalidate(myChildrenProvider)
            ..invalidate(parentHomeProvider);
          context.go('/children');
        },
      ),
    );
  }
}
