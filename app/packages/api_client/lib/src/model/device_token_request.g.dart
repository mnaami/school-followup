// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_token_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DeviceTokenRequestPlatformEnum _$deviceTokenRequestPlatformEnum_ANDROID =
    const DeviceTokenRequestPlatformEnum._('ANDROID');
const DeviceTokenRequestPlatformEnum _$deviceTokenRequestPlatformEnum_WEB =
    const DeviceTokenRequestPlatformEnum._('WEB');
const DeviceTokenRequestPlatformEnum _$deviceTokenRequestPlatformEnum_MACOS =
    const DeviceTokenRequestPlatformEnum._('MACOS');

DeviceTokenRequestPlatformEnum _$deviceTokenRequestPlatformEnumValueOf(
    String name) {
  switch (name) {
    case 'ANDROID':
      return _$deviceTokenRequestPlatformEnum_ANDROID;
    case 'WEB':
      return _$deviceTokenRequestPlatformEnum_WEB;
    case 'MACOS':
      return _$deviceTokenRequestPlatformEnum_MACOS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DeviceTokenRequestPlatformEnum>
    _$deviceTokenRequestPlatformEnumValues = BuiltSet<
        DeviceTokenRequestPlatformEnum>(const <DeviceTokenRequestPlatformEnum>[
  _$deviceTokenRequestPlatformEnum_ANDROID,
  _$deviceTokenRequestPlatformEnum_WEB,
  _$deviceTokenRequestPlatformEnum_MACOS,
]);

Serializer<DeviceTokenRequestPlatformEnum>
    _$deviceTokenRequestPlatformEnumSerializer =
    _$DeviceTokenRequestPlatformEnumSerializer();

class _$DeviceTokenRequestPlatformEnumSerializer
    implements PrimitiveSerializer<DeviceTokenRequestPlatformEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ANDROID': 'ANDROID',
    'WEB': 'WEB',
    'MACOS': 'MACOS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ANDROID': 'ANDROID',
    'WEB': 'WEB',
    'MACOS': 'MACOS',
  };

  @override
  final Iterable<Type> types = const <Type>[DeviceTokenRequestPlatformEnum];
  @override
  final String wireName = 'DeviceTokenRequestPlatformEnum';

  @override
  Object serialize(
          Serializers serializers, DeviceTokenRequestPlatformEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DeviceTokenRequestPlatformEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DeviceTokenRequestPlatformEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$DeviceTokenRequest extends DeviceTokenRequest {
  @override
  final DeviceTokenRequestPlatformEnum platform;
  @override
  final String token;

  factory _$DeviceTokenRequest(
          [void Function(DeviceTokenRequestBuilder)? updates]) =>
      (DeviceTokenRequestBuilder()..update(updates))._build();

  _$DeviceTokenRequest._({required this.platform, required this.token})
      : super._();
  @override
  DeviceTokenRequest rebuild(
          void Function(DeviceTokenRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DeviceTokenRequestBuilder toBuilder() =>
      DeviceTokenRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DeviceTokenRequest &&
        platform == other.platform &&
        token == other.token;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, platform.hashCode);
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DeviceTokenRequest')
          ..add('platform', platform)
          ..add('token', token))
        .toString();
  }
}

class DeviceTokenRequestBuilder
    implements Builder<DeviceTokenRequest, DeviceTokenRequestBuilder> {
  _$DeviceTokenRequest? _$v;

  DeviceTokenRequestPlatformEnum? _platform;
  DeviceTokenRequestPlatformEnum? get platform => _$this._platform;
  set platform(DeviceTokenRequestPlatformEnum? platform) =>
      _$this._platform = platform;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  DeviceTokenRequestBuilder() {
    DeviceTokenRequest._defaults(this);
  }

  DeviceTokenRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _platform = $v.platform;
      _token = $v.token;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DeviceTokenRequest other) {
    _$v = other as _$DeviceTokenRequest;
  }

  @override
  void update(void Function(DeviceTokenRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DeviceTokenRequest build() => _build();

  _$DeviceTokenRequest _build() {
    final _$result = _$v ??
        _$DeviceTokenRequest._(
          platform: BuiltValueNullFieldError.checkNotNull(
              platform, r'DeviceTokenRequest', 'platform'),
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'DeviceTokenRequest', 'token'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
