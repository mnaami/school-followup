// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_summary_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SessionSummaryResponse extends SessionSummaryResponse {
  @override
  final int absentCount;
  @override
  final String classId;
  @override
  final Date date;
  @override
  final int entryCount;
  @override
  final String id;
  @override
  final String? note;
  @override
  final int presentCount;
  @override
  final String subjectId;
  @override
  final String teacherId;

  factory _$SessionSummaryResponse(
          [void Function(SessionSummaryResponseBuilder)? updates]) =>
      (SessionSummaryResponseBuilder()..update(updates))._build();

  _$SessionSummaryResponse._(
      {required this.absentCount,
      required this.classId,
      required this.date,
      required this.entryCount,
      required this.id,
      this.note,
      required this.presentCount,
      required this.subjectId,
      required this.teacherId})
      : super._();
  @override
  SessionSummaryResponse rebuild(
          void Function(SessionSummaryResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SessionSummaryResponseBuilder toBuilder() =>
      SessionSummaryResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SessionSummaryResponse &&
        absentCount == other.absentCount &&
        classId == other.classId &&
        date == other.date &&
        entryCount == other.entryCount &&
        id == other.id &&
        note == other.note &&
        presentCount == other.presentCount &&
        subjectId == other.subjectId &&
        teacherId == other.teacherId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, absentCount.hashCode);
    _$hash = $jc(_$hash, classId.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, entryCount.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, presentCount.hashCode);
    _$hash = $jc(_$hash, subjectId.hashCode);
    _$hash = $jc(_$hash, teacherId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SessionSummaryResponse')
          ..add('absentCount', absentCount)
          ..add('classId', classId)
          ..add('date', date)
          ..add('entryCount', entryCount)
          ..add('id', id)
          ..add('note', note)
          ..add('presentCount', presentCount)
          ..add('subjectId', subjectId)
          ..add('teacherId', teacherId))
        .toString();
  }
}

class SessionSummaryResponseBuilder
    implements Builder<SessionSummaryResponse, SessionSummaryResponseBuilder> {
  _$SessionSummaryResponse? _$v;

  int? _absentCount;
  int? get absentCount => _$this._absentCount;
  set absentCount(int? absentCount) => _$this._absentCount = absentCount;

  String? _classId;
  String? get classId => _$this._classId;
  set classId(String? classId) => _$this._classId = classId;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  int? _entryCount;
  int? get entryCount => _$this._entryCount;
  set entryCount(int? entryCount) => _$this._entryCount = entryCount;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  int? _presentCount;
  int? get presentCount => _$this._presentCount;
  set presentCount(int? presentCount) => _$this._presentCount = presentCount;

  String? _subjectId;
  String? get subjectId => _$this._subjectId;
  set subjectId(String? subjectId) => _$this._subjectId = subjectId;

  String? _teacherId;
  String? get teacherId => _$this._teacherId;
  set teacherId(String? teacherId) => _$this._teacherId = teacherId;

  SessionSummaryResponseBuilder() {
    SessionSummaryResponse._defaults(this);
  }

  SessionSummaryResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _absentCount = $v.absentCount;
      _classId = $v.classId;
      _date = $v.date;
      _entryCount = $v.entryCount;
      _id = $v.id;
      _note = $v.note;
      _presentCount = $v.presentCount;
      _subjectId = $v.subjectId;
      _teacherId = $v.teacherId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SessionSummaryResponse other) {
    _$v = other as _$SessionSummaryResponse;
  }

  @override
  void update(void Function(SessionSummaryResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SessionSummaryResponse build() => _build();

  _$SessionSummaryResponse _build() {
    final _$result = _$v ??
        _$SessionSummaryResponse._(
          absentCount: BuiltValueNullFieldError.checkNotNull(
              absentCount, r'SessionSummaryResponse', 'absentCount'),
          classId: BuiltValueNullFieldError.checkNotNull(
              classId, r'SessionSummaryResponse', 'classId'),
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'SessionSummaryResponse', 'date'),
          entryCount: BuiltValueNullFieldError.checkNotNull(
              entryCount, r'SessionSummaryResponse', 'entryCount'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'SessionSummaryResponse', 'id'),
          note: note,
          presentCount: BuiltValueNullFieldError.checkNotNull(
              presentCount, r'SessionSummaryResponse', 'presentCount'),
          subjectId: BuiltValueNullFieldError.checkNotNull(
              subjectId, r'SessionSummaryResponse', 'subjectId'),
          teacherId: BuiltValueNullFieldError.checkNotNull(
              teacherId, r'SessionSummaryResponse', 'teacherId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
