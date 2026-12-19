// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quran_structure_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const QuranStructureDtoRiwayaEnum _$quranStructureDtoRiwayaEnum_WARSH =
    const QuranStructureDtoRiwayaEnum._('WARSH');
const QuranStructureDtoRiwayaEnum _$quranStructureDtoRiwayaEnum_HAFS =
    const QuranStructureDtoRiwayaEnum._('HAFS');

QuranStructureDtoRiwayaEnum _$quranStructureDtoRiwayaEnumValueOf(String name) {
  switch (name) {
    case 'WARSH':
      return _$quranStructureDtoRiwayaEnum_WARSH;
    case 'HAFS':
      return _$quranStructureDtoRiwayaEnum_HAFS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<QuranStructureDtoRiwayaEnum>
    _$quranStructureDtoRiwayaEnumValues =
    BuiltSet<QuranStructureDtoRiwayaEnum>(const <QuranStructureDtoRiwayaEnum>[
  _$quranStructureDtoRiwayaEnum_WARSH,
  _$quranStructureDtoRiwayaEnum_HAFS,
]);

const QuranStructureDtoSmallDivisionEnum
    _$quranStructureDtoSmallDivisionEnum_JUZ =
    const QuranStructureDtoSmallDivisionEnum._('JUZ');
const QuranStructureDtoSmallDivisionEnum
    _$quranStructureDtoSmallDivisionEnum_HIZB =
    const QuranStructureDtoSmallDivisionEnum._('HIZB');
const QuranStructureDtoSmallDivisionEnum
    _$quranStructureDtoSmallDivisionEnum_THUMN =
    const QuranStructureDtoSmallDivisionEnum._('THUMN');
const QuranStructureDtoSmallDivisionEnum
    _$quranStructureDtoSmallDivisionEnum_RUB =
    const QuranStructureDtoSmallDivisionEnum._('RUB');

QuranStructureDtoSmallDivisionEnum _$quranStructureDtoSmallDivisionEnumValueOf(
    String name) {
  switch (name) {
    case 'JUZ':
      return _$quranStructureDtoSmallDivisionEnum_JUZ;
    case 'HIZB':
      return _$quranStructureDtoSmallDivisionEnum_HIZB;
    case 'THUMN':
      return _$quranStructureDtoSmallDivisionEnum_THUMN;
    case 'RUB':
      return _$quranStructureDtoSmallDivisionEnum_RUB;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<QuranStructureDtoSmallDivisionEnum>
    _$quranStructureDtoSmallDivisionEnumValues = BuiltSet<
        QuranStructureDtoSmallDivisionEnum>(const <QuranStructureDtoSmallDivisionEnum>[
  _$quranStructureDtoSmallDivisionEnum_JUZ,
  _$quranStructureDtoSmallDivisionEnum_HIZB,
  _$quranStructureDtoSmallDivisionEnum_THUMN,
  _$quranStructureDtoSmallDivisionEnum_RUB,
]);

Serializer<QuranStructureDtoRiwayaEnum>
    _$quranStructureDtoRiwayaEnumSerializer =
    _$QuranStructureDtoRiwayaEnumSerializer();
Serializer<QuranStructureDtoSmallDivisionEnum>
    _$quranStructureDtoSmallDivisionEnumSerializer =
    _$QuranStructureDtoSmallDivisionEnumSerializer();

class _$QuranStructureDtoRiwayaEnumSerializer
    implements PrimitiveSerializer<QuranStructureDtoRiwayaEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };

  @override
  final Iterable<Type> types = const <Type>[QuranStructureDtoRiwayaEnum];
  @override
  final String wireName = 'QuranStructureDtoRiwayaEnum';

  @override
  Object serialize(Serializers serializers, QuranStructureDtoRiwayaEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  QuranStructureDtoRiwayaEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      QuranStructureDtoRiwayaEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$QuranStructureDtoSmallDivisionEnumSerializer
    implements PrimitiveSerializer<QuranStructureDtoSmallDivisionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'JUZ': 'JUZ',
    'HIZB': 'HIZB',
    'THUMN': 'THUMN',
    'RUB': 'RUB',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'JUZ': 'JUZ',
    'HIZB': 'HIZB',
    'THUMN': 'THUMN',
    'RUB': 'RUB',
  };

  @override
  final Iterable<Type> types = const <Type>[QuranStructureDtoSmallDivisionEnum];
  @override
  final String wireName = 'QuranStructureDtoSmallDivisionEnum';

  @override
  Object serialize(
          Serializers serializers, QuranStructureDtoSmallDivisionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  QuranStructureDtoSmallDivisionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      QuranStructureDtoSmallDivisionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$QuranStructureDto extends QuranStructureDto {
  @override
  final int ayahCount;
  @override
  final String dataVersion;
  @override
  final BuiltMap<String, BuiltList<int>> divisions;
  @override
  final QuranStructureDtoRiwayaEnum riwaya;
  @override
  final QuranStructureDtoSmallDivisionEnum smallDivision;
  @override
  final BuiltList<SurahDto> surahs;

  factory _$QuranStructureDto(
          [void Function(QuranStructureDtoBuilder)? updates]) =>
      (QuranStructureDtoBuilder()..update(updates))._build();

  _$QuranStructureDto._(
      {required this.ayahCount,
      required this.dataVersion,
      required this.divisions,
      required this.riwaya,
      required this.smallDivision,
      required this.surahs})
      : super._();
  @override
  QuranStructureDto rebuild(void Function(QuranStructureDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  QuranStructureDtoBuilder toBuilder() =>
      QuranStructureDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is QuranStructureDto &&
        ayahCount == other.ayahCount &&
        dataVersion == other.dataVersion &&
        divisions == other.divisions &&
        riwaya == other.riwaya &&
        smallDivision == other.smallDivision &&
        surahs == other.surahs;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, ayahCount.hashCode);
    _$hash = $jc(_$hash, dataVersion.hashCode);
    _$hash = $jc(_$hash, divisions.hashCode);
    _$hash = $jc(_$hash, riwaya.hashCode);
    _$hash = $jc(_$hash, smallDivision.hashCode);
    _$hash = $jc(_$hash, surahs.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'QuranStructureDto')
          ..add('ayahCount', ayahCount)
          ..add('dataVersion', dataVersion)
          ..add('divisions', divisions)
          ..add('riwaya', riwaya)
          ..add('smallDivision', smallDivision)
          ..add('surahs', surahs))
        .toString();
  }
}

class QuranStructureDtoBuilder
    implements Builder<QuranStructureDto, QuranStructureDtoBuilder> {
  _$QuranStructureDto? _$v;

  int? _ayahCount;
  int? get ayahCount => _$this._ayahCount;
  set ayahCount(int? ayahCount) => _$this._ayahCount = ayahCount;

  String? _dataVersion;
  String? get dataVersion => _$this._dataVersion;
  set dataVersion(String? dataVersion) => _$this._dataVersion = dataVersion;

  MapBuilder<String, BuiltList<int>>? _divisions;
  MapBuilder<String, BuiltList<int>> get divisions =>
      _$this._divisions ??= MapBuilder<String, BuiltList<int>>();
  set divisions(MapBuilder<String, BuiltList<int>>? divisions) =>
      _$this._divisions = divisions;

  QuranStructureDtoRiwayaEnum? _riwaya;
  QuranStructureDtoRiwayaEnum? get riwaya => _$this._riwaya;
  set riwaya(QuranStructureDtoRiwayaEnum? riwaya) => _$this._riwaya = riwaya;

  QuranStructureDtoSmallDivisionEnum? _smallDivision;
  QuranStructureDtoSmallDivisionEnum? get smallDivision =>
      _$this._smallDivision;
  set smallDivision(QuranStructureDtoSmallDivisionEnum? smallDivision) =>
      _$this._smallDivision = smallDivision;

  ListBuilder<SurahDto>? _surahs;
  ListBuilder<SurahDto> get surahs =>
      _$this._surahs ??= ListBuilder<SurahDto>();
  set surahs(ListBuilder<SurahDto>? surahs) => _$this._surahs = surahs;

  QuranStructureDtoBuilder() {
    QuranStructureDto._defaults(this);
  }

  QuranStructureDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _ayahCount = $v.ayahCount;
      _dataVersion = $v.dataVersion;
      _divisions = $v.divisions.toBuilder();
      _riwaya = $v.riwaya;
      _smallDivision = $v.smallDivision;
      _surahs = $v.surahs.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(QuranStructureDto other) {
    _$v = other as _$QuranStructureDto;
  }

  @override
  void update(void Function(QuranStructureDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  QuranStructureDto build() => _build();

  _$QuranStructureDto _build() {
    _$QuranStructureDto _$result;
    try {
      _$result = _$v ??
          _$QuranStructureDto._(
            ayahCount: BuiltValueNullFieldError.checkNotNull(
                ayahCount, r'QuranStructureDto', 'ayahCount'),
            dataVersion: BuiltValueNullFieldError.checkNotNull(
                dataVersion, r'QuranStructureDto', 'dataVersion'),
            divisions: divisions.build(),
            riwaya: BuiltValueNullFieldError.checkNotNull(
                riwaya, r'QuranStructureDto', 'riwaya'),
            smallDivision: BuiltValueNullFieldError.checkNotNull(
                smallDivision, r'QuranStructureDto', 'smallDivision'),
            surahs: surahs.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'divisions';
        divisions.build();

        _$failedField = 'surahs';
        surahs.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'QuranStructureDto', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
