import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/confirm_logout.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';

/// Shown when the session could not be restored for want of a connection.
class OfflinePage extends ConsumerWidget {
  const OfflinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(authControllerProvider).isLoading;
    return Scaffold(
      appBar: AppBar(title: Text(l.offlineTitle)),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EmptyState(
                icon: Icons.wifi_off,
                title: l.offlineBody,
                actionLabel: l.offlineRetry,
                actionKey: const Key('offlineRetry'),
                onAction: busy
                    ? null
                    : () => ref.read(authControllerProvider.notifier).restore(),
              ),
              TextButton(
                key: const Key('offlineLogout'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
                ),
                onPressed: busy ? null : () => confirmLogout(context, ref),
                child: Text(l.logout),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
