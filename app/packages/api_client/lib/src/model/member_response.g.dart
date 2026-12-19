// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MemberResponseStatusEnum _$memberResponseStatusEnum_ACTIVE =
    const MemberResponseStatusEnum._('ACTIVE');
const MemberResponseStatusEnum _$memberResponseStatusEnum_DISABLED =
    const MemberResponseStatusEnum._('DISABLED');

MemberResponseStatusEnum _$memberResponseStatusEnumValueOf(String name) {
  switch (name) {
    case 'ACTIVE':
      return _$memberResponseStatusEnum_ACTIVE;
    case 'DISABLED':
      return _$memberResponseStatusEnum_DISABLED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MemberResponseStatusEnum> _$memberResponseStatusEnumValues =
    BuiltSet<MemberResponseStatusEnum>(const <MemberResponseStatusEnum>[
  _$memberResponseStatusEnum_ACTIVE,
  _$memberResponseStatusEnum_DISABLED,
]);

Serializer<MemberResponseStatusEnum> _$memberResponseStatusEnumSerializer =
    _$MemberResponseStatusEnumSerializer();

class _$MemberResponseStatusEnumSerializer
    implements PrimitiveSerializer<MemberResponseStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACTIVE': 'ACTIVE',
    'DISABLED': 'DISABLED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACTIVE': 'ACTIVE',
    'DISABLED': 'DISABLED',
  };

  @override
  final Iterable<Type> types = const <Type>[MemberResponseStatusEnum];
  @override
  final String wireName = 'MemberResponseStatusEnum';

  @override
  Object serialize(Serializers serializers, MemberResponseStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MemberResponseStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MemberResponseStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MemberResponse extends MemberResponse {
  @override
  final String displayName;
  @override
  final String email;
  @override
  final String membershipId;
  @override
  final BuiltList<Role> roles;
  @override
  final MemberResponseStatusEnum status;
  @override
  final String userId;

  factory _$MemberResponse([void Function(MemberResponseBuilder)? updates]) =>
      (MemberResponseBuilder()..update(updates))._build();

  _$MemberResponse._(
      {required this.displayName,
      required this.email,
      required this.membershipId,
      required this.roles,
      required this.status,
      required this.userId})
      : super._();
  @override
  MemberResponse rebuild(void Function(MemberResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemberResponseBuilder toBuilder() => MemberResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemberResponse &&
        displayName == other.displayName &&
        email == other.email &&
        membershipId == other.membershipId &&
        roles == other.roles &&
        status == other.status &&
        userId == other.userId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, displayName.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, membershipId.hashCode);
    _$hash = $jc(_$hash, roles.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MemberResponse')
          ..add('displayName', displayName)
          ..add('email', email)
          ..add('membershipId', membershipId)
          ..add('roles', roles)
          ..add('status', status)
          ..add('userId', userId))
        .toString();
  }
}

class MemberResponseBuilder
    implements Builder<MemberResponse, MemberResponseBuilder> {
  _$MemberResponse? _$v;

  String? _displayName;
  String? get displayName => _$this._displayName;
  set displayName(String? displayName) => _$this._displayName = displayName;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _membershipId;
  String? get membershipId => _$this._membershipId;
  set membershipId(String? membershipId) => _$this._membershipId = membershipId;

  ListBuilder<Role>? _roles;
  ListBuilder<Role> get roles => _$this._roles ??= ListBuilder<Role>();
  set roles(ListBuilder<Role>? roles) => _$this._roles = roles;

  MemberResponseStatusEnum? _status;
  MemberResponseStatusEnum? get status => _$this._status;
  set status(MemberResponseStatusEnum? status) => _$this._status = status;

  String? _userId;
  String? get userId => _$this._userId;
  set userId(String? userId) => _$this._userId = userId;

  MemberResponseBuilder() {
    MemberResponse._defaults(this);
  }

  MemberResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _displayName = $v.displayName;
      _email = $v.email;
      _membershipId = $v.membershipId;
      _roles = $v.roles.toBuilder();
      _status = $v.status;
      _userId = $v.userId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemberResponse other) {
    _$v = other as _$MemberResponse;
  }

  @override
  void update(void Function(MemberResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemberResponse build() => _build();

  _$MemberResponse _build() {
    _$MemberResponse _$result;
    try {
      _$result = _$v ??
          _$MemberResponse._(
            displayName: BuiltValueNullFieldError.checkNotNull(
                displayName, r'MemberResponse', 'displayName'),
            email: BuiltValueNullFieldError.checkNotNull(
                email, r'MemberResponse', 'email'),
            membershipId: BuiltValueNullFieldError.checkNotNull(
                membershipId, r'MemberResponse', 'membershipId'),
            roles: roles.build(),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'MemberResponse', 'status'),
            userId: BuiltValueNullFieldError.checkNotNull(
                userId, r'MemberResponse', 'userId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'roles';
        roles.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MemberResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
