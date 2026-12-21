// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The unread badge count, which comes with the home call: the current
/// institution's staff home, else the parent home. It watches the signed-in
/// user's id (and so do the homes), so it is rebuilt — and never shows the
/// previous user's count — when the user changes on a shared device. There is
/// no timer: app resume, opening the inbox and pull-to-refresh invalidate the
/// home it reads ([refreshUnreadCount]).

@ProviderFor(unreadCount)
const unreadCountProvider = UnreadCountProvider._();

/// The unread badge count, which comes with the home call: the current
/// institution's staff home, else the parent home. It watches the signed-in
/// user's id (and so do the homes), so it is rebuilt — and never shows the
/// previous user's count — when the user changes on a shared device. There is
/// no timer: app resume, opening the inbox and pull-to-refresh invalidate the
/// home it reads ([refreshUnreadCount]).

final class UnreadCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// The unread badge count, which comes with the home call: the current
  /// institution's staff home, else the parent home. It watches the signed-in
  /// user's id (and so do the homes), so it is rebuilt — and never shows the
  /// previous user's count — when the user changes on a shared device. There is
  /// no timer: app resume, opening the inbox and pull-to-refresh invalidate the
  /// home it reads ([refreshUnreadCount]).
  const UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return unreadCount(ref);
  }
}

String _$unreadCountHash() => r'5b7c2398ed17f4738208cf054b31a31ba9435c53';

/// The first page of notifications plus [loadMore].

@ProviderFor(Notifications)
const notificationsProvider = NotificationsProvider._();

/// The first page of notifications plus [loadMore].
final class NotificationsProvider
    extends $AsyncNotifierProvider<Notifications, NotificationsListState> {
  /// The first page of notifications plus [loadMore].
  const NotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationsHash();

  @$internal
  @override
  Notifications create() => Notifications();
}

String _$notificationsHash() => r'39704c25308ddc4b3c1a607ed381ce782cb99413';

/// The first page of notifications plus [loadMore].

abstract class _$Notifications extends $AsyncNotifier<NotificationsListState> {
  FutureOr<NotificationsListState> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref =
        this.ref
            as $Ref<AsyncValue<NotificationsListState>, NotificationsListState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<NotificationsListState>,
                NotificationsListState
              >,
              AsyncValue<NotificationsListState>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
