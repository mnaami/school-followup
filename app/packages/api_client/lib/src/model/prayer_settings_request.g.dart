// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_settings_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PrayerSettingsRequest extends PrayerSettingsRequest {
  @override
  final BuiltMap<String, int> corrections;
  @override
  final String? wilaya;

  factory _$PrayerSettingsRequest(
          [void Function(PrayerSettingsRequestBuilder)? updates]) =>
      (PrayerSettingsRequestBuilder()..update(updates))._build();

  _$PrayerSettingsRequest._({required this.corrections, this.wilaya})
      : super._();
  @override
  PrayerSettingsRequest rebuild(
          void Function(PrayerSettingsRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PrayerSettingsRequestBuilder toBuilder() =>
      PrayerSettingsRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PrayerSettingsRequest &&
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
    return (newBuiltValueToStringHelper(r'PrayerSettingsRequest')
          ..add('corrections', corrections)
          ..add('wilaya', wilaya))
        .toString();
  }
}

class PrayerSettingsRequestBuilder
    implements Builder<PrayerSettingsRequest, PrayerSettingsRequestBuilder> {
  _$PrayerSettingsRequest? _$v;

  MapBuilder<String, int>? _corrections;
  MapBuilder<String, int> get corrections =>
      _$this._corrections ??= MapBuilder<String, int>();
  set corrections(MapBuilder<String, int>? corrections) =>
      _$this._corrections = corrections;

  String? _wilaya;
  String? get wilaya => _$this._wilaya;
  set wilaya(String? wilaya) => _$this._wilaya = wilaya;

  PrayerSettingsRequestBuilder() {
    PrayerSettingsRequest._defaults(this);
  }

  PrayerSettingsRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _corrections = $v.corrections.toBuilder();
      _wilaya = $v.wilaya;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PrayerSettingsRequest other) {
    _$v = other as _$PrayerSettingsRequest;
  }

  @override
  void update(void Function(PrayerSettingsRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PrayerSettingsRequest build() => _build();

  _$PrayerSettingsRequest _build() {
    _$PrayerSettingsRequest _$result;
    try {
      _$result = _$v ??
          _$PrayerSettingsRequest._(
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
            r'PrayerSettingsRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
