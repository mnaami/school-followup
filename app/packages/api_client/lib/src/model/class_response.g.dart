// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'class_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ClassResponse extends ClassResponse {
  @override
  final bool archived;
  @override
  final String id;
  @override
  final String name;
  @override
  final BuiltList<ScheduledSlotDto> schedule;
  @override
  final int studentCount;
  @override
  final String? subjectHint;
  @override
  final BuiltList<String> teacherIds;

  factory _$ClassResponse([void Function(ClassResponseBuilder)? updates]) =>
      (ClassResponseBuilder()..update(updates))._build();

  _$ClassResponse._(
      {required this.archived,
      required this.id,
      required this.name,
      required this.schedule,
      required this.studentCount,
      this.subjectHint,
      required this.teacherIds})
      : super._();
  @override
  ClassResponse rebuild(void Function(ClassResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ClassResponseBuilder toBuilder() => ClassResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ClassResponse &&
        archived == other.archived &&
        id == other.id &&
        name == other.name &&
        schedule == other.schedule &&
        studentCount == other.studentCount &&
        subjectHint == other.subjectHint &&
        teacherIds == other.teacherIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, archived.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, schedule.hashCode);
    _$hash = $jc(_$hash, studentCount.hashCode);
    _$hash = $jc(_$hash, subjectHint.hashCode);
    _$hash = $jc(_$hash, teacherIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ClassResponse')
          ..add('archived', archived)
          ..add('id', id)
          ..add('name', name)
          ..add('schedule', schedule)
          ..add('studentCount', studentCount)
          ..add('subjectHint', subjectHint)
          ..add('teacherIds', teacherIds))
        .toString();
  }
}

class ClassResponseBuilder
    implements Builder<ClassResponse, ClassResponseBuilder> {
  _$ClassResponse? _$v;

  bool? _archived;
  bool? get archived => _$this._archived;
  set archived(bool? archived) => _$this._archived = archived;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  ListBuilder<ScheduledSlotDto>? _schedule;
  ListBuilder<ScheduledSlotDto> get schedule =>
      _$this._schedule ??= ListBuilder<ScheduledSlotDto>();
  set schedule(ListBuilder<ScheduledSlotDto>? schedule) =>
      _$this._schedule = schedule;

  int? _studentCount;
  int? get studentCount => _$this._studentCount;
  set studentCount(int? studentCount) => _$this._studentCount = studentCount;

  String? _subjectHint;
  String? get subjectHint => _$this._subjectHint;
  set subjectHint(String? subjectHint) => _$this._subjectHint = subjectHint;

  ListBuilder<String>? _teacherIds;
  ListBuilder<String> get teacherIds =>
      _$this._teacherIds ??= ListBuilder<String>();
  set teacherIds(ListBuilder<String>? teacherIds) =>
      _$this._teacherIds = teacherIds;

  ClassResponseBuilder() {
    ClassResponse._defaults(this);
  }

  ClassResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _archived = $v.archived;
      _id = $v.id;
      _name = $v.name;
      _schedule = $v.schedule.toBuilder();
      _studentCount = $v.studentCount;
      _subjectHint = $v.subjectHint;
      _teacherIds = $v.teacherIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ClassResponse other) {
    _$v = other as _$ClassResponse;
  }

  @override
  void update(void Function(ClassResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ClassResponse build() => _build();

  _$ClassResponse _build() {
    _$ClassResponse _$result;
    try {
      _$result = _$v ??
          _$ClassResponse._(
            archived: BuiltValueNullFieldError.checkNotNull(
                archived, r'ClassResponse', 'archived'),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ClassResponse', 'id'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'ClassResponse', 'name'),
            schedule: schedule.build(),
            studentCount: BuiltValueNullFieldError.checkNotNull(
                studentCount, r'ClassResponse', 'studentCount'),
            subjectHint: subjectHint,
            teacherIds: teacherIds.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'schedule';
        schedule.build();

        _$failedField = 'teacherIds';
        teacherIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ClassResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
