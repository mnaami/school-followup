// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scheduled_slot_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ScheduledSlotDto extends ScheduledSlotDto {
  @override
  final PointDto? end;
  @override
  final String? endsAt;
  @override
  final Date nextDate;
  @override
  final PointDto start;
  @override
  final String? startsAt;
  @override
  final int weekday;

  factory _$ScheduledSlotDto(
          [void Function(ScheduledSlotDtoBuilder)? updates]) =>
      (ScheduledSlotDtoBuilder()..update(updates))._build();

  _$ScheduledSlotDto._(
      {this.end,
      this.endsAt,
      required this.nextDate,
      required this.start,
      this.startsAt,
      required this.weekday})
      : super._();
  @override
  ScheduledSlotDto rebuild(void Function(ScheduledSlotDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ScheduledSlotDtoBuilder toBuilder() =>
      ScheduledSlotDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ScheduledSlotDto &&
        end == other.end &&
        endsAt == other.endsAt &&
        nextDate == other.nextDate &&
        start == other.start &&
        startsAt == other.startsAt &&
        weekday == other.weekday;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jc(_$hash, endsAt.hashCode);
    _$hash = $jc(_$hash, nextDate.hashCode);
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, startsAt.hashCode);
    _$hash = $jc(_$hash, weekday.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ScheduledSlotDto')
          ..add('end', end)
          ..add('endsAt', endsAt)
          ..add('nextDate', nextDate)
          ..add('start', start)
          ..add('startsAt', startsAt)
          ..add('weekday', weekday))
        .toString();
  }
}

class ScheduledSlotDtoBuilder
    implements Builder<ScheduledSlotDto, ScheduledSlotDtoBuilder> {
  _$ScheduledSlotDto? _$v;

  PointDtoBuilder? _end;
  PointDtoBuilder get end => _$this._end ??= PointDtoBuilder();
  set end(PointDtoBuilder? end) => _$this._end = end;

  String? _endsAt;
  String? get endsAt => _$this._endsAt;
  set endsAt(String? endsAt) => _$this._endsAt = endsAt;

  Date? _nextDate;
  Date? get nextDate => _$this._nextDate;
  set nextDate(Date? nextDate) => _$this._nextDate = nextDate;

  PointDtoBuilder? _start;
  PointDtoBuilder get start => _$this._start ??= PointDtoBuilder();
  set start(PointDtoBuilder? start) => _$this._start = start;

  String? _startsAt;
  String? get startsAt => _$this._startsAt;
  set startsAt(String? startsAt) => _$this._startsAt = startsAt;

  int? _weekday;
  int? get weekday => _$this._weekday;
  set weekday(int? weekday) => _$this._weekday = weekday;

  ScheduledSlotDtoBuilder() {
    ScheduledSlotDto._defaults(this);
  }

  ScheduledSlotDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _end = $v.end?.toBuilder();
      _endsAt = $v.endsAt;
      _nextDate = $v.nextDate;
      _start = $v.start.toBuilder();
      _startsAt = $v.startsAt;
      _weekday = $v.weekday;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ScheduledSlotDto other) {
    _$v = other as _$ScheduledSlotDto;
  }

  @override
  void update(void Function(ScheduledSlotDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ScheduledSlotDto build() => _build();

  _$ScheduledSlotDto _build() {
    _$ScheduledSlotDto _$result;
    try {
      _$result = _$v ??
          _$ScheduledSlotDto._(
            end: _end?.build(),
            endsAt: endsAt,
            nextDate: BuiltValueNullFieldError.checkNotNull(
                nextDate, r'ScheduledSlotDto', 'nextDate'),
            start: start.build(),
            startsAt: startsAt,
            weekday: BuiltValueNullFieldError.checkNotNull(
                weekday, r'ScheduledSlotDto', 'weekday'),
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
            r'ScheduledSlotDto', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
