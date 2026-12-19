// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enrollment_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EnrollmentResponse extends EnrollmentResponse {
  @override
  final String classId;
  @override
  final Date? endDate;
  @override
  final String id;
  @override
  final Date startDate;

  factory _$EnrollmentResponse(
          [void Function(EnrollmentResponseBuilder)? updates]) =>
      (EnrollmentResponseBuilder()..update(updates))._build();

  _$EnrollmentResponse._(
      {required this.classId,
      this.endDate,
      required this.id,
      required this.startDate})
      : super._();
  @override
  EnrollmentResponse rebuild(
          void Function(EnrollmentResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EnrollmentResponseBuilder toBuilder() =>
      EnrollmentResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EnrollmentResponse &&
        classId == other.classId &&
        endDate == other.endDate &&
        id == other.id &&
        startDate == other.startDate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, classId.hashCode);
    _$hash = $jc(_$hash, endDate.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, startDate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EnrollmentResponse')
          ..add('classId', classId)
          ..add('endDate', endDate)
          ..add('id', id)
          ..add('startDate', startDate))
        .toString();
  }
}

class EnrollmentResponseBuilder
    implements Builder<EnrollmentResponse, EnrollmentResponseBuilder> {
  _$EnrollmentResponse? _$v;

  String? _classId;
  String? get classId => _$this._classId;
  set classId(String? classId) => _$this._classId = classId;

  Date? _endDate;
  Date? get endDate => _$this._endDate;
  set endDate(Date? endDate) => _$this._endDate = endDate;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  Date? _startDate;
  Date? get startDate => _$this._startDate;
  set startDate(Date? startDate) => _$this._startDate = startDate;

  EnrollmentResponseBuilder() {
    EnrollmentResponse._defaults(this);
  }

  EnrollmentResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _classId = $v.classId;
      _endDate = $v.endDate;
      _id = $v.id;
      _startDate = $v.startDate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EnrollmentResponse other) {
    _$v = other as _$EnrollmentResponse;
  }

  @override
  void update(void Function(EnrollmentResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EnrollmentResponse build() => _build();

  _$EnrollmentResponse _build() {
    final _$result = _$v ??
        _$EnrollmentResponse._(
          classId: BuiltValueNullFieldError.checkNotNull(
              classId, r'EnrollmentResponse', 'classId'),
          endDate: endDate,
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'EnrollmentResponse', 'id'),
          startDate: BuiltValueNullFieldError.checkNotNull(
              startDate, r'EnrollmentResponse', 'startDate'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
