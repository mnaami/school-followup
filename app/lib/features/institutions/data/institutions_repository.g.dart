// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'institutions_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The institutions the signed-in user belongs to, with their roles.

@ProviderFor(institutions)
const institutionsProvider = InstitutionsProvider._();

/// The institutions the signed-in user belongs to, with their roles.

final class InstitutionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<InstitutionSummary>>,
          List<InstitutionSummary>,
          FutureOr<List<InstitutionSummary>>
        >
    with
        $FutureModifier<List<InstitutionSummary>>,
        $FutureProvider<List<InstitutionSummary>> {
  /// The institutions the signed-in user belongs to, with their roles.
  const InstitutionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'institutionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$institutionsHash();

  @$internal
  @override
  $FutureProviderElement<List<InstitutionSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<InstitutionSummary>> create(Ref ref) {
    return institutions(ref);
  }
}

String _$institutionsHash() => r'3269de8616a533f17bbbb7312e2acb858ace11fb';

/// The user's roles in institution [iid] (empty when not a member).

@ProviderFor(rolesFor)
const rolesForProvider = RolesForFamily._();

/// The user's roles in institution [iid] (empty when not a member).

final class RolesForProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<Role>>,
          Set<Role>,
          FutureOr<Set<Role>>
        >
    with $FutureModifier<Set<Role>>, $FutureProvider<Set<Role>> {
  /// The user's roles in institution [iid] (empty when not a member).
  const RolesForProvider._({
    required RolesForFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'rolesForProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$rolesForHash();

  @override
  String toString() {
    return r'rolesForProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Set<Role>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Set<Role>> create(Ref ref) {
    final argument = this.argument as String;
    return rolesFor(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RolesForProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$rolesForHash() => r'a297af7de0d93289ee9d8cc1a80754fb4eefc36f';

/// The user's roles in institution [iid] (empty when not a member).

final class RolesForFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Set<Role>>, String> {
  const RolesForFamily._()
    : super(
        retry: null,
        name: r'rolesForProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The user's roles in institution [iid] (empty when not a member).

  RolesForProvider call(String iid) =>
      RolesForProvider._(argument: iid, from: this);

  @override
  String toString() => r'rolesForProvider';
}

@ProviderFor(institutionDetail)
const institutionDetailProvider = InstitutionDetailFamily._();

final class InstitutionDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<InstitutionResponse>,
          InstitutionResponse,
          FutureOr<InstitutionResponse>
        >
    with
        $FutureModifier<InstitutionResponse>,
        $FutureProvider<InstitutionResponse> {
  const InstitutionDetailProvider._({
    required InstitutionDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'institutionDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$institutionDetailHash();

  @override
  String toString() {
    return r'institutionDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<InstitutionResponse> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<InstitutionResponse> create(Ref ref) {
    final argument = this.argument as String;
    return institutionDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is InstitutionDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$institutionDetailHash() => r'12634f9661e9a4957248c46d45e458d7ec37558d';

final class InstitutionDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<InstitutionResponse>, String> {
  const InstitutionDetailFamily._()
    : super(
        retry: null,
        name: r'institutionDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  InstitutionDetailProvider call(String iid) =>
      InstitutionDetailProvider._(argument: iid, from: this);

  @override
  String toString() => r'institutionDetailProvider';
}

@ProviderFor(members)
const membersProvider = MembersFamily._();

final class MembersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MemberResponse>>,
          List<MemberResponse>,
          FutureOr<List<MemberResponse>>
        >
    with
        $FutureModifier<List<MemberResponse>>,
        $FutureProvider<List<MemberResponse>> {
  const MembersProvider._({
    required MembersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'membersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$membersHash();

  @override
  String toString() {
    return r'membersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<MemberResponse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MemberResponse>> create(Ref ref) {
    final argument = this.argument as String;
    return members(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MembersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$membersHash() => r'c07131aa34bc01a6b06722c13d9f5c97829a5d11';

final class MembersFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<MemberResponse>>, String> {
  const MembersFamily._()
    : super(
        retry: null,
        name: r'membersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MembersProvider call(String iid) =>
      MembersProvider._(argument: iid, from: this);

  @override
  String toString() => r'membersProvider';
}

@ProviderFor(invitations)
const invitationsProvider = InvitationsFamily._();

final class InvitationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<InvitationResponse>>,
          List<InvitationResponse>,
          FutureOr<List<InvitationResponse>>
        >
    with
        $FutureModifier<List<InvitationResponse>>,
        $FutureProvider<List<InvitationResponse>> {
  const InvitationsProvider._({
    required InvitationsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'invitationsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$invitationsHash();

  @override
  String toString() {
    return r'invitationsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<InvitationResponse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<InvitationResponse>> create(Ref ref) {
    final argument = this.argument as String;
    return invitations(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is InvitationsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$invitationsHash() => r'c980ad4dea2993344f1553a2c8f1b9bdd10ff555';

final class InvitationsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<InvitationResponse>>, String> {
  const InvitationsFamily._()
    : super(
        retry: null,
        name: r'invitationsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  InvitationsProvider call(String iid) =>
      InvitationsProvider._(argument: iid, from: this);

  @override
  String toString() => r'invitationsProvider';
}
