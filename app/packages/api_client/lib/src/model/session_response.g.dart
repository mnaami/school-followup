// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SessionResponse extends SessionResponse {
  @override
  final String classId;
  @override
  final DateTime createdAt;
  @override
  final Date date;
  @override
  final String id;
  @override
  final String? note;
  @override
  final BuiltList<SessionStudentResponse> students;
  @override
  final String subjectId;
  @override
  final String teacherId;
  @override
  final DateTime updatedAt;

  factory _$SessionResponse([void Function(SessionResponseBuilder)? updates]) =>
      (SessionResponseBuilder()..update(updates))._build();

  _$SessionResponse._(
      {required this.classId,
      required this.createdAt,
      required this.date,
      required this.id,
      this.note,
      required this.students,
      required this.subjectId,
      required this.teacherId,
      required this.updatedAt})
      : super._();
  @override
  SessionResponse rebuild(void Function(SessionResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SessionResponseBuilder toBuilder() => SessionResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SessionResponse &&
        classId == other.classId &&
        createdAt == other.createdAt &&
        date == other.date &&
        id == other.id &&
        note == other.note &&
        students == other.students &&
        subjectId == other.subjectId &&
        teacherId == other.teacherId &&
        updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, classId.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, students.hashCode);
    _$hash = $jc(_$hash, subjectId.hashCode);
    _$hash = $jc(_$hash, teacherId.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SessionResponse')
          ..add('classId', classId)
          ..add('createdAt', createdAt)
          ..add('date', date)
          ..add('id', id)
          ..add('note', note)
          ..add('students', students)
          ..add('subjectId', subjectId)
          ..add('teacherId', teacherId)
          ..add('updatedAt', updatedAt))
        .toString();
  }
}

class SessionResponseBuilder
    implements Builder<SessionResponse, SessionResponseBuilder> {
  _$SessionResponse? _$v;

  String? _classId;
  String? get classId => _$this._classId;
  set classId(String? classId) => _$this._classId = classId;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  ListBuilder<SessionStudentResponse>? _students;
  ListBuilder<SessionStudentResponse> get students =>
      _$this._students ??= ListBuilder<SessionStudentResponse>();
  set students(ListBuilder<SessionStudentResponse>? students) =>
      _$this._students = students;

  String? _subjectId;
  String? get subjectId => _$this._subjectId;
  set subjectId(String? subjectId) => _$this._subjectId = subjectId;

  String? _teacherId;
  String? get teacherId => _$this._teacherId;
  set teacherId(String? teacherId) => _$this._teacherId = teacherId;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  SessionResponseBuilder() {
    SessionResponse._defaults(this);
  }

  SessionResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _classId = $v.classId;
      _createdAt = $v.createdAt;
      _date = $v.date;
      _id = $v.id;
      _note = $v.note;
      _students = $v.students.toBuilder();
      _subjectId = $v.subjectId;
      _teacherId = $v.teacherId;
      _updatedAt = $v.updatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SessionResponse other) {
    _$v = other as _$SessionResponse;
  }

  @override
  void update(void Function(SessionResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SessionResponse build() => _build();

  _$SessionResponse _build() {
    _$SessionResponse _$result;
    try {
      _$result = _$v ??
          _$SessionResponse._(
            classId: BuiltValueNullFieldError.checkNotNull(
                classId, r'SessionResponse', 'classId'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'SessionResponse', 'createdAt'),
            date: BuiltValueNullFieldError.checkNotNull(
                date, r'SessionResponse', 'date'),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'SessionResponse', 'id'),
            note: note,
            students: students.build(),
            subjectId: BuiltValueNullFieldError.checkNotNull(
                subjectId, r'SessionResponse', 'subjectId'),
            teacherId: BuiltValueNullFieldError.checkNotNull(
                teacherId, r'SessionResponse', 'teacherId'),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'SessionResponse', 'updatedAt'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'students';
        students.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SessionResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
