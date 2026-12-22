import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/time/institution_today.dart';
import '../../../core/ui/format_date.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../data/notifications_repository.dart';

/// The server's day boundary for parents: Algeria.
const _zone = 'Africa/Algiers';

/// «اليوم», «أمس» or `yyyy-MM-dd`, judged on the Algiers calendar.
String relativeDate(AppLocalizations l, DateTime createdAt, DateTime nowUtc) {
  final today = institutionToday(_zone, nowUtc: nowUtc);
  final day = institutionToday(_zone, nowUtc: createdAt);
  return formatRelativeDate(day, today, l, weekdays: false);
}

/// The parent's inbox: newest first, unread in bold with a dot, each in a
/// card of its own under a large title.
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  late final AppLifecycleListener _lifecycle;

  void _refetch() {
    ref.invalidate(notificationsProvider);
    refreshUnreadCount(ref.invalidate);
  }

  @override
  void initState() {
    super.initState();
    // Opening the inbox refetches both. `ref` is not usable in initState, and
    // invalidating before the first build costs no extra request.
    final container = ProviderScope.containerOf(context, listen: false)
      ..invalidate(notificationsProvider);
    refreshUnreadCount(container.invalidate);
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
    // Only offered when there is something to mark: an unread row, or unread
    // ones the server counts beyond the loaded pages.
    final loaded = list.value;
    final hasUnread =
        loaded != null &&
        (loaded.items.any((n) => n.readAt == null) ||
            (loaded.hasMore &&
                (ref.watch(unreadCountProvider).value ?? 0) > 0));
    final items = loaded?.items ?? const <NotificationDto>[];
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        // The page's own list only, not a scrollable inside it.
        if (n.depth == 0 && items.isNotEmpty && n.metrics.extentAfter < 300) {
          ref.read(notificationsProvider.notifier).loadMore();
        }
        return false;
      },
      child: LargeTitlePage(
        title: l.notificationsTitle,
        actions: [
          if (hasUnread)
            TextButton(
              key: const Key('markAllRead'),
              style: TextButton.styleFrom(
                minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
              ),
              onPressed: () =>
                  ref.read(notificationsProvider.notifier).markAllRead(),
              child: Text(l.notificationsMarkAllRead),
            ),
        ],
        onRefresh: list.hasValue ? _pullToRefresh : null,
        slivers: list.when(
          loading: () => const [SliverToBoxAdapter(child: SkeletonList(itemHeight: 88, shrinkWrap: true))],
          error: (e, _) => [
            SliverFillRemaining(hasScrollBody: false, child: LoadError(error: e, onRetry: _refetch)),
          ],
          data: (s) => s.items.isEmpty
              ? [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: KeyedSubtree(
                      key: const Key('notificationsEmpty'),
                      child: EmptyState(
                        icon: Icons.notifications_none,
                        title: l.notificationsEmpty,
                      ),
                    ),
                  ),
                ]
              : [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.lg),
                    sliver: SliverList.separated(
                      itemCount: s.items.length + (s.loadingMore ? 1 : 0),
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
                      itemBuilder: (context, i) => i == s.items.length
                          ? const LoadingMoreRow()
                          : _NotificationTile(item: s.items[i]),
                    ),
                  ),
                ],
        ),
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.item});

  final NotificationDto item;

  /// The unread dot.
  static const _dot = 10.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final unread = item.readAt == null;
    final now = ref.watch(clockProvider)();
    return Material(
      color: context.colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardAll,
        side: context.colors.cardSide,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('notification-${item.id}'),
        onTap: () {
          ref.read(notificationsProvider.notifier).markRead(item.id);
          // Pushed, so back returns to the notifications tab.
          context.push('/children/${item.studentId}');
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.minTouch),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The unread dot, in a column of its own so that read and
                // unread titles start at the same place.
                SizedBox(
                  width: _dot,
                  child: unread
                      ? Padding(
                          padding: const EdgeInsets.only(top: AppSpace.sm),
                          child: Container(
                            key: Key('unreadDot-${item.id}'),
                            width: _dot,
                            height: _dot,
                            decoration: BoxDecoration(
                              color: context.colors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: AppType.rowTitle.copyWith(
                          color: context.colors.ink,
                          fontWeight: unread
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        item.body,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.rowText.copyWith(
                          color: context.colors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        relativeDate(l, item.createdAt, now),
                        style: AppType.small.copyWith(
                          color: context.colors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
