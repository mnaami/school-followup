// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'move_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MoveRequest extends MoveRequest {
  @override
  final String classId;
  @override
  final String? date;

  factory _$MoveRequest([void Function(MoveRequestBuilder)? updates]) =>
      (MoveRequestBuilder()..update(updates))._build();

  _$MoveRequest._({required this.classId, this.date}) : super._();
  @override
  MoveRequest rebuild(void Function(MoveRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MoveRequestBuilder toBuilder() => MoveRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MoveRequest &&
        classId == other.classId &&
        date == other.date;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, classId.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MoveRequest')
          ..add('classId', classId)
          ..add('date', date))
        .toString();
  }
}

class MoveRequestBuilder implements Builder<MoveRequest, MoveRequestBuilder> {
  _$MoveRequest? _$v;

  String? _classId;
  String? get classId => _$this._classId;
  set classId(String? classId) => _$this._classId = classId;

  String? _date;
  String? get date => _$this._date;
  set date(String? date) => _$this._date = date;

  MoveRequestBuilder() {
    MoveRequest._defaults(this);
  }

  MoveRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _classId = $v.classId;
      _date = $v.date;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MoveRequest other) {
    _$v = other as _$MoveRequest;
  }

  @override
  void update(void Function(MoveRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MoveRequest build() => _build();

  _$MoveRequest _build() {
    final _$result = _$v ??
        _$MoveRequest._(
          classId: BuiltValueNullFieldError.checkNotNull(
              classId, r'MoveRequest', 'classId'),
          date: date,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
