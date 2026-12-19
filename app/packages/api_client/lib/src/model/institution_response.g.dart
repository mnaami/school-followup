// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'institution_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const InstitutionResponseDefaultRiwayaEnum
    _$institutionResponseDefaultRiwayaEnum_WARSH =
    const InstitutionResponseDefaultRiwayaEnum._('WARSH');
const InstitutionResponseDefaultRiwayaEnum
    _$institutionResponseDefaultRiwayaEnum_HAFS =
    const InstitutionResponseDefaultRiwayaEnum._('HAFS');

InstitutionResponseDefaultRiwayaEnum
    _$institutionResponseDefaultRiwayaEnumValueOf(String name) {
  switch (name) {
    case 'WARSH':
      return _$institutionResponseDefaultRiwayaEnum_WARSH;
    case 'HAFS':
      return _$institutionResponseDefaultRiwayaEnum_HAFS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<InstitutionResponseDefaultRiwayaEnum>
    _$institutionResponseDefaultRiwayaEnumValues = BuiltSet<
        InstitutionResponseDefaultRiwayaEnum>(const <InstitutionResponseDefaultRiwayaEnum>[
  _$institutionResponseDefaultRiwayaEnum_WARSH,
  _$institutionResponseDefaultRiwayaEnum_HAFS,
]);

const InstitutionResponseKindEnum _$institutionResponseKindEnum_MOSQUE =
    const InstitutionResponseKindEnum._('MOSQUE');
const InstitutionResponseKindEnum _$institutionResponseKindEnum_SCHOOL =
    const InstitutionResponseKindEnum._('SCHOOL');
const InstitutionResponseKindEnum _$institutionResponseKindEnum_OTHER =
    const InstitutionResponseKindEnum._('OTHER');

InstitutionResponseKindEnum _$institutionResponseKindEnumValueOf(String name) {
  switch (name) {
    case 'MOSQUE':
      return _$institutionResponseKindEnum_MOSQUE;
    case 'SCHOOL':
      return _$institutionResponseKindEnum_SCHOOL;
    case 'OTHER':
      return _$institutionResponseKindEnum_OTHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<InstitutionResponseKindEnum>
    _$institutionResponseKindEnumValues =
    BuiltSet<InstitutionResponseKindEnum>(const <InstitutionResponseKindEnum>[
  _$institutionResponseKindEnum_MOSQUE,
  _$institutionResponseKindEnum_SCHOOL,
  _$institutionResponseKindEnum_OTHER,
]);

Serializer<InstitutionResponseDefaultRiwayaEnum>
    _$institutionResponseDefaultRiwayaEnumSerializer =
    _$InstitutionResponseDefaultRiwayaEnumSerializer();
Serializer<InstitutionResponseKindEnum>
    _$institutionResponseKindEnumSerializer =
    _$InstitutionResponseKindEnumSerializer();

class _$InstitutionResponseDefaultRiwayaEnumSerializer
    implements PrimitiveSerializer<InstitutionResponseDefaultRiwayaEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };

  @override
  final Iterable<Type> types = const <Type>[
    InstitutionResponseDefaultRiwayaEnum
  ];
  @override
  final String wireName = 'InstitutionResponseDefaultRiwayaEnum';

  @override
  Object serialize(
          Serializers serializers, InstitutionResponseDefaultRiwayaEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  InstitutionResponseDefaultRiwayaEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      InstitutionResponseDefaultRiwayaEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$InstitutionResponseKindEnumSerializer
    implements PrimitiveSerializer<InstitutionResponseKindEnum> {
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
  final Iterable<Type> types = const <Type>[InstitutionResponseKindEnum];
  @override
  final String wireName = 'InstitutionResponseKindEnum';

  @override
  Object serialize(Serializers serializers, InstitutionResponseKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  InstitutionResponseKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      InstitutionResponseKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$InstitutionResponse extends InstitutionResponse {
  @override
  final String? city;
  @override
  final InstitutionResponseDefaultRiwayaEnum defaultRiwaya;
  @override
  final String id;
  @override
  final InstitutionResponseKindEnum kind;
  @override
  final String name;
  @override
  final int revisionIntervalDays;
  @override
  final String timezone;

  factory _$InstitutionResponse(
          [void Function(InstitutionResponseBuilder)? updates]) =>
      (InstitutionResponseBuilder()..update(updates))._build();

  _$InstitutionResponse._(
      {this.city,
      required this.defaultRiwaya,
      required this.id,
      required this.kind,
      required this.name,
      required this.revisionIntervalDays,
      required this.timezone})
      : super._();
  @override
  InstitutionResponse rebuild(
          void Function(InstitutionResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InstitutionResponseBuilder toBuilder() =>
      InstitutionResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InstitutionResponse &&
        city == other.city &&
        defaultRiwaya == other.defaultRiwaya &&
        id == other.id &&
        kind == other.kind &&
        name == other.name &&
        revisionIntervalDays == other.revisionIntervalDays &&
        timezone == other.timezone;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, city.hashCode);
    _$hash = $jc(_$hash, defaultRiwaya.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, revisionIntervalDays.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InstitutionResponse')
          ..add('city', city)
          ..add('defaultRiwaya', defaultRiwaya)
          ..add('id', id)
          ..add('kind', kind)
          ..add('name', name)
          ..add('revisionIntervalDays', revisionIntervalDays)
          ..add('timezone', timezone))
        .toString();
  }
}

class InstitutionResponseBuilder
    implements Builder<InstitutionResponse, InstitutionResponseBuilder> {
  _$InstitutionResponse? _$v;

  String? _city;
  String? get city => _$this._city;
  set city(String? city) => _$this._city = city;

  InstitutionResponseDefaultRiwayaEnum? _defaultRiwaya;
  InstitutionResponseDefaultRiwayaEnum? get defaultRiwaya =>
      _$this._defaultRiwaya;
  set defaultRiwaya(InstitutionResponseDefaultRiwayaEnum? defaultRiwaya) =>
      _$this._defaultRiwaya = defaultRiwaya;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  InstitutionResponseKindEnum? _kind;
  InstitutionResponseKindEnum? get kind => _$this._kind;
  set kind(InstitutionResponseKindEnum? kind) => _$this._kind = kind;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _revisionIntervalDays;
  int? get revisionIntervalDays => _$this._revisionIntervalDays;
  set revisionIntervalDays(int? revisionIntervalDays) =>
      _$this._revisionIntervalDays = revisionIntervalDays;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  InstitutionResponseBuilder() {
    InstitutionResponse._defaults(this);
  }

  InstitutionResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _city = $v.city;
      _defaultRiwaya = $v.defaultRiwaya;
      _id = $v.id;
      _kind = $v.kind;
      _name = $v.name;
      _revisionIntervalDays = $v.revisionIntervalDays;
      _timezone = $v.timezone;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InstitutionResponse other) {
    _$v = other as _$InstitutionResponse;
  }

  @override
  void update(void Function(InstitutionResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InstitutionResponse build() => _build();

  _$InstitutionResponse _build() {
    final _$result = _$v ??
        _$InstitutionResponse._(
          city: city,
          defaultRiwaya: BuiltValueNullFieldError.checkNotNull(
              defaultRiwaya, r'InstitutionResponse', 'defaultRiwaya'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'InstitutionResponse', 'id'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'InstitutionResponse', 'kind'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'InstitutionResponse', 'name'),
          revisionIntervalDays: BuiltValueNullFieldError.checkNotNull(
              revisionIntervalDays,
              r'InstitutionResponse',
              'revisionIntervalDays'),
          timezone: BuiltValueNullFieldError.checkNotNull(
              timezone, r'InstitutionResponse', 'timezone'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
