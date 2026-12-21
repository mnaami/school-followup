// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$HomeResponse extends HomeResponse {
  @override
  final AdminHome? admin;
  @override
  final String institutionId;
  @override
  final String institutionName;
  @override
  final TeacherHome? teacher;
  @override
  final Date today;
  @override
  final int unreadNotifications;

  factory _$HomeResponse([void Function(HomeResponseBuilder)? updates]) =>
      (HomeResponseBuilder()..update(updates))._build();

  _$HomeResponse._(
      {this.admin,
      required this.institutionId,
      required this.institutionName,
      this.teacher,
      required this.today,
      required this.unreadNotifications})
      : super._();
  @override
  HomeResponse rebuild(void Function(HomeResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  HomeResponseBuilder toBuilder() => HomeResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is HomeResponse &&
        admin == other.admin &&
        institutionId == other.institutionId &&
        institutionName == other.institutionName &&
        teacher == other.teacher &&
        today == other.today &&
        unreadNotifications == other.unreadNotifications;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, admin.hashCode);
    _$hash = $jc(_$hash, institutionId.hashCode);
    _$hash = $jc(_$hash, institutionName.hashCode);
    _$hash = $jc(_$hash, teacher.hashCode);
    _$hash = $jc(_$hash, today.hashCode);
    _$hash = $jc(_$hash, unreadNotifications.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'HomeResponse')
          ..add('admin', admin)
          ..add('institutionId', institutionId)
          ..add('institutionName', institutionName)
          ..add('teacher', teacher)
          ..add('today', today)
          ..add('unreadNotifications', unreadNotifications))
        .toString();
  }
}

class HomeResponseBuilder
    implements Builder<HomeResponse, HomeResponseBuilder> {
  _$HomeResponse? _$v;

  AdminHomeBuilder? _admin;
  AdminHomeBuilder get admin => _$this._admin ??= AdminHomeBuilder();
  set admin(AdminHomeBuilder? admin) => _$this._admin = admin;

  String? _institutionId;
  String? get institutionId => _$this._institutionId;
  set institutionId(String? institutionId) =>
      _$this._institutionId = institutionId;

  String? _institutionName;
  String? get institutionName => _$this._institutionName;
  set institutionName(String? institutionName) =>
      _$this._institutionName = institutionName;

  TeacherHomeBuilder? _teacher;
  TeacherHomeBuilder get teacher => _$this._teacher ??= TeacherHomeBuilder();
  set teacher(TeacherHomeBuilder? teacher) => _$this._teacher = teacher;

  Date? _today;
  Date? get today => _$this._today;
  set today(Date? today) => _$this._today = today;

  int? _unreadNotifications;
  int? get unreadNotifications => _$this._unreadNotifications;
  set unreadNotifications(int? unreadNotifications) =>
      _$this._unreadNotifications = unreadNotifications;

  HomeResponseBuilder() {
    HomeResponse._defaults(this);
  }

  HomeResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _admin = $v.admin?.toBuilder();
      _institutionId = $v.institutionId;
      _institutionName = $v.institutionName;
      _teacher = $v.teacher?.toBuilder();
      _today = $v.today;
      _unreadNotifications = $v.unreadNotifications;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(HomeResponse other) {
    _$v = other as _$HomeResponse;
  }

  @override
  void update(void Function(HomeResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  HomeResponse build() => _build();

  _$HomeResponse _build() {
    _$HomeResponse _$result;
    try {
      _$result = _$v ??
          _$HomeResponse._(
            admin: _admin?.build(),
            institutionId: BuiltValueNullFieldError.checkNotNull(
                institutionId, r'HomeResponse', 'institutionId'),
            institutionName: BuiltValueNullFieldError.checkNotNull(
                institutionName, r'HomeResponse', 'institutionName'),
            teacher: _teacher?.build(),
            today: BuiltValueNullFieldError.checkNotNull(
                today, r'HomeResponse', 'today'),
            unreadNotifications: BuiltValueNullFieldError.checkNotNull(
                unreadNotifications, r'HomeResponse', 'unreadNotifications'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'admin';
        _admin?.build();

        _$failedField = 'teacher';
        _teacher?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'HomeResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
