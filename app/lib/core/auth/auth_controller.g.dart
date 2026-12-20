// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AuthController)
const authControllerProvider = AuthControllerProvider._();

final class AuthControllerProvider
    extends $AsyncNotifierProvider<AuthController, AuthState> {
  const AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();
}

String _$authControllerHash() => r'3e30b28e607ec96ec30dc258fdb01a8ae39f2e85';

abstract class _$AuthController extends $AsyncNotifier<AuthState> {
  FutureOr<AuthState> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<AuthState>, AuthState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AuthState>, AuthState>,
              AsyncValue<AuthState>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

/// The institution the user is working in (its id), persisted across runs and
/// cleared on logout. It is stored with the id of the user who chose it and is
/// only offered back to that same user: on a shared device another user must
/// never be sent to someone else's institution.

@ProviderFor(CurrentInstitution)
const currentInstitutionProvider = CurrentInstitutionProvider._();

/// The institution the user is working in (its id), persisted across runs and
/// cleared on logout. It is stored with the id of the user who chose it and is
/// only offered back to that same user: on a shared device another user must
/// never be sent to someone else's institution.
final class CurrentInstitutionProvider
    extends $NotifierProvider<CurrentInstitution, String?> {
  /// The institution the user is working in (its id), persisted across runs and
  /// cleared on logout. It is stored with the id of the user who chose it and is
  /// only offered back to that same user: on a shared device another user must
  /// never be sent to someone else's institution.
  const CurrentInstitutionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentInstitutionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentInstitutionHash();

  @$internal
  @override
  CurrentInstitution create() => CurrentInstitution();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$currentInstitutionHash() =>
    r'638bbe4795bd169ce8cfda4fd9e9bc5df9fe3a68';

/// The institution the user is working in (its id), persisted across runs and
/// cleared on logout. It is stored with the id of the user who chose it and is
/// only offered back to that same user: on a shared device another user must
/// never be sent to someone else's institution.

abstract class _$CurrentInstitution extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
