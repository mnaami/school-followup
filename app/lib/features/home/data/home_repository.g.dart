// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The teacher and admin home of institution [iid], with the unread count.

@ProviderFor(staffHome)
const staffHomeProvider = StaffHomeFamily._();

/// The teacher and admin home of institution [iid], with the unread count.

final class StaffHomeProvider
    extends
        $FunctionalProvider<
          AsyncValue<HomeResponse>,
          HomeResponse,
          FutureOr<HomeResponse>
        >
    with $FutureModifier<HomeResponse>, $FutureProvider<HomeResponse> {
  /// The teacher and admin home of institution [iid], with the unread count.
  const StaffHomeProvider._({
    required StaffHomeFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'staffHomeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$staffHomeHash();

  @override
  String toString() {
    return r'staffHomeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<HomeResponse> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<HomeResponse> create(Ref ref) {
    final argument = this.argument as String;
    return staffHome(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StaffHomeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$staffHomeHash() => r'af3e95a0f9ffdbaddc30b48de0e3fc28f7c38e6b';

/// The teacher and admin home of institution [iid], with the unread count.

final class StaffHomeFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<HomeResponse>, String> {
  const StaffHomeFamily._()
    : super(
        retry: null,
        name: r'staffHomeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The teacher and admin home of institution [iid], with the unread count.

  StaffHomeProvider call(String iid) =>
      StaffHomeProvider._(argument: iid, from: this);

  @override
  String toString() => r'staffHomeProvider';
}

/// The parent home: one card per linked child, the latest notifications and
/// the unread count.

@ProviderFor(parentHome)
const parentHomeProvider = ParentHomeProvider._();

/// The parent home: one card per linked child, the latest notifications and
/// the unread count.

final class ParentHomeProvider
    extends
        $FunctionalProvider<
          AsyncValue<ParentHomeResponse>,
          ParentHomeResponse,
          FutureOr<ParentHomeResponse>
        >
    with
        $FutureModifier<ParentHomeResponse>,
        $FutureProvider<ParentHomeResponse> {
  /// The parent home: one card per linked child, the latest notifications and
  /// the unread count.
  const ParentHomeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'parentHomeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$parentHomeHash();

  @$internal
  @override
  $FutureProviderElement<ParentHomeResponse> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ParentHomeResponse> create(Ref ref) {
    return parentHome(ref);
  }
}

String _$parentHomeHash() => r'cead91c67dfe6e4276a562c18f73d8fb1145dae2';
