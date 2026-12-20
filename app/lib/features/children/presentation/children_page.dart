import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/confirm_logout.dart';
import '../../../core/ui/riwaya_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/data/institutions_repository.dart' show institutionsProvider;
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../../notifications/presentation/notifications_bell.dart';
import '../../progress/presentation/progress_view.dart' show PercentBar;
import '../data/children_repository.dart';

/// The parent's home: one card per linked child. Read-only.
class ChildrenPage extends ConsumerWidget {
  const ChildrenPage({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(myChildrenProvider);
    try {
      await ref.read(myChildrenProvider.future);
    } catch (_) {
      // the page shows the error state itself
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final children = ref.watch(myChildrenProvider);
    final hasInstitutions = ref.watch(institutionsProvider).value?.isNotEmpty ?? false;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.childrenTitle),
        actions: [
          const NotificationsBell(),
          PopupMenuButton<String>(
            key: const Key('menu'),
            tooltip: l.menuTooltip,
            onSelected: (v) async {
              switch (v) {
                case 'institutions':
                  context.go('/institutions');
                case 'logout':
                  await confirmLogout(context, ref);
              }
            },
            itemBuilder: (_) => [
              if (hasInstitutions)
                PopupMenuItem(
                  value: 'institutions',
                  key: const Key('menuInstitutions'),
                  child: Text(l.myInstitutions),
                ),
              PopupMenuItem(value: 'logout', key: const Key('logout'), child: Text(l.logout)),
            ],
          ),
        ],
      ),
      body: children.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => LoadError(error: e, onRetry: () => ref.invalidate(myChildrenProvider)),
        data: (items) => RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(l.childrenEmpty, key: const Key('childrenEmpty'), textAlign: TextAlign.center),
                  ],
                )
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  children: [for (final c in items) _ChildCard(child: c)],
                ),
        ),
      ),
    );
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.child});

  final ChildSummaryDto child;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final className = child.className;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('child-${child.studentId}'),
        onTap: () => context.push('/children/${child.studentId}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('${child.firstName} ${child.lastName}', style: theme.textTheme.titleMedium),
                  ),
                  RiwayaBadge.fromApi(child.riwaya.name),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                className == null || className.isEmpty
                    ? child.institutionName
                    : l.childPlace(child.institutionName, className),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              PercentBar(label: l.progressPercentLabel, value: child.percent),
              const SizedBox(height: 8),
              Text(l.childReachedLine(child.reached?.label ?? l.progressNothingYet)),
            ],
          ),
        ),
      ),
    );
  }
}
