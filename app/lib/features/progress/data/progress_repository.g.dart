// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(studentProgress)
const studentProgressProvider = StudentProgressFamily._();

final class StudentProgressProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProgressResponse>,
          ProgressResponse,
          FutureOr<ProgressResponse>
        >
    with $FutureModifier<ProgressResponse>, $FutureProvider<ProgressResponse> {
  const StudentProgressProvider._({
    required StudentProgressFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'studentProgressProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$studentProgressHash();

  @override
  String toString() {
    return r'studentProgressProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<ProgressResponse> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProgressResponse> create(Ref ref) {
    final argument = this.argument as (String, String);
    return studentProgress(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is StudentProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$studentProgressHash() => r'2602003e17fb6357b7da74e291946ac25373018c';

final class StudentProgressFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<ProgressResponse>,
          (String, String)
        > {
  const StudentProgressFamily._()
    : super(
        retry: null,
        name: r'studentProgressProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  StudentProgressProvider call(String iid, String sid) =>
      StudentProgressProvider._(argument: (iid, sid), from: this);

  @override
  String toString() => r'studentProgressProvider';
}

/// Entries and attendance (the API returns up to 500 items).

@ProviderFor(studentHistory)
const studentHistoryProvider = StudentHistoryFamily._();

/// Entries and attendance (the API returns up to 500 items).

final class StudentHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<HistoryResponse>,
          HistoryResponse,
          FutureOr<HistoryResponse>
        >
    with $FutureModifier<HistoryResponse>, $FutureProvider<HistoryResponse> {
  /// Entries and attendance (the API returns up to 500 items).
  const StudentHistoryProvider._({
    required StudentHistoryFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'studentHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$studentHistoryHash();

  @override
  String toString() {
    return r'studentHistoryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<HistoryResponse> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<HistoryResponse> create(Ref ref) {
    final argument = this.argument as (String, String);
    return studentHistory(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is StudentHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$studentHistoryHash() => r'cba77a8a9d1710c4b189b3cdaf66d6c7954ced10';

/// Entries and attendance (the API returns up to 500 items).

final class StudentHistoryFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<HistoryResponse>, (String, String)> {
  const StudentHistoryFamily._()
    : super(
        retry: null,
        name: r'studentHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Entries and attendance (the API returns up to 500 items).

  StudentHistoryProvider call(String iid, String sid) =>
      StudentHistoryProvider._(argument: (iid, sid), from: this);

  @override
  String toString() => r'studentHistoryProvider';
}

@ProviderFor(classOverview)
const classOverviewProvider = ClassOverviewFamily._();

final class ClassOverviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<OverviewEntry>>,
          List<OverviewEntry>,
          FutureOr<List<OverviewEntry>>
        >
    with
        $FutureModifier<List<OverviewEntry>>,
        $FutureProvider<List<OverviewEntry>> {
  const ClassOverviewProvider._({
    required ClassOverviewFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'classOverviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$classOverviewHash();

  @override
  String toString() {
    return r'classOverviewProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<OverviewEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<OverviewEntry>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return classOverview(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ClassOverviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$classOverviewHash() => r'287bf6ced6355e60e497924367073f0fb7c9eef9';

final class ClassOverviewFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<OverviewEntry>>,
          (String, String)
        > {
  const ClassOverviewFamily._()
    : super(
        retry: null,
        name: r'classOverviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ClassOverviewProvider call(String iid, String cid) =>
      ClassOverviewProvider._(argument: (iid, cid), from: this);

  @override
  String toString() => r'classOverviewProvider';
}

/// Rating levels, for chip colours. Failing to load them only loses the colours.

@ProviderFor(progressRatingLevels)
const progressRatingLevelsProvider = ProgressRatingLevelsFamily._();

/// Rating levels, for chip colours. Failing to load them only loses the colours.

final class ProgressRatingLevelsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RatingLevelResponse>>,
          List<RatingLevelResponse>,
          FutureOr<List<RatingLevelResponse>>
        >
    with
        $FutureModifier<List<RatingLevelResponse>>,
        $FutureProvider<List<RatingLevelResponse>> {
  /// Rating levels, for chip colours. Failing to load them only loses the colours.
  const ProgressRatingLevelsProvider._({
    required ProgressRatingLevelsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'progressRatingLevelsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$progressRatingLevelsHash();

  @override
  String toString() {
    return r'progressRatingLevelsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<RatingLevelResponse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RatingLevelResponse>> create(Ref ref) {
    final argument = this.argument as String;
    return progressRatingLevels(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProgressRatingLevelsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$progressRatingLevelsHash() =>
    r'0332b66dfd3f7fe7cdd9cdfa84b666353dd1a80b';

/// Rating levels, for chip colours. Failing to load them only loses the colours.

final class ProgressRatingLevelsFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<List<RatingLevelResponse>>, String> {
  const ProgressRatingLevelsFamily._()
    : super(
        retry: null,
        name: r'progressRatingLevelsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Rating levels, for chip colours. Failing to load them only loses the colours.

  ProgressRatingLevelsProvider call(String iid) =>
      ProgressRatingLevelsProvider._(argument: iid, from: this);

  @override
  String toString() => r'progressRatingLevelsProvider';
}

/// The class's sessions of the last 30 days (today included), newest first.

@ProviderFor(classSessions)
const classSessionsProvider = ClassSessionsFamily._();

/// The class's sessions of the last 30 days (today included), newest first.

final class ClassSessionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SessionSummaryResponse>>,
          List<SessionSummaryResponse>,
          FutureOr<List<SessionSummaryResponse>>
        >
    with
        $FutureModifier<List<SessionSummaryResponse>>,
        $FutureProvider<List<SessionSummaryResponse>> {
  /// The class's sessions of the last 30 days (today included), newest first.
  const ClassSessionsProvider._({
    required ClassSessionsFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'classSessionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$classSessionsHash();

  @override
  String toString() {
    return r'classSessionsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<SessionSummaryResponse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SessionSummaryResponse>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return classSessions(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ClassSessionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$classSessionsHash() => r'22a48a8450e82442de84b3b37a9fbd593e8462e0';

/// The class's sessions of the last 30 days (today included), newest first.

final class ClassSessionsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<SessionSummaryResponse>>,
          (String, String)
        > {
  const ClassSessionsFamily._()
    : super(
        retry: null,
        name: r'classSessionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The class's sessions of the last 30 days (today included), newest first.

  ClassSessionsProvider call(String iid, String cid) =>
      ClassSessionsProvider._(argument: (iid, cid), from: this);

  @override
  String toString() => r'classSessionsProvider';
}

/// Subject names by id, archived ones included (old sessions keep theirs).

@ProviderFor(subjectNames)
const subjectNamesProvider = SubjectNamesFamily._();

/// Subject names by id, archived ones included (old sessions keep theirs).

final class SubjectNamesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, String>>,
          Map<String, String>,
          FutureOr<Map<String, String>>
        >
    with
        $FutureModifier<Map<String, String>>,
        $FutureProvider<Map<String, String>> {
  /// Subject names by id, archived ones included (old sessions keep theirs).
  const SubjectNamesProvider._({
    required SubjectNamesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'subjectNamesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$subjectNamesHash();

  @override
  String toString() {
    return r'subjectNamesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, String>> create(Ref ref) {
    final argument = this.argument as String;
    return subjectNames(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SubjectNamesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$subjectNamesHash() => r'af78028a6f627f7bd126842a10ff793dd23fbee0';

/// Subject names by id, archived ones included (old sessions keep theirs).

final class SubjectNamesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Map<String, String>>, String> {
  const SubjectNamesFamily._()
    : super(
        retry: null,
        name: r'subjectNamesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Subject names by id, archived ones included (old sessions keep theirs).

  SubjectNamesProvider call(String iid) =>
      SubjectNamesProvider._(argument: iid, from: this);

  @override
  String toString() => r'subjectNamesProvider';
}
