// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MemberUpdateRequestStatusEnum _$memberUpdateRequestStatusEnum_ACTIVE =
    const MemberUpdateRequestStatusEnum._('ACTIVE');
const MemberUpdateRequestStatusEnum _$memberUpdateRequestStatusEnum_DISABLED =
    const MemberUpdateRequestStatusEnum._('DISABLED');

MemberUpdateRequestStatusEnum _$memberUpdateRequestStatusEnumValueOf(
    String name) {
  switch (name) {
    case 'ACTIVE':
      return _$memberUpdateRequestStatusEnum_ACTIVE;
    case 'DISABLED':
      return _$memberUpdateRequestStatusEnum_DISABLED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MemberUpdateRequestStatusEnum>
    _$memberUpdateRequestStatusEnumValues = BuiltSet<
        MemberUpdateRequestStatusEnum>(const <MemberUpdateRequestStatusEnum>[
  _$memberUpdateRequestStatusEnum_ACTIVE,
  _$memberUpdateRequestStatusEnum_DISABLED,
]);

Serializer<MemberUpdateRequestStatusEnum>
    _$memberUpdateRequestStatusEnumSerializer =
    _$MemberUpdateRequestStatusEnumSerializer();

class _$MemberUpdateRequestStatusEnumSerializer
    implements PrimitiveSerializer<MemberUpdateRequestStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACTIVE': 'ACTIVE',
    'DISABLED': 'DISABLED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACTIVE': 'ACTIVE',
    'DISABLED': 'DISABLED',
  };

  @override
  final Iterable<Type> types = const <Type>[MemberUpdateRequestStatusEnum];
  @override
  final String wireName = 'MemberUpdateRequestStatusEnum';

  @override
  Object serialize(
          Serializers serializers, MemberUpdateRequestStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MemberUpdateRequestStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MemberUpdateRequestStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MemberUpdateRequest extends MemberUpdateRequest {
  @override
  final BuiltList<Role> roles;
  @override
  final MemberUpdateRequestStatusEnum status;

  factory _$MemberUpdateRequest(
          [void Function(MemberUpdateRequestBuilder)? updates]) =>
      (MemberUpdateRequestBuilder()..update(updates))._build();

  _$MemberUpdateRequest._({required this.roles, required this.status})
      : super._();
  @override
  MemberUpdateRequest rebuild(
          void Function(MemberUpdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemberUpdateRequestBuilder toBuilder() =>
      MemberUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemberUpdateRequest &&
        roles == other.roles &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, roles.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MemberUpdateRequest')
          ..add('roles', roles)
          ..add('status', status))
        .toString();
  }
}

class MemberUpdateRequestBuilder
    implements Builder<MemberUpdateRequest, MemberUpdateRequestBuilder> {
  _$MemberUpdateRequest? _$v;

  ListBuilder<Role>? _roles;
  ListBuilder<Role> get roles => _$this._roles ??= ListBuilder<Role>();
  set roles(ListBuilder<Role>? roles) => _$this._roles = roles;

  MemberUpdateRequestStatusEnum? _status;
  MemberUpdateRequestStatusEnum? get status => _$this._status;
  set status(MemberUpdateRequestStatusEnum? status) => _$this._status = status;

  MemberUpdateRequestBuilder() {
    MemberUpdateRequest._defaults(this);
  }

  MemberUpdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _roles = $v.roles.toBuilder();
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemberUpdateRequest other) {
    _$v = other as _$MemberUpdateRequest;
  }

  @override
  void update(void Function(MemberUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemberUpdateRequest build() => _build();

  _$MemberUpdateRequest _build() {
    _$MemberUpdateRequest _$result;
    try {
      _$result = _$v ??
          _$MemberUpdateRequest._(
            roles: roles.build(),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'MemberUpdateRequest', 'status'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'roles';
        roles.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MemberUpdateRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
