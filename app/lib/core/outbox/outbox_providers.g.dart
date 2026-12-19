// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outbox_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(outboxStore)
const outboxStoreProvider = OutboxStoreProvider._();

final class OutboxStoreProvider
    extends $FunctionalProvider<OutboxStore, OutboxStore, OutboxStore>
    with $Provider<OutboxStore> {
  const OutboxStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outboxStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outboxStoreHash();

  @$internal
  @override
  $ProviderElement<OutboxStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OutboxStore create(Ref ref) {
    return outboxStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OutboxStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OutboxStore>(value),
    );
  }
}

String _$outboxStoreHash() => r'18716e1c29d97b50098a14f9af74883c744c1341';

/// The signed-in user's id, or null when signed out (or still restoring).

@ProviderFor(currentUserId)
const currentUserIdProvider = CurrentUserIdProvider._();

/// The signed-in user's id, or null when signed out (or still restoring).

final class CurrentUserIdProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The signed-in user's id, or null when signed out (or still restoring).
  const CurrentUserIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserIdHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return currentUserId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$currentUserIdHash() => r'77e9ec41f4480d95b0fbd8d9633159a502cb0985';

@ProviderFor(syncEngine)
const syncEngineProvider = SyncEngineProvider._();

final class SyncEngineProvider
    extends $FunctionalProvider<SyncEngine, SyncEngine, SyncEngine>
    with $Provider<SyncEngine> {
  const SyncEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncEngineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncEngineHash();

  @$internal
  @override
  $ProviderElement<SyncEngine> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncEngine create(Ref ref) {
    return syncEngine(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncEngine value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncEngine>(value),
    );
  }
}

String _$syncEngineHash() => r'd1cea13553bfa1d09f3c42d6918acef0fa2460e1';

/// Wires the sync triggers for the app's lifetime: app start, app resume,
/// connectivity regained and sign-in. (Enqueue and the engine's own wake-up
/// timer — the backoff, checked at least every 30 s while items are pending —
/// trigger it from inside the engine.) Read once from `main`.

@ProviderFor(outboxSync)
const outboxSyncProvider = OutboxSyncProvider._();

/// Wires the sync triggers for the app's lifetime: app start, app resume,
/// connectivity regained and sign-in. (Enqueue and the engine's own wake-up
/// timer — the backoff, checked at least every 30 s while items are pending —
/// trigger it from inside the engine.) Read once from `main`.

final class OutboxSyncProvider
    extends $FunctionalProvider<SyncEngine, SyncEngine, SyncEngine>
    with $Provider<SyncEngine> {
  /// Wires the sync triggers for the app's lifetime: app start, app resume,
  /// connectivity regained and sign-in. (Enqueue and the engine's own wake-up
  /// timer — the backoff, checked at least every 30 s while items are pending —
  /// trigger it from inside the engine.) Read once from `main`.
  const OutboxSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outboxSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outboxSyncHash();

  @$internal
  @override
  $ProviderElement<SyncEngine> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncEngine create(Ref ref) {
    return outboxSync(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncEngine value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncEngine>(value),
    );
  }
}

String _$outboxSyncHash() => r'49ed876730739fd5c174b19d74e3ed021978d94f';

/// The current user's outbox items, oldest save first.

@ProviderFor(outboxItems)
const outboxItemsProvider = OutboxItemsProvider._();

/// The current user's outbox items, oldest save first.

final class OutboxItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<OutboxItem>>,
          List<OutboxItem>,
          Stream<List<OutboxItem>>
        >
    with $FutureModifier<List<OutboxItem>>, $StreamProvider<List<OutboxItem>> {
  /// The current user's outbox items, oldest save first.
  const OutboxItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outboxItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outboxItemsHash();

  @$internal
  @override
  $StreamProviderElement<List<OutboxItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<OutboxItem>> create(Ref ref) {
    return outboxItems(ref);
  }
}

String _$outboxItemsHash() => r'261dca05a6e5699cec32f9cd04e0add17b96da71';

/// Saves not yet accepted by the server (pending or being sent).

@ProviderFor(pendingCount)
const pendingCountProvider = PendingCountProvider._();

/// Saves not yet accepted by the server (pending or being sent).

final class PendingCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Saves not yet accepted by the server (pending or being sent).
  const PendingCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return pendingCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$pendingCountHash() => r'f689a10719ace3ece4ab496abb8c9584e6507f6d';

/// Saves the server refused for good; they wait for the teacher to retry or discard.

@ProviderFor(failedItems)
const failedItemsProvider = FailedItemsProvider._();

/// Saves the server refused for good; they wait for the teacher to retry or discard.

final class FailedItemsProvider
    extends
        $FunctionalProvider<
          List<OutboxItem>,
          List<OutboxItem>,
          List<OutboxItem>
        >
    with $Provider<List<OutboxItem>> {
  /// Saves the server refused for good; they wait for the teacher to retry or discard.
  const FailedItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'failedItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$failedItemsHash();

  @$internal
  @override
  $ProviderElement<List<OutboxItem>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<OutboxItem> create(Ref ref) {
    return failedItems(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<OutboxItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<OutboxItem>>(value),
    );
  }
}

String _$failedItemsHash() => r'852b98744fb07a513b98980a69707f90d8850076';
