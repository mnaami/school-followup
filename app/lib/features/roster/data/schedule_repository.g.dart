// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(prayerSettings)
const prayerSettingsProvider = PrayerSettingsFamily._();

final class PrayerSettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<PrayerSettings>,
          PrayerSettings,
          FutureOr<PrayerSettings>
        >
    with $FutureModifier<PrayerSettings>, $FutureProvider<PrayerSettings> {
  const PrayerSettingsProvider._({
    required PrayerSettingsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'prayerSettingsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$prayerSettingsHash();

  @override
  String toString() {
    return r'prayerSettingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PrayerSettings> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PrayerSettings> create(Ref ref) {
    final argument = this.argument as String;
    return prayerSettings(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PrayerSettingsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$prayerSettingsHash() => r'cb8ac9f3a52236fb04c0c0c92b39f3774abfa979';

final class PrayerSettingsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PrayerSettings>, String> {
  const PrayerSettingsFamily._()
    : super(
        retry: null,
        name: r'prayerSettingsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PrayerSettingsProvider call(String iid) =>
      PrayerSettingsProvider._(argument: iid, from: this);

  @override
  String toString() => r'prayerSettingsProvider';
}
