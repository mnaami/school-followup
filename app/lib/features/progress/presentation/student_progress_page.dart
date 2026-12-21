import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/time/institution_today.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../../roster/data/roster_repository.dart' show studentProvider;
import '../data/progress_repository.dart';
import 'history_timeline.dart';
import 'progress_view.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/ui/tokens.dart';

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
    return LargeTitlePage(
      title: name,
      back: true,
      actions: [
        IconButton(
          key: const Key('studentParents'),
          tooltip: l.parentsTitle,
          icon: const Icon(Icons.family_restroom),
          onPressed: () => context.push('/i/$iid/students/$sid/parents'),
        ),
      ],
      onRefresh: () => _refresh(ref),
      slivers: progress.when(
        loading: () => const [SliverToBoxAdapter(child: SkeletonList(shrinkWrap: true))],
        error: (e, _) => [
          SliverFillRemaining(
            hasScrollBody: false,
            child: LoadError(
              error: e,
              onRetry: () => ref.invalidate(studentProgressProvider(iid, sid)),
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
                history: ref.watch(studentHistoryProvider(iid, sid)).whenData(TimelineHistory.fromStaff),
                levels: ref.watch(progressRatingLevelsProvider(iid)).value ?? const [],
                showPrivateNotes: true,
                today: ref.watch(institutionTodayProvider(iid)).value,
                onRetryHistory: () => ref.invalidate(studentHistoryProvider(iid, sid)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
