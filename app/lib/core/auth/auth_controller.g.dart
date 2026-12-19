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

String _$authControllerHash() => r'45a04e610f951dbef4ed5e8c927e001b484990a0';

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
/// cleared on logout.

@ProviderFor(CurrentInstitution)
const currentInstitutionProvider = CurrentInstitutionProvider._();

/// The institution the user is working in (its id), persisted across runs and
/// cleared on logout.
final class CurrentInstitutionProvider
    extends $NotifierProvider<CurrentInstitution, String?> {
  /// The institution the user is working in (its id), persisted across runs and
  /// cleared on logout.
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
    r'4a86c5bd9e99c525c8a3b199f31003e54bad4648';

/// The institution the user is working in (its id), persisted across runs and
/// cleared on logout.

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
