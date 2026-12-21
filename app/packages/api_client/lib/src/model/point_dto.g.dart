// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'point_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PointDtoPrayerEnum _$pointDtoPrayerEnum_FAJR =
    const PointDtoPrayerEnum._('FAJR');
const PointDtoPrayerEnum _$pointDtoPrayerEnum_DHUHR =
    const PointDtoPrayerEnum._('DHUHR');
const PointDtoPrayerEnum _$pointDtoPrayerEnum_ASR =
    const PointDtoPrayerEnum._('ASR');
const PointDtoPrayerEnum _$pointDtoPrayerEnum_MAGHRIB =
    const PointDtoPrayerEnum._('MAGHRIB');
const PointDtoPrayerEnum _$pointDtoPrayerEnum_ISHA =
    const PointDtoPrayerEnum._('ISHA');

PointDtoPrayerEnum _$pointDtoPrayerEnumValueOf(String name) {
  switch (name) {
    case 'FAJR':
      return _$pointDtoPrayerEnum_FAJR;
    case 'DHUHR':
      return _$pointDtoPrayerEnum_DHUHR;
    case 'ASR':
      return _$pointDtoPrayerEnum_ASR;
    case 'MAGHRIB':
      return _$pointDtoPrayerEnum_MAGHRIB;
    case 'ISHA':
      return _$pointDtoPrayerEnum_ISHA;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PointDtoPrayerEnum> _$pointDtoPrayerEnumValues =
    BuiltSet<PointDtoPrayerEnum>(const <PointDtoPrayerEnum>[
  _$pointDtoPrayerEnum_FAJR,
  _$pointDtoPrayerEnum_DHUHR,
  _$pointDtoPrayerEnum_ASR,
  _$pointDtoPrayerEnum_MAGHRIB,
  _$pointDtoPrayerEnum_ISHA,
]);

Serializer<PointDtoPrayerEnum> _$pointDtoPrayerEnumSerializer =
    _$PointDtoPrayerEnumSerializer();

class _$PointDtoPrayerEnumSerializer
    implements PrimitiveSerializer<PointDtoPrayerEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'FAJR': 'FAJR',
    'DHUHR': 'DHUHR',
    'ASR': 'ASR',
    'MAGHRIB': 'MAGHRIB',
    'ISHA': 'ISHA',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'FAJR': 'FAJR',
    'DHUHR': 'DHUHR',
    'ASR': 'ASR',
    'MAGHRIB': 'MAGHRIB',
    'ISHA': 'ISHA',
  };

  @override
  final Iterable<Type> types = const <Type>[PointDtoPrayerEnum];
  @override
  final String wireName = 'PointDtoPrayerEnum';

  @override
  Object serialize(Serializers serializers, PointDtoPrayerEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PointDtoPrayerEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PointDtoPrayerEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PointDto extends PointDto {
  @override
  final PointDtoPrayerEnum? prayer;
  @override
  final String? time;

  factory _$PointDto([void Function(PointDtoBuilder)? updates]) =>
      (PointDtoBuilder()..update(updates))._build();

  _$PointDto._({this.prayer, this.time}) : super._();
  @override
  PointDto rebuild(void Function(PointDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PointDtoBuilder toBuilder() => PointDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PointDto && prayer == other.prayer && time == other.time;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, prayer.hashCode);
    _$hash = $jc(_$hash, time.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PointDto')
          ..add('prayer', prayer)
          ..add('time', time))
        .toString();
  }
}

class PointDtoBuilder implements Builder<PointDto, PointDtoBuilder> {
  _$PointDto? _$v;

  PointDtoPrayerEnum? _prayer;
  PointDtoPrayerEnum? get prayer => _$this._prayer;
  set prayer(PointDtoPrayerEnum? prayer) => _$this._prayer = prayer;

  String? _time;
  String? get time => _$this._time;
  set time(String? time) => _$this._time = time;

  PointDtoBuilder() {
    PointDto._defaults(this);
  }

  PointDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _prayer = $v.prayer;
      _time = $v.time;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PointDto other) {
    _$v = other as _$PointDto;
  }

  @override
  void update(void Function(PointDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PointDto build() => _build();

  _$PointDto _build() {
    final _$result = _$v ??
        _$PointDto._(
          prayer: prayer,
          time: time,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
