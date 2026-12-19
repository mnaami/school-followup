// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'last_result_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const LastResultDtoKindEnum _$lastResultDtoKindEnum_NEW =
    const LastResultDtoKindEnum._('NEW');
const LastResultDtoKindEnum _$lastResultDtoKindEnum_REVISION =
    const LastResultDtoKindEnum._('REVISION');
const LastResultDtoKindEnum _$lastResultDtoKindEnum_BASELINE =
    const LastResultDtoKindEnum._('BASELINE');

LastResultDtoKindEnum _$lastResultDtoKindEnumValueOf(String name) {
  switch (name) {
    case 'NEW':
      return _$lastResultDtoKindEnum_NEW;
    case 'REVISION':
      return _$lastResultDtoKindEnum_REVISION;
    case 'BASELINE':
      return _$lastResultDtoKindEnum_BASELINE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<LastResultDtoKindEnum> _$lastResultDtoKindEnumValues =
    BuiltSet<LastResultDtoKindEnum>(const <LastResultDtoKindEnum>[
  _$lastResultDtoKindEnum_NEW,
  _$lastResultDtoKindEnum_REVISION,
  _$lastResultDtoKindEnum_BASELINE,
]);

Serializer<LastResultDtoKindEnum> _$lastResultDtoKindEnumSerializer =
    _$LastResultDtoKindEnumSerializer();

class _$LastResultDtoKindEnumSerializer
    implements PrimitiveSerializer<LastResultDtoKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'NEW': 'NEW',
    'REVISION': 'REVISION',
    'BASELINE': 'BASELINE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'NEW': 'NEW',
    'REVISION': 'REVISION',
    'BASELINE': 'BASELINE',
  };

  @override
  final Iterable<Type> types = const <Type>[LastResultDtoKindEnum];
  @override
  final String wireName = 'LastResultDtoKindEnum';

  @override
  Object serialize(Serializers serializers, LastResultDtoKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  LastResultDtoKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      LastResultDtoKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$LastResultDto extends LastResultDto {
  @override
  final Date date;
  @override
  final LastResultDtoKindEnum kind;
  @override
  final String? ratingLabel;

  factory _$LastResultDto([void Function(LastResultDtoBuilder)? updates]) =>
      (LastResultDtoBuilder()..update(updates))._build();

  _$LastResultDto._({required this.date, required this.kind, this.ratingLabel})
      : super._();
  @override
  LastResultDto rebuild(void Function(LastResultDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LastResultDtoBuilder toBuilder() => LastResultDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LastResultDto &&
        date == other.date &&
        kind == other.kind &&
        ratingLabel == other.ratingLabel;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, ratingLabel.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LastResultDto')
          ..add('date', date)
          ..add('kind', kind)
          ..add('ratingLabel', ratingLabel))
        .toString();
  }
}

class LastResultDtoBuilder
    implements Builder<LastResultDto, LastResultDtoBuilder> {
  _$LastResultDto? _$v;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  LastResultDtoKindEnum? _kind;
  LastResultDtoKindEnum? get kind => _$this._kind;
  set kind(LastResultDtoKindEnum? kind) => _$this._kind = kind;

  String? _ratingLabel;
  String? get ratingLabel => _$this._ratingLabel;
  set ratingLabel(String? ratingLabel) => _$this._ratingLabel = ratingLabel;

  LastResultDtoBuilder() {
    LastResultDto._defaults(this);
  }

  LastResultDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _date = $v.date;
      _kind = $v.kind;
      _ratingLabel = $v.ratingLabel;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LastResultDto other) {
    _$v = other as _$LastResultDto;
  }

  @override
  void update(void Function(LastResultDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LastResultDto build() => _build();

  _$LastResultDto _build() {
    final _$result = _$v ??
        _$LastResultDto._(
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'LastResultDto', 'date'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'LastResultDto', 'kind'),
          ratingLabel: ratingLabel,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
