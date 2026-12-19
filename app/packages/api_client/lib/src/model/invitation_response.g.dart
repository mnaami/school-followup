// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const InvitationResponseRoleEnum _$invitationResponseRoleEnum_ADMIN =
    const InvitationResponseRoleEnum._('ADMIN');
const InvitationResponseRoleEnum _$invitationResponseRoleEnum_TEACHER =
    const InvitationResponseRoleEnum._('TEACHER');

InvitationResponseRoleEnum _$invitationResponseRoleEnumValueOf(String name) {
  switch (name) {
    case 'ADMIN':
      return _$invitationResponseRoleEnum_ADMIN;
    case 'TEACHER':
      return _$invitationResponseRoleEnum_TEACHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<InvitationResponseRoleEnum> _$invitationResponseRoleEnumValues =
    BuiltSet<InvitationResponseRoleEnum>(const <InvitationResponseRoleEnum>[
  _$invitationResponseRoleEnum_ADMIN,
  _$invitationResponseRoleEnum_TEACHER,
]);

Serializer<InvitationResponseRoleEnum> _$invitationResponseRoleEnumSerializer =
    _$InvitationResponseRoleEnumSerializer();

class _$InvitationResponseRoleEnumSerializer
    implements PrimitiveSerializer<InvitationResponseRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ADMIN': 'ADMIN',
    'TEACHER': 'TEACHER',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ADMIN': 'ADMIN',
    'TEACHER': 'TEACHER',
  };

  @override
  final Iterable<Type> types = const <Type>[InvitationResponseRoleEnum];
  @override
  final String wireName = 'InvitationResponseRoleEnum';

  @override
  Object serialize(Serializers serializers, InvitationResponseRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  InvitationResponseRoleEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      InvitationResponseRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$InvitationResponse extends InvitationResponse {
  @override
  final String email;
  @override
  final DateTime expiresAt;
  @override
  final String id;
  @override
  final InvitationResponseRoleEnum role;

  factory _$InvitationResponse(
          [void Function(InvitationResponseBuilder)? updates]) =>
      (InvitationResponseBuilder()..update(updates))._build();

  _$InvitationResponse._(
      {required this.email,
      required this.expiresAt,
      required this.id,
      required this.role})
      : super._();
  @override
  InvitationResponse rebuild(
          void Function(InvitationResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InvitationResponseBuilder toBuilder() =>
      InvitationResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InvitationResponse &&
        email == other.email &&
        expiresAt == other.expiresAt &&
        id == other.id &&
        role == other.role;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InvitationResponse')
          ..add('email', email)
          ..add('expiresAt', expiresAt)
          ..add('id', id)
          ..add('role', role))
        .toString();
  }
}

class InvitationResponseBuilder
    implements Builder<InvitationResponse, InvitationResponseBuilder> {
  _$InvitationResponse? _$v;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  InvitationResponseRoleEnum? _role;
  InvitationResponseRoleEnum? get role => _$this._role;
  set role(InvitationResponseRoleEnum? role) => _$this._role = role;

  InvitationResponseBuilder() {
    InvitationResponse._defaults(this);
  }

  InvitationResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _email = $v.email;
      _expiresAt = $v.expiresAt;
      _id = $v.id;
      _role = $v.role;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InvitationResponse other) {
    _$v = other as _$InvitationResponse;
  }

  @override
  void update(void Function(InvitationResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InvitationResponse build() => _build();

  _$InvitationResponse _build() {
    final _$result = _$v ??
        _$InvitationResponse._(
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'InvitationResponse', 'email'),
          expiresAt: BuiltValueNullFieldError.checkNotNull(
              expiresAt, r'InvitationResponse', 'expiresAt'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'InvitationResponse', 'id'),
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'InvitationResponse', 'role'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
