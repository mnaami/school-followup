import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../data/notifications_repository.dart';

/// The app-bar bell with the unread badge. Shown only for a parent
/// (`childrenCount > 0`) or anyone who has unread notifications. Refreshes
/// the count when the app resumes (there is no timer polling).
class NotificationsBell extends ConsumerStatefulWidget {
  const NotificationsBell({super.key});

  @override
  ConsumerState<NotificationsBell> createState() => _NotificationsBellState();
}

class _NotificationsBellState extends ConsumerState<NotificationsBell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(unreadCountProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider).value;
    final isParent = auth is SignedIn && auth.me.childrenCount > 0;
    final unread = ref.watch(unreadCountProvider).value ?? 0;
    if (!isParent && unread <= 0) return const SizedBox.shrink();
    final icon = unread > 0
        ? Badge(
            key: const Key('bellBadge'),
            label: Text(unread > 99 ? l.notificationsBadgeCapped : '$unread'),
            child: const Icon(Icons.notifications),
          )
        : const Icon(Icons.notifications_none);
    return Semantics(
      label: l.notificationsBellLabel(unread),
      button: true,
      excludeSemantics: true,
      child: IconButton(
        key: const Key('bell'),
        tooltip: l.notificationsTitle,
        icon: icon,
        onPressed: () => context.push('/notifications'),
      ),
    );
  }
}
