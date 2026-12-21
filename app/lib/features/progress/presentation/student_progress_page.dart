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
import '../../../core/ui/app_back_button.dart';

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
        leading: const AppBackButton(),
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
        loading: () => const SkeletonList(),
        error: (e, _) => LoadError(
          error: e,
          onRetry: () => ref.invalidate(studentProgressProvider(iid, sid)),
        ),
        data: (p) => ProgressView(
          name: name,
          progress: p,
          history: ref
              .watch(studentHistoryProvider(iid, sid))
              .whenData(TimelineHistory.fromStaff),
          levels:
              ref.watch(progressRatingLevelsProvider(iid)).value ??
              const [],
          showPrivateNotes: true,
          today: ref.watch(institutionTodayProvider(iid)).value,
          onRefresh: () => _refresh(ref),
          onRetryHistory: () =>
              ref.invalidate(studentHistoryProvider(iid, sid)),
        ),
      ),
    );
  }
}
