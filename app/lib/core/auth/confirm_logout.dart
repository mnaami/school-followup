import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../outbox/outbox_providers.dart';
import 'auth_controller.dart';

/// Signs out, first warning when this user still has unsent sessions on the
/// device (pending, being sent, failed or unreadable). Those stay on the
/// device and are only sent when the same user signs in here again. Every
/// logout entry point goes through this helper. [AuthController.logout] first
/// removes this device's push token (best effort, bounded), while the session
/// is still valid, so the next user of a shared device never gets this
/// user's notifications.
Future<void> confirmLogout(BuildContext context, WidgetRef ref) async {
  // Signed in: this user's items. Offline (the session could not be restored,
  // so no user id is known): every user's items, the conservative count.
  final userId = ref.read(currentUserIdProvider);
  var unsent = 0;
  var unknown = false;
  try {
    final snapshot = await ref.read(outboxStoreProvider).read(userId: userId);
    unsent = snapshot.items.length + snapshot.unreadable;
  } catch (e) {
    debugPrint('Outbox: cannot count unsent sessions before logout: $e');
    unknown = true;
  }
  if (unsent > 0 || unknown) {
    if (!context.mounted) return;
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(unknown ? l.logoutUnknownTitle : l.logoutUnsentTitle),
        content: Text(unknown ? l.logoutUnknownBody : l.logoutUnsentBody(unsent)),
        actions: [
          TextButton(
            key: const Key('logoutStay'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            key: const Key('logoutAnyway'),
            style: TextButton.styleFrom(foregroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.logoutAnyway),
          ),
        ],
      ),
    );
    if (ok != true) return;
  }
  await ref.read(authControllerProvider.notifier).logout();
}
