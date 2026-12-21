// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'children_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The children the signed-in user is linked to as a parent.

@ProviderFor(myChildren)
const myChildrenProvider = MyChildrenProvider._();

/// The children the signed-in user is linked to as a parent.

final class MyChildrenProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChildSummaryDto>>,
          List<ChildSummaryDto>,
          FutureOr<List<ChildSummaryDto>>
        >
    with
        $FutureModifier<List<ChildSummaryDto>>,
        $FutureProvider<List<ChildSummaryDto>> {
  /// The children the signed-in user is linked to as a parent.
  const MyChildrenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myChildrenProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myChildrenHash();

  @$internal
  @override
  $FutureProviderElement<List<ChildSummaryDto>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ChildSummaryDto>> create(Ref ref) {
    return myChildren(ref);
  }
}

String _$myChildrenHash() => r'dd55c41e03fc9e40f6e28f160dd2e44faee05133';

@ProviderFor(childProgress)
const childProgressProvider = ChildProgressFamily._();

final class ChildProgressProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProgressResponse>,
          ProgressResponse,
          FutureOr<ProgressResponse>
        >
    with $FutureModifier<ProgressResponse>, $FutureProvider<ProgressResponse> {
  const ChildProgressProvider._({
    required ChildProgressFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'childProgressProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$childProgressHash();

  @override
  String toString() {
    return r'childProgressProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ProgressResponse> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProgressResponse> create(Ref ref) {
    final argument = this.argument as String;
    return childProgress(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChildProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$childProgressHash() => r'89a7e96769102f8e53af2e3b04553e93d0caaec9';

final class ChildProgressFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ProgressResponse>, String> {
  const ChildProgressFamily._()
    : super(
        retry: null,
        name: r'childProgressProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChildProgressProvider call(String sid) =>
      ChildProgressProvider._(argument: sid, from: this);

  @override
  String toString() => r'childProgressProvider';
}

/// The child's entries (no private notes: the parent DTO has none).

@ProviderFor(childHistory)
const childHistoryProvider = ChildHistoryFamily._();

/// The child's entries (no private notes: the parent DTO has none).

final class ChildHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ParentEntryDto>>,
          List<ParentEntryDto>,
          FutureOr<List<ParentEntryDto>>
        >
    with
        $FutureModifier<List<ParentEntryDto>>,
        $FutureProvider<List<ParentEntryDto>> {
  /// The child's entries (no private notes: the parent DTO has none).
  const ChildHistoryProvider._({
    required ChildHistoryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'childHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$childHistoryHash();

  @override
  String toString() {
    return r'childHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ParentEntryDto>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ParentEntryDto>> create(Ref ref) {
    final argument = this.argument as String;
    return childHistory(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChildHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$childHistoryHash() => r'958283b907d636641a3682014562174de487ef33';

/// The child's entries (no private notes: the parent DTO has none).

final class ChildHistoryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ParentEntryDto>>, String> {
  const ChildHistoryFamily._()
    : super(
        retry: null,
        name: r'childHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The child's entries (no private notes: the parent DTO has none).

  ChildHistoryProvider call(String sid) =>
      ChildHistoryProvider._(argument: sid, from: this);

  @override
  String toString() => r'childHistoryProvider';
}

@ProviderFor(childAttendance)
const childAttendanceProvider = ChildAttendanceFamily._();

final class ChildAttendanceProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ParentAttendanceDto>>,
          List<ParentAttendanceDto>,
          FutureOr<List<ParentAttendanceDto>>
        >
    with
        $FutureModifier<List<ParentAttendanceDto>>,
        $FutureProvider<List<ParentAttendanceDto>> {
  const ChildAttendanceProvider._({
    required ChildAttendanceFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'childAttendanceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$childAttendanceHash();

  @override
  String toString() {
    return r'childAttendanceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ParentAttendanceDto>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ParentAttendanceDto>> create(Ref ref) {
    final argument = this.argument as String;
    return childAttendance(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChildAttendanceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$childAttendanceHash() => r'e59f59ae2668fe40e14a7b35a178d5e84e3002c9';

final class ChildAttendanceFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<List<ParentAttendanceDto>>, String> {
  const ChildAttendanceFamily._()
    : super(
        retry: null,
        name: r'childAttendanceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChildAttendanceProvider call(String sid) =>
      ChildAttendanceProvider._(argument: sid, from: this);

  @override
  String toString() => r'childAttendanceProvider';
}
