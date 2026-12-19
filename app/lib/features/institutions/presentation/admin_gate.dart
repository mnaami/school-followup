import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/problem_mapper.dart';
import '../../../l10n/app_localizations.dart';
import '../data/institutions_repository.dart';

/// Shows [builder] only to admins of institution [iid]; others get a
/// "not allowed" page (the backend enforces 403 regardless).
class AdminGate extends ConsumerWidget {
  const AdminGate({super.key, required this.iid, required this.title, required this.builder});

  final String iid;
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
        appBar: AppBar(title: Text(title)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: LoadError(error: e, onRetry: () => ref.invalidate(institutionsProvider)),
      ),
      data: (r) => r.contains(Role.ADMIN)
          ? builder(context)
          : Scaffold(
              appBar: AppBar(title: Text(title)),
              body: Center(child: Text(l.notAllowed, key: const Key('notAllowed'))),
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
    return Center(
      key: const Key('loadError'),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(mapProblem(error, l).general ?? l.genericError, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(key: const Key('retry'), onPressed: onRetry, child: Text(l.retry)),
          ],
        ),
      ),
    );
  }
}
