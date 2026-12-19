// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'institution_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const InstitutionRequestDefaultRiwayaEnum
    _$institutionRequestDefaultRiwayaEnum_WARSH =
    const InstitutionRequestDefaultRiwayaEnum._('WARSH');
const InstitutionRequestDefaultRiwayaEnum
    _$institutionRequestDefaultRiwayaEnum_HAFS =
    const InstitutionRequestDefaultRiwayaEnum._('HAFS');

InstitutionRequestDefaultRiwayaEnum
    _$institutionRequestDefaultRiwayaEnumValueOf(String name) {
  switch (name) {
    case 'WARSH':
      return _$institutionRequestDefaultRiwayaEnum_WARSH;
    case 'HAFS':
      return _$institutionRequestDefaultRiwayaEnum_HAFS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<InstitutionRequestDefaultRiwayaEnum>
    _$institutionRequestDefaultRiwayaEnumValues = BuiltSet<
        InstitutionRequestDefaultRiwayaEnum>(const <InstitutionRequestDefaultRiwayaEnum>[
  _$institutionRequestDefaultRiwayaEnum_WARSH,
  _$institutionRequestDefaultRiwayaEnum_HAFS,
]);

const InstitutionRequestKindEnum _$institutionRequestKindEnum_MOSQUE =
    const InstitutionRequestKindEnum._('MOSQUE');
const InstitutionRequestKindEnum _$institutionRequestKindEnum_SCHOOL =
    const InstitutionRequestKindEnum._('SCHOOL');
const InstitutionRequestKindEnum _$institutionRequestKindEnum_OTHER =
    const InstitutionRequestKindEnum._('OTHER');

InstitutionRequestKindEnum _$institutionRequestKindEnumValueOf(String name) {
  switch (name) {
    case 'MOSQUE':
      return _$institutionRequestKindEnum_MOSQUE;
    case 'SCHOOL':
      return _$institutionRequestKindEnum_SCHOOL;
    case 'OTHER':
      return _$institutionRequestKindEnum_OTHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<InstitutionRequestKindEnum> _$institutionRequestKindEnumValues =
    BuiltSet<InstitutionRequestKindEnum>(const <InstitutionRequestKindEnum>[
  _$institutionRequestKindEnum_MOSQUE,
  _$institutionRequestKindEnum_SCHOOL,
  _$institutionRequestKindEnum_OTHER,
]);

Serializer<InstitutionRequestDefaultRiwayaEnum>
    _$institutionRequestDefaultRiwayaEnumSerializer =
    _$InstitutionRequestDefaultRiwayaEnumSerializer();
Serializer<InstitutionRequestKindEnum> _$institutionRequestKindEnumSerializer =
    _$InstitutionRequestKindEnumSerializer();

class _$InstitutionRequestDefaultRiwayaEnumSerializer
    implements PrimitiveSerializer<InstitutionRequestDefaultRiwayaEnum> {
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
    InstitutionRequestDefaultRiwayaEnum
  ];
  @override
  final String wireName = 'InstitutionRequestDefaultRiwayaEnum';

  @override
  Object serialize(
          Serializers serializers, InstitutionRequestDefaultRiwayaEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  InstitutionRequestDefaultRiwayaEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      InstitutionRequestDefaultRiwayaEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$InstitutionRequestKindEnumSerializer
    implements PrimitiveSerializer<InstitutionRequestKindEnum> {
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
  final Iterable<Type> types = const <Type>[InstitutionRequestKindEnum];
  @override
  final String wireName = 'InstitutionRequestKindEnum';

  @override
  Object serialize(Serializers serializers, InstitutionRequestKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  InstitutionRequestKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      InstitutionRequestKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$InstitutionRequest extends InstitutionRequest {
  @override
  final String? city;
  @override
  final InstitutionRequestDefaultRiwayaEnum? defaultRiwaya;
  @override
  final InstitutionRequestKindEnum kind;
  @override
  final String name;
  @override
  final int? revisionIntervalDays;
  @override
  final String? timezone;

  factory _$InstitutionRequest(
          [void Function(InstitutionRequestBuilder)? updates]) =>
      (InstitutionRequestBuilder()..update(updates))._build();

  _$InstitutionRequest._(
      {this.city,
      this.defaultRiwaya,
      required this.kind,
      required this.name,
      this.revisionIntervalDays,
      this.timezone})
      : super._();
  @override
  InstitutionRequest rebuild(
          void Function(InstitutionRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InstitutionRequestBuilder toBuilder() =>
      InstitutionRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InstitutionRequest &&
        city == other.city &&
        defaultRiwaya == other.defaultRiwaya &&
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
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, revisionIntervalDays.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InstitutionRequest')
          ..add('city', city)
          ..add('defaultRiwaya', defaultRiwaya)
          ..add('kind', kind)
          ..add('name', name)
          ..add('revisionIntervalDays', revisionIntervalDays)
          ..add('timezone', timezone))
        .toString();
  }
}

class InstitutionRequestBuilder
    implements Builder<InstitutionRequest, InstitutionRequestBuilder> {
  _$InstitutionRequest? _$v;

  String? _city;
  String? get city => _$this._city;
  set city(String? city) => _$this._city = city;

  InstitutionRequestDefaultRiwayaEnum? _defaultRiwaya;
  InstitutionRequestDefaultRiwayaEnum? get defaultRiwaya =>
      _$this._defaultRiwaya;
  set defaultRiwaya(InstitutionRequestDefaultRiwayaEnum? defaultRiwaya) =>
      _$this._defaultRiwaya = defaultRiwaya;

  InstitutionRequestKindEnum? _kind;
  InstitutionRequestKindEnum? get kind => _$this._kind;
  set kind(InstitutionRequestKindEnum? kind) => _$this._kind = kind;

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

  InstitutionRequestBuilder() {
    InstitutionRequest._defaults(this);
  }

  InstitutionRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _city = $v.city;
      _defaultRiwaya = $v.defaultRiwaya;
      _kind = $v.kind;
      _name = $v.name;
      _revisionIntervalDays = $v.revisionIntervalDays;
      _timezone = $v.timezone;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InstitutionRequest other) {
    _$v = other as _$InstitutionRequest;
  }

  @override
  void update(void Function(InstitutionRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InstitutionRequest build() => _build();

  _$InstitutionRequest _build() {
    final _$result = _$v ??
        _$InstitutionRequest._(
          city: city,
          defaultRiwaya: defaultRiwaya,
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'InstitutionRequest', 'kind'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'InstitutionRequest', 'name'),
          revisionIntervalDays: revisionIntervalDays,
          timezone: timezone,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
