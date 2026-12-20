import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/institutions/data/institutions_repository.dart';
import '../../features/notifications/data/notifications_repository.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../ui/tokens.dart';
import 'shell_tabs.dart';

/// The bottom navigation around the top-level destinations: the tabs of the
/// user's roles, with the unread badge on «الإشعارات». The badge count is
/// refreshed when the app resumes (there is no timer polling).
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => refreshUnreadCount(ref.invalidate));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // While restoring or signed out the shell's page (the splash) stands alone.
    if (ref.watch(authControllerProvider).value is! SignedIn) return widget.navigationShell;

    final l = AppLocalizations.of(context);
    final iid = ref.watch(currentInstitutionProvider);
    final roles = ref.watch(currentRolesProvider).value ?? const {};
    final tabs = tabsFor(roles: roles, hasInstitution: iid != null);
    final current = ShellTab.values[widget.navigationShell.currentIndex];
    final selected = tabs.indexOf(current);
    final unread = ref.watch(unreadCountProvider).value ?? 0;

    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: NavigationBar(
        height: AppSize.bottomBar,
        selectedIndex: selected < 0 ? 0 : selected,
        onDestinationSelected: (i) => context.go(tabLocation(tabs[i], iid)),
        destinations: [
          for (final (i, t) in tabs.indexed)
            t == ShellTab.notifications
                ? Semantics(
                    label: l.notificationsBellLabel(unread),
                    button: true,
                    selected: i == selected,
                    excludeSemantics: true,
                    onTap: () => context.go(tabLocation(t, iid)),
                    child: _destination(l, t, unread: unread),
                  )
                : _destination(l, t),
        ],
      ),
    );
  }

  Widget _destination(AppLocalizations l, ShellTab t, {int unread = 0}) {
    Widget icon = Icon(tabIcon(t));
    if (unread > 0) {
      icon = Badge(
        key: const Key('unreadBadge'),
        label: Text(unread > 99 ? l.notificationsBadgeCapped : '$unread'),
        child: icon,
      );
    }
    return NavigationDestination(key: Key('tab-${t.name}'), icon: icon, label: tabLabel(t, l));
  }
}
