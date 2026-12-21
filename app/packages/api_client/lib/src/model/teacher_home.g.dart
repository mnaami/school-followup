// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'teacher_home.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TeacherHome extends TeacherHome {
  @override
  final num? attendanceRate7d;
  @override
  final num? attendanceRatePrevious7d;
  @override
  final int classCount;
  @override
  final BuiltList<HomeClassDto> classes;
  @override
  final int expectedTodayCount;
  @override
  final BuiltList<FollowUpDto> followUp;
  @override
  final int followUpCount;
  @override
  final num newHizbThisMonth;
  @override
  final int recordedTodayCount;

  factory _$TeacherHome([void Function(TeacherHomeBuilder)? updates]) =>
      (TeacherHomeBuilder()..update(updates))._build();

  _$TeacherHome._(
      {this.attendanceRate7d,
      this.attendanceRatePrevious7d,
      required this.classCount,
      required this.classes,
      required this.expectedTodayCount,
      required this.followUp,
      required this.followUpCount,
      required this.newHizbThisMonth,
      required this.recordedTodayCount})
      : super._();
  @override
  TeacherHome rebuild(void Function(TeacherHomeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TeacherHomeBuilder toBuilder() => TeacherHomeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TeacherHome &&
        attendanceRate7d == other.attendanceRate7d &&
        attendanceRatePrevious7d == other.attendanceRatePrevious7d &&
        classCount == other.classCount &&
        classes == other.classes &&
        expectedTodayCount == other.expectedTodayCount &&
        followUp == other.followUp &&
        followUpCount == other.followUpCount &&
        newHizbThisMonth == other.newHizbThisMonth &&
        recordedTodayCount == other.recordedTodayCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, attendanceRate7d.hashCode);
    _$hash = $jc(_$hash, attendanceRatePrevious7d.hashCode);
    _$hash = $jc(_$hash, classCount.hashCode);
    _$hash = $jc(_$hash, classes.hashCode);
    _$hash = $jc(_$hash, expectedTodayCount.hashCode);
    _$hash = $jc(_$hash, followUp.hashCode);
    _$hash = $jc(_$hash, followUpCount.hashCode);
    _$hash = $jc(_$hash, newHizbThisMonth.hashCode);
    _$hash = $jc(_$hash, recordedTodayCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TeacherHome')
          ..add('attendanceRate7d', attendanceRate7d)
          ..add('attendanceRatePrevious7d', attendanceRatePrevious7d)
          ..add('classCount', classCount)
          ..add('classes', classes)
          ..add('expectedTodayCount', expectedTodayCount)
          ..add('followUp', followUp)
          ..add('followUpCount', followUpCount)
          ..add('newHizbThisMonth', newHizbThisMonth)
          ..add('recordedTodayCount', recordedTodayCount))
        .toString();
  }
}

class TeacherHomeBuilder implements Builder<TeacherHome, TeacherHomeBuilder> {
  _$TeacherHome? _$v;

  num? _attendanceRate7d;
  num? get attendanceRate7d => _$this._attendanceRate7d;
  set attendanceRate7d(num? attendanceRate7d) =>
      _$this._attendanceRate7d = attendanceRate7d;

  num? _attendanceRatePrevious7d;
  num? get attendanceRatePrevious7d => _$this._attendanceRatePrevious7d;
  set attendanceRatePrevious7d(num? attendanceRatePrevious7d) =>
      _$this._attendanceRatePrevious7d = attendanceRatePrevious7d;

  int? _classCount;
  int? get classCount => _$this._classCount;
  set classCount(int? classCount) => _$this._classCount = classCount;

  ListBuilder<HomeClassDto>? _classes;
  ListBuilder<HomeClassDto> get classes =>
      _$this._classes ??= ListBuilder<HomeClassDto>();
  set classes(ListBuilder<HomeClassDto>? classes) => _$this._classes = classes;

  int? _expectedTodayCount;
  int? get expectedTodayCount => _$this._expectedTodayCount;
  set expectedTodayCount(int? expectedTodayCount) =>
      _$this._expectedTodayCount = expectedTodayCount;

  ListBuilder<FollowUpDto>? _followUp;
  ListBuilder<FollowUpDto> get followUp =>
      _$this._followUp ??= ListBuilder<FollowUpDto>();
  set followUp(ListBuilder<FollowUpDto>? followUp) =>
      _$this._followUp = followUp;

  int? _followUpCount;
  int? get followUpCount => _$this._followUpCount;
  set followUpCount(int? followUpCount) =>
      _$this._followUpCount = followUpCount;

  num? _newHizbThisMonth;
  num? get newHizbThisMonth => _$this._newHizbThisMonth;
  set newHizbThisMonth(num? newHizbThisMonth) =>
      _$this._newHizbThisMonth = newHizbThisMonth;

  int? _recordedTodayCount;
  int? get recordedTodayCount => _$this._recordedTodayCount;
  set recordedTodayCount(int? recordedTodayCount) =>
      _$this._recordedTodayCount = recordedTodayCount;

  TeacherHomeBuilder() {
    TeacherHome._defaults(this);
  }

  TeacherHomeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _attendanceRate7d = $v.attendanceRate7d;
      _attendanceRatePrevious7d = $v.attendanceRatePrevious7d;
      _classCount = $v.classCount;
      _classes = $v.classes.toBuilder();
      _expectedTodayCount = $v.expectedTodayCount;
      _followUp = $v.followUp.toBuilder();
      _followUpCount = $v.followUpCount;
      _newHizbThisMonth = $v.newHizbThisMonth;
      _recordedTodayCount = $v.recordedTodayCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TeacherHome other) {
    _$v = other as _$TeacherHome;
  }

  @override
  void update(void Function(TeacherHomeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TeacherHome build() => _build();

  _$TeacherHome _build() {
    _$TeacherHome _$result;
    try {
      _$result = _$v ??
          _$TeacherHome._(
            attendanceRate7d: attendanceRate7d,
            attendanceRatePrevious7d: attendanceRatePrevious7d,
            classCount: BuiltValueNullFieldError.checkNotNull(
                classCount, r'TeacherHome', 'classCount'),
            classes: classes.build(),
            expectedTodayCount: BuiltValueNullFieldError.checkNotNull(
                expectedTodayCount, r'TeacherHome', 'expectedTodayCount'),
            followUp: followUp.build(),
            followUpCount: BuiltValueNullFieldError.checkNotNull(
                followUpCount, r'TeacherHome', 'followUpCount'),
            newHizbThisMonth: BuiltValueNullFieldError.checkNotNull(
                newHizbThisMonth, r'TeacherHome', 'newHizbThisMonth'),
            recordedTodayCount: BuiltValueNullFieldError.checkNotNull(
                recordedTodayCount, r'TeacherHome', 'recordedTodayCount'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'classes';
        classes.build();

        _$failedField = 'followUp';
        followUp.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TeacherHome', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
