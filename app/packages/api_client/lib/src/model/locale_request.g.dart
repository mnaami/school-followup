// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LocaleRequest extends LocaleRequest {
  @override
  final String locale;

  factory _$LocaleRequest([void Function(LocaleRequestBuilder)? updates]) =>
      (LocaleRequestBuilder()..update(updates))._build();

  _$LocaleRequest._({required this.locale}) : super._();
  @override
  LocaleRequest rebuild(void Function(LocaleRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LocaleRequestBuilder toBuilder() => LocaleRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LocaleRequest && locale == other.locale;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, locale.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LocaleRequest')
          ..add('locale', locale))
        .toString();
  }
}

class LocaleRequestBuilder
    implements Builder<LocaleRequest, LocaleRequestBuilder> {
  _$LocaleRequest? _$v;

  String? _locale;
  String? get locale => _$this._locale;
  set locale(String? locale) => _$this._locale = locale;

  LocaleRequestBuilder() {
    LocaleRequest._defaults(this);
  }

  LocaleRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _locale = $v.locale;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LocaleRequest other) {
    _$v = other as _$LocaleRequest;
  }

  @override
  void update(void Function(LocaleRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LocaleRequest build() => _build();

  _$LocaleRequest _build() {
    final _$result = _$v ??
        _$LocaleRequest._(
          locale: BuiltValueNullFieldError.checkNotNull(
              locale, r'LocaleRequest', 'locale'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
