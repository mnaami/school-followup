// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_command.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SessionCommand extends SessionCommand {
  @override
  final String classId;
  @override
  final String date;
  @override
  final String? note;
  @override
  final BuiltList<StudentLine> students;
  @override
  final String subjectId;

  factory _$SessionCommand([void Function(SessionCommandBuilder)? updates]) =>
      (SessionCommandBuilder()..update(updates))._build();

  _$SessionCommand._(
      {required this.classId,
      required this.date,
      this.note,
      required this.students,
      required this.subjectId})
      : super._();
  @override
  SessionCommand rebuild(void Function(SessionCommandBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SessionCommandBuilder toBuilder() => SessionCommandBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SessionCommand &&
        classId == other.classId &&
        date == other.date &&
        note == other.note &&
        students == other.students &&
        subjectId == other.subjectId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, classId.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, students.hashCode);
    _$hash = $jc(_$hash, subjectId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SessionCommand')
          ..add('classId', classId)
          ..add('date', date)
          ..add('note', note)
          ..add('students', students)
          ..add('subjectId', subjectId))
        .toString();
  }
}

class SessionCommandBuilder
    implements Builder<SessionCommand, SessionCommandBuilder> {
  _$SessionCommand? _$v;

  String? _classId;
  String? get classId => _$this._classId;
  set classId(String? classId) => _$this._classId = classId;

  String? _date;
  String? get date => _$this._date;
  set date(String? date) => _$this._date = date;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  ListBuilder<StudentLine>? _students;
  ListBuilder<StudentLine> get students =>
      _$this._students ??= ListBuilder<StudentLine>();
  set students(ListBuilder<StudentLine>? students) =>
      _$this._students = students;

  String? _subjectId;
  String? get subjectId => _$this._subjectId;
  set subjectId(String? subjectId) => _$this._subjectId = subjectId;

  SessionCommandBuilder() {
    SessionCommand._defaults(this);
  }

  SessionCommandBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _classId = $v.classId;
      _date = $v.date;
      _note = $v.note;
      _students = $v.students.toBuilder();
      _subjectId = $v.subjectId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SessionCommand other) {
    _$v = other as _$SessionCommand;
  }

  @override
  void update(void Function(SessionCommandBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SessionCommand build() => _build();

  _$SessionCommand _build() {
    _$SessionCommand _$result;
    try {
      _$result = _$v ??
          _$SessionCommand._(
            classId: BuiltValueNullFieldError.checkNotNull(
                classId, r'SessionCommand', 'classId'),
            date: BuiltValueNullFieldError.checkNotNull(
                date, r'SessionCommand', 'date'),
            note: note,
            students: students.build(),
            subjectId: BuiltValueNullFieldError.checkNotNull(
                subjectId, r'SessionCommand', 'subjectId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'students';
        students.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SessionCommand', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
