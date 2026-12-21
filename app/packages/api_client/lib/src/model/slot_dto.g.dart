// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SlotDto extends SlotDto {
  @override
  final PointDto? end;
  @override
  final PointDto start;
  @override
  final int weekday;

  factory _$SlotDto([void Function(SlotDtoBuilder)? updates]) =>
      (SlotDtoBuilder()..update(updates))._build();

  _$SlotDto._({this.end, required this.start, required this.weekday})
      : super._();
  @override
  SlotDto rebuild(void Function(SlotDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SlotDtoBuilder toBuilder() => SlotDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SlotDto &&
        end == other.end &&
        start == other.start &&
        weekday == other.weekday;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, weekday.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SlotDto')
          ..add('end', end)
          ..add('start', start)
          ..add('weekday', weekday))
        .toString();
  }
}

class SlotDtoBuilder implements Builder<SlotDto, SlotDtoBuilder> {
  _$SlotDto? _$v;

  PointDtoBuilder? _end;
  PointDtoBuilder get end => _$this._end ??= PointDtoBuilder();
  set end(PointDtoBuilder? end) => _$this._end = end;

  PointDtoBuilder? _start;
  PointDtoBuilder get start => _$this._start ??= PointDtoBuilder();
  set start(PointDtoBuilder? start) => _$this._start = start;

  int? _weekday;
  int? get weekday => _$this._weekday;
  set weekday(int? weekday) => _$this._weekday = weekday;

  SlotDtoBuilder() {
    SlotDto._defaults(this);
  }

  SlotDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _end = $v.end?.toBuilder();
      _start = $v.start.toBuilder();
      _weekday = $v.weekday;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SlotDto other) {
    _$v = other as _$SlotDto;
  }

  @override
  void update(void Function(SlotDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SlotDto build() => _build();

  _$SlotDto _build() {
    _$SlotDto _$result;
    try {
      _$result = _$v ??
          _$SlotDto._(
            end: _end?.build(),
            start: start.build(),
            weekday: BuiltValueNullFieldError.checkNotNull(
                weekday, r'SlotDto', 'weekday'),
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
            r'SlotDto', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
