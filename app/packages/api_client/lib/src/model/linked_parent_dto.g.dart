// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'linked_parent_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const LinkedParentDtoRelationEnum _$linkedParentDtoRelationEnum_FATHER =
    const LinkedParentDtoRelationEnum._('FATHER');
const LinkedParentDtoRelationEnum _$linkedParentDtoRelationEnum_MOTHER =
    const LinkedParentDtoRelationEnum._('MOTHER');
const LinkedParentDtoRelationEnum _$linkedParentDtoRelationEnum_GUARDIAN =
    const LinkedParentDtoRelationEnum._('GUARDIAN');

LinkedParentDtoRelationEnum _$linkedParentDtoRelationEnumValueOf(String name) {
  switch (name) {
    case 'FATHER':
      return _$linkedParentDtoRelationEnum_FATHER;
    case 'MOTHER':
      return _$linkedParentDtoRelationEnum_MOTHER;
    case 'GUARDIAN':
      return _$linkedParentDtoRelationEnum_GUARDIAN;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<LinkedParentDtoRelationEnum>
    _$linkedParentDtoRelationEnumValues =
    BuiltSet<LinkedParentDtoRelationEnum>(const <LinkedParentDtoRelationEnum>[
  _$linkedParentDtoRelationEnum_FATHER,
  _$linkedParentDtoRelationEnum_MOTHER,
  _$linkedParentDtoRelationEnum_GUARDIAN,
]);

Serializer<LinkedParentDtoRelationEnum>
    _$linkedParentDtoRelationEnumSerializer =
    _$LinkedParentDtoRelationEnumSerializer();

class _$LinkedParentDtoRelationEnumSerializer
    implements PrimitiveSerializer<LinkedParentDtoRelationEnum> {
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
  final Iterable<Type> types = const <Type>[LinkedParentDtoRelationEnum];
  @override
  final String wireName = 'LinkedParentDtoRelationEnum';

  @override
  Object serialize(Serializers serializers, LinkedParentDtoRelationEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  LinkedParentDtoRelationEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      LinkedParentDtoRelationEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$LinkedParentDto extends LinkedParentDto {
  @override
  final String displayName;
  @override
  final String email;
  @override
  final LinkedParentDtoRelationEnum relation;
  @override
  final String userId;

  factory _$LinkedParentDto([void Function(LinkedParentDtoBuilder)? updates]) =>
      (LinkedParentDtoBuilder()..update(updates))._build();

  _$LinkedParentDto._(
      {required this.displayName,
      required this.email,
      required this.relation,
      required this.userId})
      : super._();
  @override
  LinkedParentDto rebuild(void Function(LinkedParentDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LinkedParentDtoBuilder toBuilder() => LinkedParentDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LinkedParentDto &&
        displayName == other.displayName &&
        email == other.email &&
        relation == other.relation &&
        userId == other.userId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, displayName.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, relation.hashCode);
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LinkedParentDto')
          ..add('displayName', displayName)
          ..add('email', email)
          ..add('relation', relation)
          ..add('userId', userId))
        .toString();
  }
}

class LinkedParentDtoBuilder
    implements Builder<LinkedParentDto, LinkedParentDtoBuilder> {
  _$LinkedParentDto? _$v;

  String? _displayName;
  String? get displayName => _$this._displayName;
  set displayName(String? displayName) => _$this._displayName = displayName;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  LinkedParentDtoRelationEnum? _relation;
  LinkedParentDtoRelationEnum? get relation => _$this._relation;
  set relation(LinkedParentDtoRelationEnum? relation) =>
      _$this._relation = relation;

  String? _userId;
  String? get userId => _$this._userId;
  set userId(String? userId) => _$this._userId = userId;

  LinkedParentDtoBuilder() {
    LinkedParentDto._defaults(this);
  }

  LinkedParentDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _displayName = $v.displayName;
      _email = $v.email;
      _relation = $v.relation;
      _userId = $v.userId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LinkedParentDto other) {
    _$v = other as _$LinkedParentDto;
  }

  @override
  void update(void Function(LinkedParentDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LinkedParentDto build() => _build();

  _$LinkedParentDto _build() {
    final _$result = _$v ??
        _$LinkedParentDto._(
          displayName: BuiltValueNullFieldError.checkNotNull(
              displayName, r'LinkedParentDto', 'displayName'),
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'LinkedParentDto', 'email'),
          relation: BuiltValueNullFieldError.checkNotNull(
              relation, r'LinkedParentDto', 'relation'),
          userId: BuiltValueNullFieldError.checkNotNull(
              userId, r'LinkedParentDto', 'userId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
