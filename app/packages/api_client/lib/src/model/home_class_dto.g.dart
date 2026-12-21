// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_class_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$HomeClassDto extends HomeClassDto {
  @override
  final String classId;
  @override
  final Date? lastSessionDate;
  @override
  final String name;
  @override
  final OccurrenceDto? next;
  @override
  final bool recordedToday;
  @override
  final int studentCount;
  @override
  final BuiltList<OccurrenceDto> today;

  factory _$HomeClassDto([void Function(HomeClassDtoBuilder)? updates]) =>
      (HomeClassDtoBuilder()..update(updates))._build();

  _$HomeClassDto._(
      {required this.classId,
      this.lastSessionDate,
      required this.name,
      this.next,
      required this.recordedToday,
      required this.studentCount,
      required this.today})
      : super._();
  @override
  HomeClassDto rebuild(void Function(HomeClassDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  HomeClassDtoBuilder toBuilder() => HomeClassDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is HomeClassDto &&
        classId == other.classId &&
        lastSessionDate == other.lastSessionDate &&
        name == other.name &&
        next == other.next &&
        recordedToday == other.recordedToday &&
        studentCount == other.studentCount &&
        today == other.today;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, classId.hashCode);
    _$hash = $jc(_$hash, lastSessionDate.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, next.hashCode);
    _$hash = $jc(_$hash, recordedToday.hashCode);
    _$hash = $jc(_$hash, studentCount.hashCode);
    _$hash = $jc(_$hash, today.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'HomeClassDto')
          ..add('classId', classId)
          ..add('lastSessionDate', lastSessionDate)
          ..add('name', name)
          ..add('next', next)
          ..add('recordedToday', recordedToday)
          ..add('studentCount', studentCount)
          ..add('today', today))
        .toString();
  }
}

class HomeClassDtoBuilder
    implements Builder<HomeClassDto, HomeClassDtoBuilder> {
  _$HomeClassDto? _$v;

  String? _classId;
  String? get classId => _$this._classId;
  set classId(String? classId) => _$this._classId = classId;

  Date? _lastSessionDate;
  Date? get lastSessionDate => _$this._lastSessionDate;
  set lastSessionDate(Date? lastSessionDate) =>
      _$this._lastSessionDate = lastSessionDate;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  OccurrenceDtoBuilder? _next;
  OccurrenceDtoBuilder get next => _$this._next ??= OccurrenceDtoBuilder();
  set next(OccurrenceDtoBuilder? next) => _$this._next = next;

  bool? _recordedToday;
  bool? get recordedToday => _$this._recordedToday;
  set recordedToday(bool? recordedToday) =>
      _$this._recordedToday = recordedToday;

  int? _studentCount;
  int? get studentCount => _$this._studentCount;
  set studentCount(int? studentCount) => _$this._studentCount = studentCount;

  ListBuilder<OccurrenceDto>? _today;
  ListBuilder<OccurrenceDto> get today =>
      _$this._today ??= ListBuilder<OccurrenceDto>();
  set today(ListBuilder<OccurrenceDto>? today) => _$this._today = today;

  HomeClassDtoBuilder() {
    HomeClassDto._defaults(this);
  }

  HomeClassDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _classId = $v.classId;
      _lastSessionDate = $v.lastSessionDate;
      _name = $v.name;
      _next = $v.next?.toBuilder();
      _recordedToday = $v.recordedToday;
      _studentCount = $v.studentCount;
      _today = $v.today.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(HomeClassDto other) {
    _$v = other as _$HomeClassDto;
  }

  @override
  void update(void Function(HomeClassDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  HomeClassDto build() => _build();

  _$HomeClassDto _build() {
    _$HomeClassDto _$result;
    try {
      _$result = _$v ??
          _$HomeClassDto._(
            classId: BuiltValueNullFieldError.checkNotNull(
                classId, r'HomeClassDto', 'classId'),
            lastSessionDate: lastSessionDate,
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'HomeClassDto', 'name'),
            next: _next?.build(),
            recordedToday: BuiltValueNullFieldError.checkNotNull(
                recordedToday, r'HomeClassDto', 'recordedToday'),
            studentCount: BuiltValueNullFieldError.checkNotNull(
                studentCount, r'HomeClassDto', 'studentCount'),
            today: today.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'next';
        _next?.build();

        _$failedField = 'today';
        today.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'HomeClassDto', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
