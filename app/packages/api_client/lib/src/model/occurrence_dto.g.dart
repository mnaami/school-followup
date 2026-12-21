// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'occurrence_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OccurrenceDto extends OccurrenceDto {
  @override
  final Date date;
  @override
  final PointDto? end;
  @override
  final String? endsAt;
  @override
  final PointDto start;
  @override
  final String? startsAt;
  @override
  final int weekday;

  factory _$OccurrenceDto([void Function(OccurrenceDtoBuilder)? updates]) =>
      (OccurrenceDtoBuilder()..update(updates))._build();

  _$OccurrenceDto._(
      {required this.date,
      this.end,
      this.endsAt,
      required this.start,
      this.startsAt,
      required this.weekday})
      : super._();
  @override
  OccurrenceDto rebuild(void Function(OccurrenceDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OccurrenceDtoBuilder toBuilder() => OccurrenceDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OccurrenceDto &&
        date == other.date &&
        end == other.end &&
        endsAt == other.endsAt &&
        start == other.start &&
        startsAt == other.startsAt &&
        weekday == other.weekday;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jc(_$hash, endsAt.hashCode);
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, startsAt.hashCode);
    _$hash = $jc(_$hash, weekday.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OccurrenceDto')
          ..add('date', date)
          ..add('end', end)
          ..add('endsAt', endsAt)
          ..add('start', start)
          ..add('startsAt', startsAt)
          ..add('weekday', weekday))
        .toString();
  }
}

class OccurrenceDtoBuilder
    implements Builder<OccurrenceDto, OccurrenceDtoBuilder> {
  _$OccurrenceDto? _$v;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  PointDtoBuilder? _end;
  PointDtoBuilder get end => _$this._end ??= PointDtoBuilder();
  set end(PointDtoBuilder? end) => _$this._end = end;

  String? _endsAt;
  String? get endsAt => _$this._endsAt;
  set endsAt(String? endsAt) => _$this._endsAt = endsAt;

  PointDtoBuilder? _start;
  PointDtoBuilder get start => _$this._start ??= PointDtoBuilder();
  set start(PointDtoBuilder? start) => _$this._start = start;

  String? _startsAt;
  String? get startsAt => _$this._startsAt;
  set startsAt(String? startsAt) => _$this._startsAt = startsAt;

  int? _weekday;
  int? get weekday => _$this._weekday;
  set weekday(int? weekday) => _$this._weekday = weekday;

  OccurrenceDtoBuilder() {
    OccurrenceDto._defaults(this);
  }

  OccurrenceDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _date = $v.date;
      _end = $v.end?.toBuilder();
      _endsAt = $v.endsAt;
      _start = $v.start.toBuilder();
      _startsAt = $v.startsAt;
      _weekday = $v.weekday;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OccurrenceDto other) {
    _$v = other as _$OccurrenceDto;
  }

  @override
  void update(void Function(OccurrenceDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OccurrenceDto build() => _build();

  _$OccurrenceDto _build() {
    _$OccurrenceDto _$result;
    try {
      _$result = _$v ??
          _$OccurrenceDto._(
            date: BuiltValueNullFieldError.checkNotNull(
                date, r'OccurrenceDto', 'date'),
            end: _end?.build(),
            endsAt: endsAt,
            start: start.build(),
            startsAt: startsAt,
            weekday: BuiltValueNullFieldError.checkNotNull(
                weekday, r'OccurrenceDto', 'weekday'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'end';
        _end?.build();

        _$failedField = 'start';
        start.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'OccurrenceDto', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
