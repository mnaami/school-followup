// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The unread badge count. Both providers below watch the signed-in user's
/// id, so they are rebuilt — and never show the previous user's rows — when
/// the user changes on a shared device. There is no timer: they are refreshed
/// on app resume, on opening the inbox and on pull-to-refresh.

@ProviderFor(unreadCount)
const unreadCountProvider = UnreadCountProvider._();

/// The unread badge count. Both providers below watch the signed-in user's
/// id, so they are rebuilt — and never show the previous user's rows — when
/// the user changes on a shared device. There is no timer: they are refreshed
/// on app resume, on opening the inbox and on pull-to-refresh.

final class UnreadCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// The unread badge count. Both providers below watch the signed-in user's
  /// id, so they are rebuilt — and never show the previous user's rows — when
  /// the user changes on a shared device. There is no timer: they are refreshed
  /// on app resume, on opening the inbox and on pull-to-refresh.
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

String _$unreadCountHash() => r'aa7d15a40811e57aee28672ff7191f71af6c7e15';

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

String _$notificationsHash() => r'3cae092e4eabecbab67567c944b8e7d53061b1c8';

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
