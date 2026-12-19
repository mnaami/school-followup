import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/time/institution_today.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../data/notifications_repository.dart';

/// The server's day boundary for parents: Algeria.
const _zone = 'Africa/Algiers';

/// «اليوم», «أمس» or `yyyy-MM-dd`, judged on the Algiers calendar.
String relativeDate(AppLocalizations l, DateTime createdAt, DateTime nowUtc) {
  final today = institutionToday(_zone, nowUtc: nowUtc);
  final day = institutionToday(_zone, nowUtc: createdAt);
  final diff = today.difference(day).inDays;
  if (diff == 0) return l.dateToday;
  if (diff == 1) return l.dateYesterday;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${day.year}-${two(day.month)}-${two(day.day)}';
}

/// The parent's inbox: newest first, unread in bold with a dot.
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  late final AppLifecycleListener _lifecycle;

  void _refetch() => ref
    ..invalidate(notificationsProvider)
    ..invalidate(unreadCountProvider);

  @override
  void initState() {
    super.initState();
    // Opening the inbox refetches both. `ref` is not usable in initState, and
    // invalidating before the first build costs no extra request.
    ProviderScope.containerOf(context, listen: false)
      ..invalidate(notificationsProvider)
      ..invalidate(unreadCountProvider);
    _lifecycle = AppLifecycleListener(onResume: _refetch);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _pullToRefresh() async {
    _refetch();
    try {
      await ref.read(notificationsProvider.future);
    } catch (_) {
      // the page shows the error state itself
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final list = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.notificationsTitle),
        actions: [
          TextButton(
            key: const Key('markAllRead'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () =>
                ref.read(notificationsProvider.notifier).markAllRead(),
            child: Text(l.notificationsMarkAllRead),
          ),
        ],
      ),
      body: list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => LoadError(error: e, onRetry: _refetch),
        data: (s) => RefreshIndicator(
          onRefresh: _pullToRefresh,
          child: s.items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      l.notificationsEmpty,
                      key: const Key('notificationsEmpty'),
                      textAlign: TextAlign.center,
                    ),
                  ],
                )
              : NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.metrics.extentAfter < 300) {
                      ref.read(notificationsProvider.notifier).loadMore();
                    }
                    return false;
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: s.items.length + (s.loadingMore ? 1 : 0),
                    itemBuilder: (context, i) => i == s.items.length
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : _NotificationTile(item: s.items[i]),
                  ),
                ),
        ),
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.item});

  final NotificationDto item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final unread = item.readAt == null;
    final now = ref.watch(clockProvider)();
    return InkWell(
      key: Key('notification-${item.id}'),
      onTap: () {
        ref.read(notificationsProvider.notifier).markRead(item.id);
        // `go`, so the child page sits on the children list (its back target).
        context.go('/children/${item.studentId}');
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 16,
                child: unread
                    ? Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Container(
                          key: Key('unreadDot-${item.id}'),
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: unread
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      relativeDate(l, item.createdAt, now),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
