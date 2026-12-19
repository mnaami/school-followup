// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subject_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SubjectCreateRequestKindEnum _$subjectCreateRequestKindEnum_QURAN =
    const SubjectCreateRequestKindEnum._('QURAN');
const SubjectCreateRequestKindEnum _$subjectCreateRequestKindEnum_GENERAL =
    const SubjectCreateRequestKindEnum._('GENERAL');

SubjectCreateRequestKindEnum _$subjectCreateRequestKindEnumValueOf(
    String name) {
  switch (name) {
    case 'QURAN':
      return _$subjectCreateRequestKindEnum_QURAN;
    case 'GENERAL':
      return _$subjectCreateRequestKindEnum_GENERAL;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SubjectCreateRequestKindEnum>
    _$subjectCreateRequestKindEnumValues =
    BuiltSet<SubjectCreateRequestKindEnum>(const <SubjectCreateRequestKindEnum>[
  _$subjectCreateRequestKindEnum_QURAN,
  _$subjectCreateRequestKindEnum_GENERAL,
]);

Serializer<SubjectCreateRequestKindEnum>
    _$subjectCreateRequestKindEnumSerializer =
    _$SubjectCreateRequestKindEnumSerializer();

class _$SubjectCreateRequestKindEnumSerializer
    implements PrimitiveSerializer<SubjectCreateRequestKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'QURAN': 'QURAN',
    'GENERAL': 'GENERAL',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'QURAN': 'QURAN',
    'GENERAL': 'GENERAL',
  };

  @override
  final Iterable<Type> types = const <Type>[SubjectCreateRequestKindEnum];
  @override
  final String wireName = 'SubjectCreateRequestKindEnum';

  @override
  Object serialize(Serializers serializers, SubjectCreateRequestKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SubjectCreateRequestKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SubjectCreateRequestKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SubjectCreateRequest extends SubjectCreateRequest {
  @override
  final SubjectCreateRequestKindEnum kind;
  @override
  final String nameAr;

  factory _$SubjectCreateRequest(
          [void Function(SubjectCreateRequestBuilder)? updates]) =>
      (SubjectCreateRequestBuilder()..update(updates))._build();

  _$SubjectCreateRequest._({required this.kind, required this.nameAr})
      : super._();
  @override
  SubjectCreateRequest rebuild(
          void Function(SubjectCreateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SubjectCreateRequestBuilder toBuilder() =>
      SubjectCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SubjectCreateRequest &&
        kind == other.kind &&
        nameAr == other.nameAr;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, nameAr.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SubjectCreateRequest')
          ..add('kind', kind)
          ..add('nameAr', nameAr))
        .toString();
  }
}

class SubjectCreateRequestBuilder
    implements Builder<SubjectCreateRequest, SubjectCreateRequestBuilder> {
  _$SubjectCreateRequest? _$v;

  SubjectCreateRequestKindEnum? _kind;
  SubjectCreateRequestKindEnum? get kind => _$this._kind;
  set kind(SubjectCreateRequestKindEnum? kind) => _$this._kind = kind;

  String? _nameAr;
  String? get nameAr => _$this._nameAr;
  set nameAr(String? nameAr) => _$this._nameAr = nameAr;

  SubjectCreateRequestBuilder() {
    SubjectCreateRequest._defaults(this);
  }

  SubjectCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _nameAr = $v.nameAr;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SubjectCreateRequest other) {
    _$v = other as _$SubjectCreateRequest;
  }

  @override
  void update(void Function(SubjectCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SubjectCreateRequest build() => _build();

  _$SubjectCreateRequest _build() {
    final _$result = _$v ??
        _$SubjectCreateRequest._(
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'SubjectCreateRequest', 'kind'),
          nameAr: BuiltValueNullFieldError.checkNotNull(
              nameAr, r'SubjectCreateRequest', 'nameAr'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
