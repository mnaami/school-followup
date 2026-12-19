// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'baseline_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BaselineResponse extends BaselineResponse {
  @override
  final Date date;
  @override
  final BuiltList<Range> ranges;
  @override
  final String studentId;

  factory _$BaselineResponse(
          [void Function(BaselineResponseBuilder)? updates]) =>
      (BaselineResponseBuilder()..update(updates))._build();

  _$BaselineResponse._(
      {required this.date, required this.ranges, required this.studentId})
      : super._();
  @override
  BaselineResponse rebuild(void Function(BaselineResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BaselineResponseBuilder toBuilder() =>
      BaselineResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BaselineResponse &&
        date == other.date &&
        ranges == other.ranges &&
        studentId == other.studentId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, ranges.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BaselineResponse')
          ..add('date', date)
          ..add('ranges', ranges)
          ..add('studentId', studentId))
        .toString();
  }
}

class BaselineResponseBuilder
    implements Builder<BaselineResponse, BaselineResponseBuilder> {
  _$BaselineResponse? _$v;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  ListBuilder<Range>? _ranges;
  ListBuilder<Range> get ranges => _$this._ranges ??= ListBuilder<Range>();
  set ranges(ListBuilder<Range>? ranges) => _$this._ranges = ranges;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  BaselineResponseBuilder() {
    BaselineResponse._defaults(this);
  }

  BaselineResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _date = $v.date;
      _ranges = $v.ranges.toBuilder();
      _studentId = $v.studentId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BaselineResponse other) {
    _$v = other as _$BaselineResponse;
  }

  @override
  void update(void Function(BaselineResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BaselineResponse build() => _build();

  _$BaselineResponse _build() {
    _$BaselineResponse _$result;
    try {
      _$result = _$v ??
          _$BaselineResponse._(
            date: BuiltValueNullFieldError.checkNotNull(
                date, r'BaselineResponse', 'date'),
            ranges: ranges.build(),
            studentId: BuiltValueNullFieldError.checkNotNull(
                studentId, r'BaselineResponse', 'studentId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'ranges';
        ranges.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BaselineResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
