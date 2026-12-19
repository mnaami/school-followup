// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_parent_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PendingParentDtoRelationEnum _$pendingParentDtoRelationEnum_FATHER =
    const PendingParentDtoRelationEnum._('FATHER');
const PendingParentDtoRelationEnum _$pendingParentDtoRelationEnum_MOTHER =
    const PendingParentDtoRelationEnum._('MOTHER');
const PendingParentDtoRelationEnum _$pendingParentDtoRelationEnum_GUARDIAN =
    const PendingParentDtoRelationEnum._('GUARDIAN');

PendingParentDtoRelationEnum _$pendingParentDtoRelationEnumValueOf(
    String name) {
  switch (name) {
    case 'FATHER':
      return _$pendingParentDtoRelationEnum_FATHER;
    case 'MOTHER':
      return _$pendingParentDtoRelationEnum_MOTHER;
    case 'GUARDIAN':
      return _$pendingParentDtoRelationEnum_GUARDIAN;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PendingParentDtoRelationEnum>
    _$pendingParentDtoRelationEnumValues =
    BuiltSet<PendingParentDtoRelationEnum>(const <PendingParentDtoRelationEnum>[
  _$pendingParentDtoRelationEnum_FATHER,
  _$pendingParentDtoRelationEnum_MOTHER,
  _$pendingParentDtoRelationEnum_GUARDIAN,
]);

Serializer<PendingParentDtoRelationEnum>
    _$pendingParentDtoRelationEnumSerializer =
    _$PendingParentDtoRelationEnumSerializer();

class _$PendingParentDtoRelationEnumSerializer
    implements PrimitiveSerializer<PendingParentDtoRelationEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'FATHER': 'FATHER',
    'MOTHER': 'MOTHER',
    'GUARDIAN': 'GUARDIAN',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'FATHER': 'FATHER',
    'MOTHER': 'MOTHER',
    'GUARDIAN': 'GUARDIAN',
  };

  @override
  final Iterable<Type> types = const <Type>[PendingParentDtoRelationEnum];
  @override
  final String wireName = 'PendingParentDtoRelationEnum';

  @override
  Object serialize(Serializers serializers, PendingParentDtoRelationEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PendingParentDtoRelationEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PendingParentDtoRelationEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PendingParentDto extends PendingParentDto {
  @override
  final String email;
  @override
  final DateTime expiresAt;
  @override
  final String invitationId;
  @override
  final PendingParentDtoRelationEnum relation;

  factory _$PendingParentDto(
          [void Function(PendingParentDtoBuilder)? updates]) =>
      (PendingParentDtoBuilder()..update(updates))._build();

  _$PendingParentDto._(
      {required this.email,
      required this.expiresAt,
      required this.invitationId,
      required this.relation})
      : super._();
  @override
  PendingParentDto rebuild(void Function(PendingParentDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PendingParentDtoBuilder toBuilder() =>
      PendingParentDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PendingParentDto &&
        email == other.email &&
        expiresAt == other.expiresAt &&
        invitationId == other.invitationId &&
        relation == other.relation;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jc(_$hash, invitationId.hashCode);
    _$hash = $jc(_$hash, relation.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PendingParentDto')
          ..add('email', email)
          ..add('expiresAt', expiresAt)
          ..add('invitationId', invitationId)
          ..add('relation', relation))
        .toString();
  }
}

class PendingParentDtoBuilder
    implements Builder<PendingParentDto, PendingParentDtoBuilder> {
  _$PendingParentDto? _$v;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  String? _invitationId;
  String? get invitationId => _$this._invitationId;
  set invitationId(String? invitationId) => _$this._invitationId = invitationId;

  PendingParentDtoRelationEnum? _relation;
  PendingParentDtoRelationEnum? get relation => _$this._relation;
  set relation(PendingParentDtoRelationEnum? relation) =>
      _$this._relation = relation;

  PendingParentDtoBuilder() {
    PendingParentDto._defaults(this);
  }

  PendingParentDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _email = $v.email;
      _expiresAt = $v.expiresAt;
      _invitationId = $v.invitationId;
      _relation = $v.relation;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PendingParentDto other) {
    _$v = other as _$PendingParentDto;
  }

  @override
  void update(void Function(PendingParentDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PendingParentDto build() => _build();

  _$PendingParentDto _build() {
    final _$result = _$v ??
        _$PendingParentDto._(
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'PendingParentDto', 'email'),
          expiresAt: BuiltValueNullFieldError.checkNotNull(
              expiresAt, r'PendingParentDto', 'expiresAt'),
          invitationId: BuiltValueNullFieldError.checkNotNull(
              invitationId, r'PendingParentDto', 'invitationId'),
          relation: BuiltValueNullFieldError.checkNotNull(
              relation, r'PendingParentDto', 'relation'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
