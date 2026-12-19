// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accept_invitation_page.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(invitationPreview)
const invitationPreviewProvider = InvitationPreviewFamily._();

final class InvitationPreviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<InvitationPreview>,
          InvitationPreview,
          FutureOr<InvitationPreview>
        >
    with
        $FutureModifier<InvitationPreview>,
        $FutureProvider<InvitationPreview> {
  const InvitationPreviewProvider._({
    required InvitationPreviewFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'invitationPreviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$invitationPreviewHash();

  @override
  String toString() {
    return r'invitationPreviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<InvitationPreview> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<InvitationPreview> create(Ref ref) {
    final argument = this.argument as String;
    return invitationPreview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is InvitationPreviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$invitationPreviewHash() => r'a5fef3be97bae5937ad45c6cdc95d481bbcdaee1';

final class InvitationPreviewFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<InvitationPreview>, String> {
  const InvitationPreviewFamily._()
    : super(
        retry: null,
        name: r'invitationPreviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  InvitationPreviewProvider call(String token) =>
      InvitationPreviewProvider._(argument: token, from: this);

  @override
  String toString() => r'invitationPreviewProvider';
}
