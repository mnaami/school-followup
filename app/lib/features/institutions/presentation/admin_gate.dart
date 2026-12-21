import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_back_button.dart';
import '../../../core/ui/problem_mapper.dart';
import '../../../core/ui/states.dart';
import '../../../l10n/app_localizations.dart';
import '../data/institutions_repository.dart';

/// Shows [builder] only to admins of institution [iid]; others get a
/// "not allowed" page (the backend enforces 403 regardless).
class AdminGate extends ConsumerWidget {
  const AdminGate({super.key, required this.iid, required this.title, required this.builder, this.detail = false});

  final String iid;

  /// A detail page outside the tab bar: its app bar gets [AppBackButton].
  final bool detail;
  final String title;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final roles = ref.watch(rolesForProvider(iid));
    // A reload (e.g. after a member edit) keeps the page, and what was typed in it.
    return roles.when(
      skipLoadingOnReload: true,
      loading: () => Scaffold(
        appBar: AppBar(leading: detail ? const AppBackButton() : null, title: Text(title)),
        body: const SkeletonList(),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(leading: detail ? const AppBackButton() : null, title: Text(title)),
        body: LoadError(error: e, onRetry: () => ref.invalidate(institutionsProvider)),
      ),
      data: (r) => r.contains(Role.ADMIN)
          ? builder(context)
          : Scaffold(
              appBar: AppBar(leading: detail ? const AppBackButton() : null, title: Text(title)),
              body: KeyedSubtree(
                key: const Key('notAllowed'),
                child: EmptyState(icon: Icons.lock_outline, title: l.notAllowed),
              ),
            ),
    );
  }
}

/// A load failure with a retry action.
class LoadError extends StatelessWidget {
  const LoadError({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ErrorState(
      message: mapProblem(error, l).general ?? l.genericError,
      onRetry: onRetry,
    );
  }
}
