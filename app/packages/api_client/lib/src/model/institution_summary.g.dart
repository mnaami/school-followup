// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'institution_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const InstitutionSummaryKindEnum _$institutionSummaryKindEnum_MOSQUE =
    const InstitutionSummaryKindEnum._('MOSQUE');
const InstitutionSummaryKindEnum _$institutionSummaryKindEnum_SCHOOL =
    const InstitutionSummaryKindEnum._('SCHOOL');
const InstitutionSummaryKindEnum _$institutionSummaryKindEnum_OTHER =
    const InstitutionSummaryKindEnum._('OTHER');

InstitutionSummaryKindEnum _$institutionSummaryKindEnumValueOf(String name) {
  switch (name) {
    case 'MOSQUE':
      return _$institutionSummaryKindEnum_MOSQUE;
    case 'SCHOOL':
      return _$institutionSummaryKindEnum_SCHOOL;
    case 'OTHER':
      return _$institutionSummaryKindEnum_OTHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<InstitutionSummaryKindEnum> _$institutionSummaryKindEnumValues =
    BuiltSet<InstitutionSummaryKindEnum>(const <InstitutionSummaryKindEnum>[
  _$institutionSummaryKindEnum_MOSQUE,
  _$institutionSummaryKindEnum_SCHOOL,
  _$institutionSummaryKindEnum_OTHER,
]);

Serializer<InstitutionSummaryKindEnum> _$institutionSummaryKindEnumSerializer =
    _$InstitutionSummaryKindEnumSerializer();

class _$InstitutionSummaryKindEnumSerializer
    implements PrimitiveSerializer<InstitutionSummaryKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'MOSQUE': 'MOSQUE',
    'SCHOOL': 'SCHOOL',
    'OTHER': 'OTHER',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'MOSQUE': 'MOSQUE',
    'SCHOOL': 'SCHOOL',
    'OTHER': 'OTHER',
  };

  @override
  final Iterable<Type> types = const <Type>[InstitutionSummaryKindEnum];
  @override
  final String wireName = 'InstitutionSummaryKindEnum';

  @override
  Object serialize(Serializers serializers, InstitutionSummaryKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  InstitutionSummaryKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      InstitutionSummaryKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$InstitutionSummary extends InstitutionSummary {
  @override
  final String id;
  @override
  final InstitutionSummaryKindEnum kind;
  @override
  final String name;
  @override
  final BuiltList<Role> roles;

  factory _$InstitutionSummary(
          [void Function(InstitutionSummaryBuilder)? updates]) =>
      (InstitutionSummaryBuilder()..update(updates))._build();

  _$InstitutionSummary._(
      {required this.id,
      required this.kind,
      required this.name,
      required this.roles})
      : super._();
  @override
  InstitutionSummary rebuild(
          void Function(InstitutionSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InstitutionSummaryBuilder toBuilder() =>
      InstitutionSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InstitutionSummary &&
        id == other.id &&
        kind == other.kind &&
        name == other.name &&
        roles == other.roles;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, roles.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InstitutionSummary')
          ..add('id', id)
          ..add('kind', kind)
          ..add('name', name)
          ..add('roles', roles))
        .toString();
  }
}

class InstitutionSummaryBuilder
    implements Builder<InstitutionSummary, InstitutionSummaryBuilder> {
  _$InstitutionSummary? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  InstitutionSummaryKindEnum? _kind;
  InstitutionSummaryKindEnum? get kind => _$this._kind;
  set kind(InstitutionSummaryKindEnum? kind) => _$this._kind = kind;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  ListBuilder<Role>? _roles;
  ListBuilder<Role> get roles => _$this._roles ??= ListBuilder<Role>();
  set roles(ListBuilder<Role>? roles) => _$this._roles = roles;

  InstitutionSummaryBuilder() {
    InstitutionSummary._defaults(this);
  }

  InstitutionSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _kind = $v.kind;
      _name = $v.name;
      _roles = $v.roles.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InstitutionSummary other) {
    _$v = other as _$InstitutionSummary;
  }

  @override
  void update(void Function(InstitutionSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InstitutionSummary build() => _build();

  _$InstitutionSummary _build() {
    _$InstitutionSummary _$result;
    try {
      _$result = _$v ??
          _$InstitutionSummary._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'InstitutionSummary', 'id'),
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'InstitutionSummary', 'kind'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'InstitutionSummary', 'name'),
            roles: roles.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'roles';
        roles.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'InstitutionSummary', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
