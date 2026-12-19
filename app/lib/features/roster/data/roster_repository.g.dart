// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roster_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The institution's active (non-archived) classes with student counts.

@ProviderFor(classes)
const classesProvider = ClassesFamily._();

/// The institution's active (non-archived) classes with student counts.

final class ClassesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ClassResponse>>,
          List<ClassResponse>,
          FutureOr<List<ClassResponse>>
        >
    with
        $FutureModifier<List<ClassResponse>>,
        $FutureProvider<List<ClassResponse>> {
  /// The institution's active (non-archived) classes with student counts.
  const ClassesProvider._({
    required ClassesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'classesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$classesHash();

  @override
  String toString() {
    return r'classesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ClassResponse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ClassResponse>> create(Ref ref) {
    final argument = this.argument as String;
    return classes(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ClassesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$classesHash() => r'439a813af39844798fc7182b708bec940cc7fc21';

/// The institution's active (non-archived) classes with student counts.

final class ClassesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ClassResponse>>, String> {
  const ClassesFamily._()
    : super(
        retry: null,
        name: r'classesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The institution's active (non-archived) classes with student counts.

  ClassesProvider call(String iid) =>
      ClassesProvider._(argument: iid, from: this);

  @override
  String toString() => r'classesProvider';
}

/// The students of one class.

@ProviderFor(classStudents)
const classStudentsProvider = ClassStudentsFamily._();

/// The students of one class.

final class ClassStudentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<StudentResponse>>,
          List<StudentResponse>,
          FutureOr<List<StudentResponse>>
        >
    with
        $FutureModifier<List<StudentResponse>>,
        $FutureProvider<List<StudentResponse>> {
  /// The students of one class.
  const ClassStudentsProvider._({
    required ClassStudentsFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'classStudentsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$classStudentsHash();

  @override
  String toString() {
    return r'classStudentsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<StudentResponse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<StudentResponse>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return classStudents(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ClassStudentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$classStudentsHash() => r'08d7293e5b6794d3b346ad53138a23ae0ddda5b7';

/// The students of one class.

final class ClassStudentsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<StudentResponse>>,
          (String, String)
        > {
  const ClassStudentsFamily._()
    : super(
        retry: null,
        name: r'classStudentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The students of one class.

  ClassStudentsProvider call(String iid, String cid) =>
      ClassStudentsProvider._(argument: (iid, cid), from: this);

  @override
  String toString() => r'classStudentsProvider';
}

@ProviderFor(student)
const studentProvider = StudentFamily._();

final class StudentProvider
    extends
        $FunctionalProvider<
          AsyncValue<StudentResponse>,
          StudentResponse,
          FutureOr<StudentResponse>
        >
    with $FutureModifier<StudentResponse>, $FutureProvider<StudentResponse> {
  const StudentProvider._({
    required StudentFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'studentProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$studentHash();

  @override
  String toString() {
    return r'studentProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<StudentResponse> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<StudentResponse> create(Ref ref) {
    final argument = this.argument as (String, String);
    return student(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is StudentProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$studentHash() => r'd0b07a4131c69da4a84aa3e9de9624c0ffc95c5b';

final class StudentFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<StudentResponse>, (String, String)> {
  const StudentFamily._()
    : super(
        retry: null,
        name: r'studentProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  StudentProvider call(String iid, String sid) =>
      StudentProvider._(argument: (iid, sid), from: this);

  @override
  String toString() => r'studentProvider';
}
