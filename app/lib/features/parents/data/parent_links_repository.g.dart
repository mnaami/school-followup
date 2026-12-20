// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parent_links_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Linked parents and pending invitations of one student.

@ProviderFor(studentParents)
const studentParentsProvider = StudentParentsFamily._();

/// Linked parents and pending invitations of one student.

final class StudentParentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<StudentParentsResponse>,
          StudentParentsResponse,
          FutureOr<StudentParentsResponse>
        >
    with
        $FutureModifier<StudentParentsResponse>,
        $FutureProvider<StudentParentsResponse> {
  /// Linked parents and pending invitations of one student.
  const StudentParentsProvider._({
    required StudentParentsFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'studentParentsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$studentParentsHash();

  @override
  String toString() {
    return r'studentParentsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<StudentParentsResponse> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<StudentParentsResponse> create(Ref ref) {
    final argument = this.argument as (String, String);
    return studentParents(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is StudentParentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$studentParentsHash() => r'7df62e0d048ba028a90012451cae5cc4f91232cc';

/// Linked parents and pending invitations of one student.

final class StudentParentsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<StudentParentsResponse>,
          (String, String)
        > {
  const StudentParentsFamily._()
    : super(
        retry: null,
        name: r'studentParentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Linked parents and pending invitations of one student.

  StudentParentsProvider call(String iid, String sid) =>
      StudentParentsProvider._(argument: (iid, sid), from: this);

  @override
  String toString() => r'studentParentsProvider';
}
