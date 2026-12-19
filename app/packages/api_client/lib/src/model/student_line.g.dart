// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_line.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StudentLineAttendanceEnum _$studentLineAttendanceEnum_PRESENT =
    const StudentLineAttendanceEnum._('PRESENT');
const StudentLineAttendanceEnum _$studentLineAttendanceEnum_ABSENT =
    const StudentLineAttendanceEnum._('ABSENT');
const StudentLineAttendanceEnum _$studentLineAttendanceEnum_LATE =
    const StudentLineAttendanceEnum._('LATE');
const StudentLineAttendanceEnum _$studentLineAttendanceEnum_EXCUSED =
    const StudentLineAttendanceEnum._('EXCUSED');

StudentLineAttendanceEnum _$studentLineAttendanceEnumValueOf(String name) {
  switch (name) {
    case 'PRESENT':
      return _$studentLineAttendanceEnum_PRESENT;
    case 'ABSENT':
      return _$studentLineAttendanceEnum_ABSENT;
    case 'LATE':
      return _$studentLineAttendanceEnum_LATE;
    case 'EXCUSED':
      return _$studentLineAttendanceEnum_EXCUSED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentLineAttendanceEnum> _$studentLineAttendanceEnumValues =
    BuiltSet<StudentLineAttendanceEnum>(const <StudentLineAttendanceEnum>[
  _$studentLineAttendanceEnum_PRESENT,
  _$studentLineAttendanceEnum_ABSENT,
  _$studentLineAttendanceEnum_LATE,
  _$studentLineAttendanceEnum_EXCUSED,
]);

Serializer<StudentLineAttendanceEnum> _$studentLineAttendanceEnumSerializer =
    _$StudentLineAttendanceEnumSerializer();

class _$StudentLineAttendanceEnumSerializer
    implements PrimitiveSerializer<StudentLineAttendanceEnum> {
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
  final Iterable<Type> types = const <Type>[StudentLineAttendanceEnum];
  @override
  final String wireName = 'StudentLineAttendanceEnum';

  @override
  Object serialize(Serializers serializers, StudentLineAttendanceEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StudentLineAttendanceEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StudentLineAttendanceEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$StudentLine extends StudentLine {
  @override
  final StudentLineAttendanceEnum attendance;
  @override
  final BuiltList<EntryLine>? entries;
  @override
  final String? privateNote;
  @override
  final String studentId;
  @override
  final String? teacherNote;

  factory _$StudentLine([void Function(StudentLineBuilder)? updates]) =>
      (StudentLineBuilder()..update(updates))._build();

  _$StudentLine._(
      {required this.attendance,
      this.entries,
      this.privateNote,
      required this.studentId,
      this.teacherNote})
      : super._();
  @override
  StudentLine rebuild(void Function(StudentLineBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StudentLineBuilder toBuilder() => StudentLineBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentLine &&
        attendance == other.attendance &&
        entries == other.entries &&
        privateNote == other.privateNote &&
        studentId == other.studentId &&
        teacherNote == other.teacherNote;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, attendance.hashCode);
    _$hash = $jc(_$hash, entries.hashCode);
    _$hash = $jc(_$hash, privateNote.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, teacherNote.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StudentLine')
          ..add('attendance', attendance)
          ..add('entries', entries)
          ..add('privateNote', privateNote)
          ..add('studentId', studentId)
          ..add('teacherNote', teacherNote))
        .toString();
  }
}

class StudentLineBuilder implements Builder<StudentLine, StudentLineBuilder> {
  _$StudentLine? _$v;

  StudentLineAttendanceEnum? _attendance;
  StudentLineAttendanceEnum? get attendance => _$this._attendance;
  set attendance(StudentLineAttendanceEnum? attendance) =>
      _$this._attendance = attendance;

  ListBuilder<EntryLine>? _entries;
  ListBuilder<EntryLine> get entries =>
      _$this._entries ??= ListBuilder<EntryLine>();
  set entries(ListBuilder<EntryLine>? entries) => _$this._entries = entries;

  String? _privateNote;
  String? get privateNote => _$this._privateNote;
  set privateNote(String? privateNote) => _$this._privateNote = privateNote;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  String? _teacherNote;
  String? get teacherNote => _$this._teacherNote;
  set teacherNote(String? teacherNote) => _$this._teacherNote = teacherNote;

  StudentLineBuilder() {
    StudentLine._defaults(this);
  }

  StudentLineBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _attendance = $v.attendance;
      _entries = $v.entries?.toBuilder();
      _privateNote = $v.privateNote;
      _studentId = $v.studentId;
      _teacherNote = $v.teacherNote;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StudentLine other) {
    _$v = other as _$StudentLine;
  }

  @override
  void update(void Function(StudentLineBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentLine build() => _build();

  _$StudentLine _build() {
    _$StudentLine _$result;
    try {
      _$result = _$v ??
          _$StudentLine._(
            attendance: BuiltValueNullFieldError.checkNotNull(
                attendance, r'StudentLine', 'attendance'),
            entries: _entries?.build(),
            privateNote: privateNote,
            studentId: BuiltValueNullFieldError.checkNotNull(
                studentId, r'StudentLine', 'studentId'),
            teacherNote: teacherNote,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'entries';
        _entries?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'StudentLine', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
