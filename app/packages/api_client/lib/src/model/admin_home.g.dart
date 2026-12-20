// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_home.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminHome extends AdminHome {
  @override
  final num? attendanceRate7d;
  @override
  final int classCount;
  @override
  final int pendingInvitations;
  @override
  final int sessionsLast7Days;
  @override
  final BuiltList<StaleClassDto> staleClasses;
  @override
  final int studentCount;

  factory _$AdminHome([void Function(AdminHomeBuilder)? updates]) =>
      (AdminHomeBuilder()..update(updates))._build();

  _$AdminHome._(
      {this.attendanceRate7d,
      required this.classCount,
      required this.pendingInvitations,
      required this.sessionsLast7Days,
      required this.staleClasses,
      required this.studentCount})
      : super._();
  @override
  AdminHome rebuild(void Function(AdminHomeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminHomeBuilder toBuilder() => AdminHomeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminHome &&
        attendanceRate7d == other.attendanceRate7d &&
        classCount == other.classCount &&
        pendingInvitations == other.pendingInvitations &&
        sessionsLast7Days == other.sessionsLast7Days &&
        staleClasses == other.staleClasses &&
        studentCount == other.studentCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, attendanceRate7d.hashCode);
    _$hash = $jc(_$hash, classCount.hashCode);
    _$hash = $jc(_$hash, pendingInvitations.hashCode);
    _$hash = $jc(_$hash, sessionsLast7Days.hashCode);
    _$hash = $jc(_$hash, staleClasses.hashCode);
    _$hash = $jc(_$hash, studentCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminHome')
          ..add('attendanceRate7d', attendanceRate7d)
          ..add('classCount', classCount)
          ..add('pendingInvitations', pendingInvitations)
          ..add('sessionsLast7Days', sessionsLast7Days)
          ..add('staleClasses', staleClasses)
          ..add('studentCount', studentCount))
        .toString();
  }
}

class AdminHomeBuilder implements Builder<AdminHome, AdminHomeBuilder> {
  _$AdminHome? _$v;

  num? _attendanceRate7d;
  num? get attendanceRate7d => _$this._attendanceRate7d;
  set attendanceRate7d(num? attendanceRate7d) =>
      _$this._attendanceRate7d = attendanceRate7d;

  int? _classCount;
  int? get classCount => _$this._classCount;
  set classCount(int? classCount) => _$this._classCount = classCount;

  int? _pendingInvitations;
  int? get pendingInvitations => _$this._pendingInvitations;
  set pendingInvitations(int? pendingInvitations) =>
      _$this._pendingInvitations = pendingInvitations;

  int? _sessionsLast7Days;
  int? get sessionsLast7Days => _$this._sessionsLast7Days;
  set sessionsLast7Days(int? sessionsLast7Days) =>
      _$this._sessionsLast7Days = sessionsLast7Days;

  ListBuilder<StaleClassDto>? _staleClasses;
  ListBuilder<StaleClassDto> get staleClasses =>
      _$this._staleClasses ??= ListBuilder<StaleClassDto>();
  set staleClasses(ListBuilder<StaleClassDto>? staleClasses) =>
      _$this._staleClasses = staleClasses;

  int? _studentCount;
  int? get studentCount => _$this._studentCount;
  set studentCount(int? studentCount) => _$this._studentCount = studentCount;

  AdminHomeBuilder() {
    AdminHome._defaults(this);
  }

  AdminHomeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _attendanceRate7d = $v.attendanceRate7d;
      _classCount = $v.classCount;
      _pendingInvitations = $v.pendingInvitations;
      _sessionsLast7Days = $v.sessionsLast7Days;
      _staleClasses = $v.staleClasses.toBuilder();
      _studentCount = $v.studentCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminHome other) {
    _$v = other as _$AdminHome;
  }

  @override
  void update(void Function(AdminHomeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminHome build() => _build();

  _$AdminHome _build() {
    _$AdminHome _$result;
    try {
      _$result = _$v ??
          _$AdminHome._(
            attendanceRate7d: attendanceRate7d,
            classCount: BuiltValueNullFieldError.checkNotNull(
                classCount, r'AdminHome', 'classCount'),
            pendingInvitations: BuiltValueNullFieldError.checkNotNull(
                pendingInvitations, r'AdminHome', 'pendingInvitations'),
            sessionsLast7Days: BuiltValueNullFieldError.checkNotNull(
                sessionsLast7Days, r'AdminHome', 'sessionsLast7Days'),
            staleClasses: staleClasses.build(),
            studentCount: BuiltValueNullFieldError.checkNotNull(
                studentCount, r'AdminHome', 'studentCount'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'staleClasses';
        staleClasses.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AdminHome', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
