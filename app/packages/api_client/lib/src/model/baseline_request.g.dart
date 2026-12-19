// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'baseline_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BaselineRequest extends BaselineRequest {
  @override
  final String? date;
  @override
  final BuiltList<Range> ranges;

  factory _$BaselineRequest([void Function(BaselineRequestBuilder)? updates]) =>
      (BaselineRequestBuilder()..update(updates))._build();

  _$BaselineRequest._({this.date, required this.ranges}) : super._();
  @override
  BaselineRequest rebuild(void Function(BaselineRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BaselineRequestBuilder toBuilder() => BaselineRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BaselineRequest &&
        date == other.date &&
        ranges == other.ranges;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, ranges.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BaselineRequest')
          ..add('date', date)
          ..add('ranges', ranges))
        .toString();
  }
}

class BaselineRequestBuilder
    implements Builder<BaselineRequest, BaselineRequestBuilder> {
  _$BaselineRequest? _$v;

  String? _date;
  String? get date => _$this._date;
  set date(String? date) => _$this._date = date;

  ListBuilder<Range>? _ranges;
  ListBuilder<Range> get ranges => _$this._ranges ??= ListBuilder<Range>();
  set ranges(ListBuilder<Range>? ranges) => _$this._ranges = ranges;

  BaselineRequestBuilder() {
    BaselineRequest._defaults(this);
  }

  BaselineRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _date = $v.date;
      _ranges = $v.ranges.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BaselineRequest other) {
    _$v = other as _$BaselineRequest;
  }

  @override
  void update(void Function(BaselineRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BaselineRequest build() => _build();

  _$BaselineRequest _build() {
    _$BaselineRequest _$result;
    try {
      _$result = _$v ??
          _$BaselineRequest._(
            date: date,
            ranges: ranges.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'ranges';
        ranges.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BaselineRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
