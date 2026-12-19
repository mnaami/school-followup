// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TemplateResponse extends TemplateResponse {
  @override
  final String classId;
  @override
  final Date date;
  @override
  final BuiltList<String> existingSessionIds;
  @override
  final BuiltList<TemplateStudent> students;
  @override
  final String subjectId;

  factory _$TemplateResponse(
          [void Function(TemplateResponseBuilder)? updates]) =>
      (TemplateResponseBuilder()..update(updates))._build();

  _$TemplateResponse._(
      {required this.classId,
      required this.date,
      required this.existingSessionIds,
      required this.students,
      required this.subjectId})
      : super._();
  @override
  TemplateResponse rebuild(void Function(TemplateResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TemplateResponseBuilder toBuilder() =>
      TemplateResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TemplateResponse &&
        classId == other.classId &&
        date == other.date &&
        existingSessionIds == other.existingSessionIds &&
        students == other.students &&
        subjectId == other.subjectId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, classId.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, existingSessionIds.hashCode);
    _$hash = $jc(_$hash, students.hashCode);
    _$hash = $jc(_$hash, subjectId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TemplateResponse')
          ..add('classId', classId)
          ..add('date', date)
          ..add('existingSessionIds', existingSessionIds)
          ..add('students', students)
          ..add('subjectId', subjectId))
        .toString();
  }
}

class TemplateResponseBuilder
    implements Builder<TemplateResponse, TemplateResponseBuilder> {
  _$TemplateResponse? _$v;

  String? _classId;
  String? get classId => _$this._classId;
  set classId(String? classId) => _$this._classId = classId;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  ListBuilder<String>? _existingSessionIds;
  ListBuilder<String> get existingSessionIds =>
      _$this._existingSessionIds ??= ListBuilder<String>();
  set existingSessionIds(ListBuilder<String>? existingSessionIds) =>
      _$this._existingSessionIds = existingSessionIds;

  ListBuilder<TemplateStudent>? _students;
  ListBuilder<TemplateStudent> get students =>
      _$this._students ??= ListBuilder<TemplateStudent>();
  set students(ListBuilder<TemplateStudent>? students) =>
      _$this._students = students;

  String? _subjectId;
  String? get subjectId => _$this._subjectId;
  set subjectId(String? subjectId) => _$this._subjectId = subjectId;

  TemplateResponseBuilder() {
    TemplateResponse._defaults(this);
  }

  TemplateResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _classId = $v.classId;
      _date = $v.date;
      _existingSessionIds = $v.existingSessionIds.toBuilder();
      _students = $v.students.toBuilder();
      _subjectId = $v.subjectId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TemplateResponse other) {
    _$v = other as _$TemplateResponse;
  }

  @override
  void update(void Function(TemplateResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TemplateResponse build() => _build();

  _$TemplateResponse _build() {
    _$TemplateResponse _$result;
    try {
      _$result = _$v ??
          _$TemplateResponse._(
            classId: BuiltValueNullFieldError.checkNotNull(
                classId, r'TemplateResponse', 'classId'),
            date: BuiltValueNullFieldError.checkNotNull(
                date, r'TemplateResponse', 'date'),
            existingSessionIds: existingSessionIds.build(),
            students: students.build(),
            subjectId: BuiltValueNullFieldError.checkNotNull(
                subjectId, r'TemplateResponse', 'subjectId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'existingSessionIds';
        existingSessionIds.build();
        _$failedField = 'students';
        students.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TemplateResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
