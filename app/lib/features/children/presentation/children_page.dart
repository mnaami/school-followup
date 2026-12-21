import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/confirm_logout.dart';
import '../../../core/ui/page_width.dart';
import '../../../core/ui/states.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/data/home_repository.dart';
import '../../home/presentation/parent_home.dart';
import '../../institutions/data/institutions_repository.dart' show institutionsProvider;
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../../../core/ui/app_back_button.dart';

/// «أبنائي»: the parent home's child cards under their own app bar.
class ChildrenPage extends ConsumerWidget {
  const ChildrenPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final home = ref.watch(parentHomeProvider);
    final hasInstitutions = ref.watch(institutionsProvider).value?.isNotEmpty ?? false;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l.childrenTitle),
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
      ),
      body: PageWidth(child: home.when(
        loading: () => const SkeletonList(),
        error: (e, _) => LoadError(error: e, onRetry: () => ref.invalidate(parentHomeProvider)),
        data: (data) => ParentHomeView(data: data, showNotifications: false),
      )),
    );
  }
}
