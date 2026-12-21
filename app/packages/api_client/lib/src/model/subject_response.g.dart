// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subject_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SubjectResponseKindEnum _$subjectResponseKindEnum_QURAN =
    const SubjectResponseKindEnum._('QURAN');
const SubjectResponseKindEnum _$subjectResponseKindEnum_GENERAL =
    const SubjectResponseKindEnum._('GENERAL');

SubjectResponseKindEnum _$subjectResponseKindEnumValueOf(String name) {
  switch (name) {
    case 'QURAN':
      return _$subjectResponseKindEnum_QURAN;
    case 'GENERAL':
      return _$subjectResponseKindEnum_GENERAL;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SubjectResponseKindEnum> _$subjectResponseKindEnumValues =
    BuiltSet<SubjectResponseKindEnum>(const <SubjectResponseKindEnum>[
  _$subjectResponseKindEnum_QURAN,
  _$subjectResponseKindEnum_GENERAL,
]);

Serializer<SubjectResponseKindEnum> _$subjectResponseKindEnumSerializer =
    _$SubjectResponseKindEnumSerializer();

class _$SubjectResponseKindEnumSerializer
    implements PrimitiveSerializer<SubjectResponseKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'QURAN': 'QURAN',
    'GENERAL': 'GENERAL',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'QURAN': 'QURAN',
    'GENERAL': 'GENERAL',
  };

  @override
  final Iterable<Type> types = const <Type>[SubjectResponseKindEnum];
  @override
  final String wireName = 'SubjectResponseKindEnum';

  @override
  Object serialize(Serializers serializers, SubjectResponseKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SubjectResponseKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SubjectResponseKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SubjectResponse extends SubjectResponse {
  @override
  final bool archived;
  @override
  final bool builtIn;
  @override
  final String code;
  @override
  final String id;
  @override
  final SubjectResponseKindEnum kind;
  @override
  final String name;
  @override
  final String nameAr;

  factory _$SubjectResponse([void Function(SubjectResponseBuilder)? updates]) =>
      (SubjectResponseBuilder()..update(updates))._build();

  _$SubjectResponse._(
      {required this.archived,
      required this.builtIn,
      required this.code,
      required this.id,
      required this.kind,
      required this.name,
      required this.nameAr})
      : super._();
  @override
  SubjectResponse rebuild(void Function(SubjectResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SubjectResponseBuilder toBuilder() => SubjectResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SubjectResponse &&
        archived == other.archived &&
        builtIn == other.builtIn &&
        code == other.code &&
        id == other.id &&
        kind == other.kind &&
        name == other.name &&
        nameAr == other.nameAr;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, archived.hashCode);
    _$hash = $jc(_$hash, builtIn.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, nameAr.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SubjectResponse')
          ..add('archived', archived)
          ..add('builtIn', builtIn)
          ..add('code', code)
          ..add('id', id)
          ..add('kind', kind)
          ..add('name', name)
          ..add('nameAr', nameAr))
        .toString();
  }
}

class SubjectResponseBuilder
    implements Builder<SubjectResponse, SubjectResponseBuilder> {
  _$SubjectResponse? _$v;

  bool? _archived;
  bool? get archived => _$this._archived;
  set archived(bool? archived) => _$this._archived = archived;

  bool? _builtIn;
  bool? get builtIn => _$this._builtIn;
  set builtIn(bool? builtIn) => _$this._builtIn = builtIn;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  SubjectResponseKindEnum? _kind;
  SubjectResponseKindEnum? get kind => _$this._kind;
  set kind(SubjectResponseKindEnum? kind) => _$this._kind = kind;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _nameAr;
  String? get nameAr => _$this._nameAr;
  set nameAr(String? nameAr) => _$this._nameAr = nameAr;

  SubjectResponseBuilder() {
    SubjectResponse._defaults(this);
  }

  SubjectResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _archived = $v.archived;
      _builtIn = $v.builtIn;
      _code = $v.code;
      _id = $v.id;
      _kind = $v.kind;
      _name = $v.name;
      _nameAr = $v.nameAr;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SubjectResponse other) {
    _$v = other as _$SubjectResponse;
  }

  @override
  void update(void Function(SubjectResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SubjectResponse build() => _build();

  _$SubjectResponse _build() {
    final _$result = _$v ??
        _$SubjectResponse._(
          archived: BuiltValueNullFieldError.checkNotNull(
              archived, r'SubjectResponse', 'archived'),
          builtIn: BuiltValueNullFieldError.checkNotNull(
              builtIn, r'SubjectResponse', 'builtIn'),
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'SubjectResponse', 'code'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'SubjectResponse', 'id'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'SubjectResponse', 'kind'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'SubjectResponse', 'name'),
          nameAr: BuiltValueNullFieldError.checkNotNull(
              nameAr, r'SubjectResponse', 'nameAr'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
