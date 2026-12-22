import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/large_title_page.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../data/home_repository.dart';
import 'teacher_home.dart' show FollowUpRow;

/// Every student of the teacher's classes who needs follow-up.
class FollowUpPage extends ConsumerWidget {
  const FollowUpPage({super.key, required this.iid});

  final String iid;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(staffHomeProvider(iid));
    try {
      await ref.read(staffHomeProvider(iid).future);
    } catch (_) {
      // the page shows the error state itself
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final home = ref.watch(staffHomeProvider(iid));
    return LargeTitlePage(
      title: l.homeFollowUp,
      back: true,
      onRefresh: home.hasValue ? () => _refresh(ref) : null,
      slivers: home.when(
        loading: () => const [SliverToBoxAdapter(child: SkeletonList(shrinkWrap: true))],
        error: (e, _) => [
          SliverFillRemaining(
            hasScrollBody: false,
            child: LoadError(error: e, onRetry: () => ref.invalidate(staffHomeProvider(iid))),
          ),
        ],
        data: (h) {
          final items = h.teacher?.followUp.toList() ?? const [];
          return items.isEmpty
              ? [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(icon: Icons.check_circle_outline, title: l.followUpEmpty),
                  ),
                ]
              : [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.lg),
                    sliver: SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpace.sm),
                      itemBuilder: (_, i) => FollowUpRow(iid: iid, item: items[i]),
                    ),
                  ),
                ];
        },
      ),
    );
  }
}
