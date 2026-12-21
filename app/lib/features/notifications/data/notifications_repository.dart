import 'package:api_client/api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api.dart';
import '../../../core/auth/auth_controller.dart' show currentInstitutionProvider;
import '../../../core/outbox/outbox_providers.dart' show currentUserIdProvider;
import '../../home/data/home_repository.dart';

part 'notifications_repository.g.dart';

const notificationsPageSize = 30;

/// The loaded pages of the signed-in user's notifications, newest first.
@immutable
class NotificationsListState {
  const NotificationsListState({
    this.items = const [],
    this.hasMore = false,
    this.loadingMore = false,
  });

  final List<NotificationDto> items;
  final bool hasMore;
  final bool loadingMore;

  NotificationsListState copyWith({
    List<NotificationDto>? items,
    bool? hasMore,
    bool? loadingMore,
  }) => NotificationsListState(
    items: items ?? this.items,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

/// The unread badge count, which comes with the home call: the current
/// institution's staff home, else the parent home. It watches the signed-in
/// user's id (and so do the homes), so it is rebuilt — and never shows the
/// previous user's count — when the user changes on a shared device. There is
/// no timer: app resume, opening the inbox and pull-to-refresh invalidate the
/// home it reads ([refreshUnreadCount]).
@Riverpod(keepAlive: true)
Future<int> unreadCount(Ref ref) async {
  if (ref.watch(currentUserIdProvider) == null) return 0;
  final iid = ref.watch(currentInstitutionProvider);
  if (iid != null) {
    return (await ref.watch(staffHomeProvider(iid).future)).unreadNotifications;
  }
  return (await ref.watch(parentHomeProvider.future)).unreadNotifications;
}

/// Refetches the homes (only those in use are fetched again) and so the
/// unread count read from them.
void refreshUnreadCount(void Function(ProviderOrFamily provider) invalidate) {
  invalidate(staffHomeProvider);
  invalidate(parentHomeProvider);
  invalidate(unreadCountProvider);
}

/// The first page of notifications plus [loadMore].
@Riverpod(keepAlive: true)
class Notifications extends _$Notifications {
  /// Bumped by every [build] (first load, refresh, user change). A page
  /// fetched under an older generation is dropped; local read marks do not
  /// bump it, so they never lose an in-flight page.
  int _generation = 0;

  @override
  Future<NotificationsListState> build() async {
    _generation++;
    if (ref.watch(currentUserIdProvider) == null) {
      return const NotificationsListState();
    }
    final res = await ref
        .watch(apiClientProvider)
        .getNotificationsApi()
        .listMyNotifications(limit: notificationsPageSize);
    final items = res.data!.items.toList();
    return NotificationsListState(
      items: items,
      hasMore: items.length >= notificationsPageSize,
    );
  }

  /// Fetches the page after the last loaded item (`before` = its `createdAt`).
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null ||
        !current.hasMore ||
        current.loadingMore ||
        current.items.isEmpty) {
      return;
    }
    final generation = _generation;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final res = await ref
          .read(apiClientProvider)
          .getNotificationsApi()
          .listMyNotifications(
            before: current.items.last.createdAt.toUtc().toIso8601String(),
            limit: notificationsPageSize,
          );
      if (!ref.mounted || generation != _generation) return;
      final more = res.data!.items.toList();
      // Merge into the latest state: it may carry read marks applied while
      // the request was in flight.
      final latest = state.value ?? current;
      final known = {for (final n in latest.items) n.id};
      state = AsyncData(
        NotificationsListState(
          items: [
            ...latest.items,
            for (final n in more)
              if (!known.contains(n.id)) n,
          ],
          hasMore: more.length >= notificationsPageSize,
        ),
      );
    } catch (e) {
      debugPrint('Notifications: loading more failed: $e');
      if (ref.mounted && generation == _generation) {
        final latest = state.value ?? current;
        state = AsyncData(latest.copyWith(loadingMore: false));
      }
    }
  }

  /// Marks one notification read. The row flips at once; a failed call is
  /// logged and the next refresh shows the server's truth.
  Future<void> markRead(String id) async {
    _setReadLocally((n) => n.id == id);
    try {
      await ref
          .read(apiClientProvider)
          .getNotificationsApi()
          .markNotificationRead(id: id);
    } catch (e) {
      debugPrint('Notifications: marking $id read failed: $e');
    }
    if (ref.mounted) refreshUnreadCount(ref.invalidate);
  }

  Future<void> markAllRead() async {
    _setReadLocally((_) => true);
    try {
      await ref
          .read(apiClientProvider)
          .getNotificationsApi()
          .markAllNotificationsRead();
    } catch (e) {
      debugPrint('Notifications: marking all read failed: $e');
    }
    if (ref.mounted) refreshUnreadCount(ref.invalidate);
  }

  void _setReadLocally(bool Function(NotificationDto) test) {
    final current = state.value;
    if (current == null) return;
    final now = DateTime.now().toUtc();
    state = AsyncData(
      current.copyWith(
        items: [
          for (final n in current.items)
            if (n.readAt == null && test(n))
              n.rebuild((b) => b.readAt = now)
            else
              n,
        ],
      ),
    );
  }
}
