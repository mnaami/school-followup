// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parent_attendance_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ParentAttendanceDtoAttendanceEnum
    _$parentAttendanceDtoAttendanceEnum_PRESENT =
    const ParentAttendanceDtoAttendanceEnum._('PRESENT');
const ParentAttendanceDtoAttendanceEnum
    _$parentAttendanceDtoAttendanceEnum_ABSENT =
    const ParentAttendanceDtoAttendanceEnum._('ABSENT');
const ParentAttendanceDtoAttendanceEnum
    _$parentAttendanceDtoAttendanceEnum_LATE =
    const ParentAttendanceDtoAttendanceEnum._('LATE');
const ParentAttendanceDtoAttendanceEnum
    _$parentAttendanceDtoAttendanceEnum_EXCUSED =
    const ParentAttendanceDtoAttendanceEnum._('EXCUSED');

ParentAttendanceDtoAttendanceEnum _$parentAttendanceDtoAttendanceEnumValueOf(
    String name) {
  switch (name) {
    case 'PRESENT':
      return _$parentAttendanceDtoAttendanceEnum_PRESENT;
    case 'ABSENT':
      return _$parentAttendanceDtoAttendanceEnum_ABSENT;
    case 'LATE':
      return _$parentAttendanceDtoAttendanceEnum_LATE;
    case 'EXCUSED':
      return _$parentAttendanceDtoAttendanceEnum_EXCUSED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ParentAttendanceDtoAttendanceEnum>
    _$parentAttendanceDtoAttendanceEnumValues = BuiltSet<
        ParentAttendanceDtoAttendanceEnum>(const <ParentAttendanceDtoAttendanceEnum>[
  _$parentAttendanceDtoAttendanceEnum_PRESENT,
  _$parentAttendanceDtoAttendanceEnum_ABSENT,
  _$parentAttendanceDtoAttendanceEnum_LATE,
  _$parentAttendanceDtoAttendanceEnum_EXCUSED,
]);

Serializer<ParentAttendanceDtoAttendanceEnum>
    _$parentAttendanceDtoAttendanceEnumSerializer =
    _$ParentAttendanceDtoAttendanceEnumSerializer();

class _$ParentAttendanceDtoAttendanceEnumSerializer
    implements PrimitiveSerializer<ParentAttendanceDtoAttendanceEnum> {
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
  final Iterable<Type> types = const <Type>[ParentAttendanceDtoAttendanceEnum];
  @override
  final String wireName = 'ParentAttendanceDtoAttendanceEnum';

  @override
  Object serialize(
          Serializers serializers, ParentAttendanceDtoAttendanceEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ParentAttendanceDtoAttendanceEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ParentAttendanceDtoAttendanceEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ParentAttendanceDto extends ParentAttendanceDto {
  @override
  final ParentAttendanceDtoAttendanceEnum attendance;
  @override
  final Date date;
  @override
  final String sessionId;
  @override
  final String subjectName;
  @override
  final String? teacherNote;

  factory _$ParentAttendanceDto(
          [void Function(ParentAttendanceDtoBuilder)? updates]) =>
      (ParentAttendanceDtoBuilder()..update(updates))._build();

  _$ParentAttendanceDto._(
      {required this.attendance,
      required this.date,
      required this.sessionId,
      required this.subjectName,
      this.teacherNote})
      : super._();
  @override
  ParentAttendanceDto rebuild(
          void Function(ParentAttendanceDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ParentAttendanceDtoBuilder toBuilder() =>
      ParentAttendanceDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ParentAttendanceDto &&
        attendance == other.attendance &&
        date == other.date &&
        sessionId == other.sessionId &&
        subjectName == other.subjectName &&
        teacherNote == other.teacherNote;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, attendance.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, sessionId.hashCode);
    _$hash = $jc(_$hash, subjectName.hashCode);
    _$hash = $jc(_$hash, teacherNote.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ParentAttendanceDto')
          ..add('attendance', attendance)
          ..add('date', date)
          ..add('sessionId', sessionId)
          ..add('subjectName', subjectName)
          ..add('teacherNote', teacherNote))
        .toString();
  }
}

class ParentAttendanceDtoBuilder
    implements Builder<ParentAttendanceDto, ParentAttendanceDtoBuilder> {
  _$ParentAttendanceDto? _$v;

  ParentAttendanceDtoAttendanceEnum? _attendance;
  ParentAttendanceDtoAttendanceEnum? get attendance => _$this._attendance;
  set attendance(ParentAttendanceDtoAttendanceEnum? attendance) =>
      _$this._attendance = attendance;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _sessionId;
  String? get sessionId => _$this._sessionId;
  set sessionId(String? sessionId) => _$this._sessionId = sessionId;

  String? _subjectName;
  String? get subjectName => _$this._subjectName;
  set subjectName(String? subjectName) => _$this._subjectName = subjectName;

  String? _teacherNote;
  String? get teacherNote => _$this._teacherNote;
  set teacherNote(String? teacherNote) => _$this._teacherNote = teacherNote;

  ParentAttendanceDtoBuilder() {
    ParentAttendanceDto._defaults(this);
  }

  ParentAttendanceDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _attendance = $v.attendance;
      _date = $v.date;
      _sessionId = $v.sessionId;
      _subjectName = $v.subjectName;
      _teacherNote = $v.teacherNote;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ParentAttendanceDto other) {
    _$v = other as _$ParentAttendanceDto;
  }

  @override
  void update(void Function(ParentAttendanceDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ParentAttendanceDto build() => _build();

  _$ParentAttendanceDto _build() {
    final _$result = _$v ??
        _$ParentAttendanceDto._(
          attendance: BuiltValueNullFieldError.checkNotNull(
              attendance, r'ParentAttendanceDto', 'attendance'),
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'ParentAttendanceDto', 'date'),
          sessionId: BuiltValueNullFieldError.checkNotNull(
              sessionId, r'ParentAttendanceDto', 'sessionId'),
          subjectName: BuiltValueNullFieldError.checkNotNull(
              subjectName, r'ParentAttendanceDto', 'subjectName'),
          teacherNote: teacherNote,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
