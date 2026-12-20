import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/confirm_logout.dart';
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
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48),
              const SizedBox(height: 16),
              Text(l.offlineBody, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('offlineRetry'),
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: busy ? null : () => ref.read(authControllerProvider.notifier).restore(),
                child: busy
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l.offlineRetry),
              ),
              const SizedBox(height: 8),
              TextButton(
                key: const Key('offlineLogout'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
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
