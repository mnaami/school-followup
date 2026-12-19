// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quran_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The structure for a riwaya: cache first, refreshed in the background once
/// per run. Errors only when nothing is cached and the network is unreachable.

@ProviderFor(quranStructure)
const quranStructureProvider = QuranStructureFamily._();

/// The structure for a riwaya: cache first, refreshed in the background once
/// per run. Errors only when nothing is cached and the network is unreachable.

final class QuranStructureProvider
    extends
        $FunctionalProvider<
          AsyncValue<QuranStructure>,
          QuranStructure,
          FutureOr<QuranStructure>
        >
    with $FutureModifier<QuranStructure>, $FutureProvider<QuranStructure> {
  /// The structure for a riwaya: cache first, refreshed in the background once
  /// per run. Errors only when nothing is cached and the network is unreachable.
  const QuranStructureProvider._({
    required QuranStructureFamily super.from,
    required Riwaya super.argument,
  }) : super(
         retry: null,
         name: r'quranStructureProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$quranStructureHash();

  @override
  String toString() {
    return r'quranStructureProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<QuranStructure> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<QuranStructure> create(Ref ref) {
    final argument = this.argument as Riwaya;
    return quranStructure(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is QuranStructureProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$quranStructureHash() => r'5d7dd61e6724c58f2b9e8f722ce135277a246717';

/// The structure for a riwaya: cache first, refreshed in the background once
/// per run. Errors only when nothing is cached and the network is unreachable.

final class QuranStructureFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<QuranStructure>, Riwaya> {
  const QuranStructureFamily._()
    : super(
        retry: null,
        name: r'quranStructureProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The structure for a riwaya: cache first, refreshed in the background once
  /// per run. Errors only when nothing is cached and the network is unreachable.

  QuranStructureProvider call(Riwaya riwaya) =>
      QuranStructureProvider._(argument: riwaya, from: this);

  @override
  String toString() => r'quranStructureProvider';
}
