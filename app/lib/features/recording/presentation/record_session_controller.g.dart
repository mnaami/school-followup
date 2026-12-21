// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'record_session_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The recording page's state and actions for one class. The draft lives
/// here, so its session and entry ids survive rebuilds and every save.

@ProviderFor(RecordSession)
const recordSessionProvider = RecordSessionFamily._();

/// The recording page's state and actions for one class. The draft lives
/// here, so its session and entry ids survive rebuilds and every save.
final class RecordSessionProvider
    extends $AsyncNotifierProvider<RecordSession, RecordState> {
  /// The recording page's state and actions for one class. The draft lives
  /// here, so its session and entry ids survive rebuilds and every save.
  const RecordSessionProvider._({
    required RecordSessionFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'recordSessionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recordSessionHash();

  @override
  String toString() {
    return r'recordSessionProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  RecordSession create() => RecordSession();

  @override
  bool operator ==(Object other) {
    return other is RecordSessionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recordSessionHash() => r'624270e1c7c04792985adf10b17c55a9be8be8c1';

/// The recording page's state and actions for one class. The draft lives
/// here, so its session and entry ids survive rebuilds and every save.

final class RecordSessionFamily extends $Family
    with
        $ClassFamilyOverride<
          RecordSession,
          AsyncValue<RecordState>,
          RecordState,
          FutureOr<RecordState>,
          (String, String)
        > {
  const RecordSessionFamily._()
    : super(
        retry: null,
        name: r'recordSessionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The recording page's state and actions for one class. The draft lives
  /// here, so its session and entry ids survive rebuilds and every save.

  RecordSessionProvider call(String iid, String cid) =>
      RecordSessionProvider._(argument: (iid, cid), from: this);

  @override
  String toString() => r'recordSessionProvider';
}

/// The recording page's state and actions for one class. The draft lives
/// here, so its session and entry ids survive rebuilds and every save.

abstract class _$RecordSession extends $AsyncNotifier<RecordState> {
  late final _$args = ref.$arg as (String, String);
  String get iid => _$args.$1;
  String get cid => _$args.$2;

  FutureOr<RecordState> build(String iid, String cid);
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build(_$args.$1, _$args.$2);
    final ref = this.ref as $Ref<AsyncValue<RecordState>, RecordState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<RecordState>, RecordState>,
              AsyncValue<RecordState>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
