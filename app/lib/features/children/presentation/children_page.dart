import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/confirm_logout.dart';
import '../../../core/time/institution_today.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/data/home_repository.dart';
import '../../home/presentation/parent_home.dart';
import '../../institutions/data/institutions_repository.dart' show institutionsProvider;
import '../../institutions/presentation/admin_gate.dart' show LoadError;

/// «أبنائي»: the parent home's child cards under their own large title.
class ChildrenPage extends ConsumerWidget {
  const ChildrenPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final home = ref.watch(parentHomeProvider);
    final hasInstitutions = ref.watch(institutionsProvider).value?.isNotEmpty ?? false;
    final now = ref.watch(clockProvider)().toLocal();
    final today = DateTime(now.year, now.month, now.day);
    return LargeTitlePage(
      title: l.childrenTitle,
      back: true,
      actions: [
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
      onRefresh: home.hasValue ? () => refreshParentHome(ref) : null,
      slivers: home.when(
        loading: () => const [SliverToBoxAdapter(child: SkeletonList(shrinkWrap: true))],
        error: (e, _) => [
          SliverFillRemaining(
            hasScrollBody: false,
            child: LoadError(error: e, onRetry: () => ref.invalidate(parentHomeProvider)),
          ),
        ],
        data: (data) => [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.xl),
            sliver: SliverList.list(children: childCards(l, data, today)),
          ),
        ],
      ),
    );
  }
}
