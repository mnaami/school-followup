// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceDtoAttendanceEnum _$attendanceDtoAttendanceEnum_PRESENT =
    const AttendanceDtoAttendanceEnum._('PRESENT');
const AttendanceDtoAttendanceEnum _$attendanceDtoAttendanceEnum_ABSENT =
    const AttendanceDtoAttendanceEnum._('ABSENT');
const AttendanceDtoAttendanceEnum _$attendanceDtoAttendanceEnum_LATE =
    const AttendanceDtoAttendanceEnum._('LATE');
const AttendanceDtoAttendanceEnum _$attendanceDtoAttendanceEnum_EXCUSED =
    const AttendanceDtoAttendanceEnum._('EXCUSED');

AttendanceDtoAttendanceEnum _$attendanceDtoAttendanceEnumValueOf(String name) {
  switch (name) {
    case 'PRESENT':
      return _$attendanceDtoAttendanceEnum_PRESENT;
    case 'ABSENT':
      return _$attendanceDtoAttendanceEnum_ABSENT;
    case 'LATE':
      return _$attendanceDtoAttendanceEnum_LATE;
    case 'EXCUSED':
      return _$attendanceDtoAttendanceEnum_EXCUSED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceDtoAttendanceEnum>
    _$attendanceDtoAttendanceEnumValues =
    BuiltSet<AttendanceDtoAttendanceEnum>(const <AttendanceDtoAttendanceEnum>[
  _$attendanceDtoAttendanceEnum_PRESENT,
  _$attendanceDtoAttendanceEnum_ABSENT,
  _$attendanceDtoAttendanceEnum_LATE,
  _$attendanceDtoAttendanceEnum_EXCUSED,
]);

Serializer<AttendanceDtoAttendanceEnum>
    _$attendanceDtoAttendanceEnumSerializer =
    _$AttendanceDtoAttendanceEnumSerializer();

class _$AttendanceDtoAttendanceEnumSerializer
    implements PrimitiveSerializer<AttendanceDtoAttendanceEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PRESENT': 'PRESENT',
    'ABSENT': 'ABSENT',
    'LATE': 'LATE',
    'EXCUSED': 'EXCUSED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PRESENT': 'PRESENT',
    'ABSENT': 'ABSENT',
    'LATE': 'LATE',
    'EXCUSED': 'EXCUSED',
  };

  @override
  final Iterable<Type> types = const <Type>[AttendanceDtoAttendanceEnum];
  @override
  final String wireName = 'AttendanceDtoAttendanceEnum';

  @override
  Object serialize(Serializers serializers, AttendanceDtoAttendanceEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceDtoAttendanceEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceDtoAttendanceEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceDto extends AttendanceDto {
  @override
  final AttendanceDtoAttendanceEnum attendance;
  @override
  final String classId;
  @override
  final Date date;
  @override
  final String? privateNote;
  @override
  final String sessionId;
  @override
  final String subjectId;
  @override
  final String? teacherNote;

  factory _$AttendanceDto([void Function(AttendanceDtoBuilder)? updates]) =>
      (AttendanceDtoBuilder()..update(updates))._build();

  _$AttendanceDto._(
      {required this.attendance,
      required this.classId,
      required this.date,
      this.privateNote,
      required this.sessionId,
      required this.subjectId,
      this.teacherNote})
      : super._();
  @override
  AttendanceDto rebuild(void Function(AttendanceDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceDtoBuilder toBuilder() => AttendanceDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceDto &&
        attendance == other.attendance &&
        classId == other.classId &&
        date == other.date &&
        privateNote == other.privateNote &&
        sessionId == other.sessionId &&
        subjectId == other.subjectId &&
        teacherNote == other.teacherNote;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, attendance.hashCode);
    _$hash = $jc(_$hash, classId.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, privateNote.hashCode);
    _$hash = $jc(_$hash, sessionId.hashCode);
    _$hash = $jc(_$hash, subjectId.hashCode);
    _$hash = $jc(_$hash, teacherNote.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceDto')
          ..add('attendance', attendance)
          ..add('classId', classId)
          ..add('date', date)
          ..add('privateNote', privateNote)
          ..add('sessionId', sessionId)
          ..add('subjectId', subjectId)
          ..add('teacherNote', teacherNote))
        .toString();
  }
}

class AttendanceDtoBuilder
    implements Builder<AttendanceDto, AttendanceDtoBuilder> {
  _$AttendanceDto? _$v;

  AttendanceDtoAttendanceEnum? _attendance;
  AttendanceDtoAttendanceEnum? get attendance => _$this._attendance;
  set attendance(AttendanceDtoAttendanceEnum? attendance) =>
      _$this._attendance = attendance;

  String? _classId;
  String? get classId => _$this._classId;
  set classId(String? classId) => _$this._classId = classId;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _privateNote;
  String? get privateNote => _$this._privateNote;
  set privateNote(String? privateNote) => _$this._privateNote = privateNote;

  String? _sessionId;
  String? get sessionId => _$this._sessionId;
  set sessionId(String? sessionId) => _$this._sessionId = sessionId;

  String? _subjectId;
  String? get subjectId => _$this._subjectId;
  set subjectId(String? subjectId) => _$this._subjectId = subjectId;

  String? _teacherNote;
  String? get teacherNote => _$this._teacherNote;
  set teacherNote(String? teacherNote) => _$this._teacherNote = teacherNote;

  AttendanceDtoBuilder() {
    AttendanceDto._defaults(this);
  }

  AttendanceDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _attendance = $v.attendance;
      _classId = $v.classId;
      _date = $v.date;
      _privateNote = $v.privateNote;
      _sessionId = $v.sessionId;
      _subjectId = $v.subjectId;
      _teacherNote = $v.teacherNote;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceDto other) {
    _$v = other as _$AttendanceDto;
  }

  @override
  void update(void Function(AttendanceDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceDto build() => _build();

  _$AttendanceDto _build() {
    final _$result = _$v ??
        _$AttendanceDto._(
          attendance: BuiltValueNullFieldError.checkNotNull(
              attendance, r'AttendanceDto', 'attendance'),
          classId: BuiltValueNullFieldError.checkNotNull(
              classId, r'AttendanceDto', 'classId'),
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'AttendanceDto', 'date'),
          privateNote: privateNote,
          sessionId: BuiltValueNullFieldError.checkNotNull(
              sessionId, r'AttendanceDto', 'sessionId'),
          subjectId: BuiltValueNullFieldError.checkNotNull(
              subjectId, r'AttendanceDto', 'subjectId'),
          teacherNote: teacherNote,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
