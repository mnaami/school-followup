import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/institutions/data/institutions_repository.dart';
import '../../features/notifications/data/notifications_repository.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../ui/tokens.dart';
import '../ui/unread_badge.dart';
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
      bottomNavigationBar: DecoratedBox(
        key: const Key('bottomBarEdge'),
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(border: Border(top: context.colors.cardSide)),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: _labelScale(context, [for (final t in tabs) tabLabel(t, l)]),
          child: NavigationBar(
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
        ),
      ),
    );
  }

  /// How far the labels may grow (1.3 at most, as in Material) before the
  /// longest one breaks inside a word; a hair under 1 for «Notifications» in
  /// bold on a 360 dp phone.
  double _labelScale(BuildContext context, List<String> labels) {
    var widest = 1.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: AppType.tab.copyWith(fontWeight: FontWeight.w600)),
        textDirection: Directionality.of(context),
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    final room = MediaQuery.sizeOf(context).width / labels.length;
    return ((room - 1) / widest).clamp(0.9, 1.3);
  }

  Widget _destination(AppLocalizations l, ShellTab t, {int unread = 0}) {
    Widget icon = Icon(tabIcon(t));
    if (unread > 0) {
      icon = UnreadBadge(key: const Key('unreadBadge'), count: unread, child: icon);
    }
    return NavigationDestination(key: Key('tab-${t.name}'), icon: icon, label: tabLabel(t, l));
  }
}

/// The tabs' navigators in an [IndexedStack], like
/// `StatefulShellRoute.indexedStack`, except that the classes and members
/// branches of a previous institution are dropped: after a switch they are
/// not kept offstage, still watching the old institution's providers. A tab
/// tap `go`es to the chosen institution's location, so they are rebuilt then.
class ShellBranchStack extends ConsumerStatefulWidget {
  const ShellBranchStack({super.key, required this.currentIndex, required this.children});

  final int currentIndex;
  final List<Widget> children;

  @override
  ConsumerState<ShellBranchStack> createState() => _ShellBranchStackState();
}

class _ShellBranchStackState extends ConsumerState<ShellBranchStack> {
  static final _perInstitution = {ShellTab.classes.index, ShellTab.members.index};

  /// The institution each per-institution branch was last shown for.
  final Map<int, String?> _shownFor = {};

  @override
  Widget build(BuildContext context) {
    final iid = ref.watch(currentInstitutionProvider);
    final current = widget.currentIndex;
    if (_perInstitution.contains(current)) _shownFor[current] = iid;
    return IndexedStack(
      index: current,
      children: [
        for (final (i, child) in widget.children.indexed)
          if (i == current || !_perInstitution.contains(i) || _shownFor[i] == iid)
            Offstage(
              offstage: i != current,
              child: TickerMode(enabled: i == current, child: child),
            )
          else
            const SizedBox.shrink(),
      ],
    );
  }
}
