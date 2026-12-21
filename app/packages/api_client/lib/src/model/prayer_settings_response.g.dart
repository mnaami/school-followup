// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_settings_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PrayerSettingsResponse extends PrayerSettingsResponse {
  @override
  final BuiltMap<String, int> corrections;
  @override
  final String? wilaya;

  factory _$PrayerSettingsResponse(
          [void Function(PrayerSettingsResponseBuilder)? updates]) =>
      (PrayerSettingsResponseBuilder()..update(updates))._build();

  _$PrayerSettingsResponse._({required this.corrections, this.wilaya})
      : super._();
  @override
  PrayerSettingsResponse rebuild(
          void Function(PrayerSettingsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PrayerSettingsResponseBuilder toBuilder() =>
      PrayerSettingsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PrayerSettingsResponse &&
        corrections == other.corrections &&
        wilaya == other.wilaya;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, corrections.hashCode);
    _$hash = $jc(_$hash, wilaya.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PrayerSettingsResponse')
          ..add('corrections', corrections)
          ..add('wilaya', wilaya))
        .toString();
  }
}

class PrayerSettingsResponseBuilder
    implements Builder<PrayerSettingsResponse, PrayerSettingsResponseBuilder> {
  _$PrayerSettingsResponse? _$v;

  MapBuilder<String, int>? _corrections;
  MapBuilder<String, int> get corrections =>
      _$this._corrections ??= MapBuilder<String, int>();
  set corrections(MapBuilder<String, int>? corrections) =>
      _$this._corrections = corrections;

  String? _wilaya;
  String? get wilaya => _$this._wilaya;
  set wilaya(String? wilaya) => _$this._wilaya = wilaya;

  PrayerSettingsResponseBuilder() {
    PrayerSettingsResponse._defaults(this);
  }

  PrayerSettingsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _corrections = $v.corrections.toBuilder();
      _wilaya = $v.wilaya;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PrayerSettingsResponse other) {
    _$v = other as _$PrayerSettingsResponse;
  }

  @override
  void update(void Function(PrayerSettingsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PrayerSettingsResponse build() => _build();

  _$PrayerSettingsResponse _build() {
    _$PrayerSettingsResponse _$result;
    try {
      _$result = _$v ??
          _$PrayerSettingsResponse._(
            corrections: corrections.build(),
            wilaya: wilaya,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'corrections';
        corrections.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PrayerSettingsResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
