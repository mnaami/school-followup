// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_token_remove_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DeviceTokenRemoveRequest extends DeviceTokenRemoveRequest {
  @override
  final String token;

  factory _$DeviceTokenRemoveRequest(
          [void Function(DeviceTokenRemoveRequestBuilder)? updates]) =>
      (DeviceTokenRemoveRequestBuilder()..update(updates))._build();

  _$DeviceTokenRemoveRequest._({required this.token}) : super._();
  @override
  DeviceTokenRemoveRequest rebuild(
          void Function(DeviceTokenRemoveRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DeviceTokenRemoveRequestBuilder toBuilder() =>
      DeviceTokenRemoveRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DeviceTokenRemoveRequest && token == other.token;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DeviceTokenRemoveRequest')
          ..add('token', token))
        .toString();
  }
}

class DeviceTokenRemoveRequestBuilder
    implements
        Builder<DeviceTokenRemoveRequest, DeviceTokenRemoveRequestBuilder> {
  _$DeviceTokenRemoveRequest? _$v;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  DeviceTokenRemoveRequestBuilder() {
    DeviceTokenRemoveRequest._defaults(this);
  }

  DeviceTokenRemoveRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _token = $v.token;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DeviceTokenRemoveRequest other) {
    _$v = other as _$DeviceTokenRemoveRequest;
  }

  @override
  void update(void Function(DeviceTokenRemoveRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DeviceTokenRemoveRequest build() => _build();

  _$DeviceTokenRemoveRequest _build() {
    final _$result = _$v ??
        _$DeviceTokenRemoveRequest._(
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'DeviceTokenRemoveRequest', 'token'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
