// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_parent_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AddParentRequestRelationEnum _$addParentRequestRelationEnum_FATHER =
    const AddParentRequestRelationEnum._('FATHER');
const AddParentRequestRelationEnum _$addParentRequestRelationEnum_MOTHER =
    const AddParentRequestRelationEnum._('MOTHER');
const AddParentRequestRelationEnum _$addParentRequestRelationEnum_GUARDIAN =
    const AddParentRequestRelationEnum._('GUARDIAN');

AddParentRequestRelationEnum _$addParentRequestRelationEnumValueOf(
    String name) {
  switch (name) {
    case 'FATHER':
      return _$addParentRequestRelationEnum_FATHER;
    case 'MOTHER':
      return _$addParentRequestRelationEnum_MOTHER;
    case 'GUARDIAN':
      return _$addParentRequestRelationEnum_GUARDIAN;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AddParentRequestRelationEnum>
    _$addParentRequestRelationEnumValues =
    BuiltSet<AddParentRequestRelationEnum>(const <AddParentRequestRelationEnum>[
  _$addParentRequestRelationEnum_FATHER,
  _$addParentRequestRelationEnum_MOTHER,
  _$addParentRequestRelationEnum_GUARDIAN,
]);

Serializer<AddParentRequestRelationEnum>
    _$addParentRequestRelationEnumSerializer =
    _$AddParentRequestRelationEnumSerializer();

class _$AddParentRequestRelationEnumSerializer
    implements PrimitiveSerializer<AddParentRequestRelationEnum> {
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
  final Iterable<Type> types = const <Type>[AddParentRequestRelationEnum];
  @override
  final String wireName = 'AddParentRequestRelationEnum';

  @override
  Object serialize(Serializers serializers, AddParentRequestRelationEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AddParentRequestRelationEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AddParentRequestRelationEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AddParentRequest extends AddParentRequest {
  @override
  final String email;
  @override
  final AddParentRequestRelationEnum relation;

  factory _$AddParentRequest(
          [void Function(AddParentRequestBuilder)? updates]) =>
      (AddParentRequestBuilder()..update(updates))._build();

  _$AddParentRequest._({required this.email, required this.relation})
      : super._();
  @override
  AddParentRequest rebuild(void Function(AddParentRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AddParentRequestBuilder toBuilder() =>
      AddParentRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AddParentRequest &&
        email == other.email &&
        relation == other.relation;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, relation.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AddParentRequest')
          ..add('email', email)
          ..add('relation', relation))
        .toString();
  }
}

class AddParentRequestBuilder
    implements Builder<AddParentRequest, AddParentRequestBuilder> {
  _$AddParentRequest? _$v;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  AddParentRequestRelationEnum? _relation;
  AddParentRequestRelationEnum? get relation => _$this._relation;
  set relation(AddParentRequestRelationEnum? relation) =>
      _$this._relation = relation;

  AddParentRequestBuilder() {
    AddParentRequest._defaults(this);
  }

  AddParentRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _email = $v.email;
      _relation = $v.relation;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AddParentRequest other) {
    _$v = other as _$AddParentRequest;
  }

  @override
  void update(void Function(AddParentRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AddParentRequest build() => _build();

  _$AddParentRequest _build() {
    final _$result = _$v ??
        _$AddParentRequest._(
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'AddParentRequest', 'email'),
          relation: BuiltValueNullFieldError.checkNotNull(
              relation, r'AddParentRequest', 'relation'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
