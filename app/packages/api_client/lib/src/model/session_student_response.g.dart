// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_student_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SessionStudentResponseAttendanceEnum
    _$sessionStudentResponseAttendanceEnum_PRESENT =
    const SessionStudentResponseAttendanceEnum._('PRESENT');
const SessionStudentResponseAttendanceEnum
    _$sessionStudentResponseAttendanceEnum_ABSENT =
    const SessionStudentResponseAttendanceEnum._('ABSENT');
const SessionStudentResponseAttendanceEnum
    _$sessionStudentResponseAttendanceEnum_LATE =
    const SessionStudentResponseAttendanceEnum._('LATE');
const SessionStudentResponseAttendanceEnum
    _$sessionStudentResponseAttendanceEnum_EXCUSED =
    const SessionStudentResponseAttendanceEnum._('EXCUSED');

SessionStudentResponseAttendanceEnum
    _$sessionStudentResponseAttendanceEnumValueOf(String name) {
  switch (name) {
    case 'PRESENT':
      return _$sessionStudentResponseAttendanceEnum_PRESENT;
    case 'ABSENT':
      return _$sessionStudentResponseAttendanceEnum_ABSENT;
    case 'LATE':
      return _$sessionStudentResponseAttendanceEnum_LATE;
    case 'EXCUSED':
      return _$sessionStudentResponseAttendanceEnum_EXCUSED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SessionStudentResponseAttendanceEnum>
    _$sessionStudentResponseAttendanceEnumValues = BuiltSet<
        SessionStudentResponseAttendanceEnum>(const <SessionStudentResponseAttendanceEnum>[
  _$sessionStudentResponseAttendanceEnum_PRESENT,
  _$sessionStudentResponseAttendanceEnum_ABSENT,
  _$sessionStudentResponseAttendanceEnum_LATE,
  _$sessionStudentResponseAttendanceEnum_EXCUSED,
]);

Serializer<SessionStudentResponseAttendanceEnum>
    _$sessionStudentResponseAttendanceEnumSerializer =
    _$SessionStudentResponseAttendanceEnumSerializer();

class _$SessionStudentResponseAttendanceEnumSerializer
    implements PrimitiveSerializer<SessionStudentResponseAttendanceEnum> {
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
  final Iterable<Type> types = const <Type>[
    SessionStudentResponseAttendanceEnum
  ];
  @override
  final String wireName = 'SessionStudentResponseAttendanceEnum';

  @override
  Object serialize(
          Serializers serializers, SessionStudentResponseAttendanceEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SessionStudentResponseAttendanceEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SessionStudentResponseAttendanceEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SessionStudentResponse extends SessionStudentResponse {
  @override
  final SessionStudentResponseAttendanceEnum attendance;
  @override
  final BuiltList<EntryResponse> entries;
  @override
  final String? privateNote;
  @override
  final String studentId;
  @override
  final String? teacherNote;

  factory _$SessionStudentResponse(
          [void Function(SessionStudentResponseBuilder)? updates]) =>
      (SessionStudentResponseBuilder()..update(updates))._build();

  _$SessionStudentResponse._(
      {required this.attendance,
      required this.entries,
      this.privateNote,
      required this.studentId,
      this.teacherNote})
      : super._();
  @override
  SessionStudentResponse rebuild(
          void Function(SessionStudentResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SessionStudentResponseBuilder toBuilder() =>
      SessionStudentResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SessionStudentResponse &&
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
    return (newBuiltValueToStringHelper(r'SessionStudentResponse')
          ..add('attendance', attendance)
          ..add('entries', entries)
          ..add('privateNote', privateNote)
          ..add('studentId', studentId)
          ..add('teacherNote', teacherNote))
        .toString();
  }
}

class SessionStudentResponseBuilder
    implements Builder<SessionStudentResponse, SessionStudentResponseBuilder> {
  _$SessionStudentResponse? _$v;

  SessionStudentResponseAttendanceEnum? _attendance;
  SessionStudentResponseAttendanceEnum? get attendance => _$this._attendance;
  set attendance(SessionStudentResponseAttendanceEnum? attendance) =>
      _$this._attendance = attendance;

  ListBuilder<EntryResponse>? _entries;
  ListBuilder<EntryResponse> get entries =>
      _$this._entries ??= ListBuilder<EntryResponse>();
  set entries(ListBuilder<EntryResponse>? entries) => _$this._entries = entries;

  String? _privateNote;
  String? get privateNote => _$this._privateNote;
  set privateNote(String? privateNote) => _$this._privateNote = privateNote;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  String? _teacherNote;
  String? get teacherNote => _$this._teacherNote;
  set teacherNote(String? teacherNote) => _$this._teacherNote = teacherNote;

  SessionStudentResponseBuilder() {
    SessionStudentResponse._defaults(this);
  }

  SessionStudentResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _attendance = $v.attendance;
      _entries = $v.entries.toBuilder();
      _privateNote = $v.privateNote;
      _studentId = $v.studentId;
      _teacherNote = $v.teacherNote;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SessionStudentResponse other) {
    _$v = other as _$SessionStudentResponse;
  }

  @override
  void update(void Function(SessionStudentResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SessionStudentResponse build() => _build();

  _$SessionStudentResponse _build() {
    _$SessionStudentResponse _$result;
    try {
      _$result = _$v ??
          _$SessionStudentResponse._(
            attendance: BuiltValueNullFieldError.checkNotNull(
                attendance, r'SessionStudentResponse', 'attendance'),
            entries: entries.build(),
            privateNote: privateNote,
            studentId: BuiltValueNullFieldError.checkNotNull(
                studentId, r'SessionStudentResponse', 'studentId'),
            teacherNote: teacherNote,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'entries';
        entries.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SessionStudentResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
