// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'labeled_range.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LabeledRange extends LabeledRange {
  @override
  final int fromIdx;
  @override
  final String label;
  @override
  final int toIdx;

  factory _$LabeledRange([void Function(LabeledRangeBuilder)? updates]) =>
      (LabeledRangeBuilder()..update(updates))._build();

  _$LabeledRange._(
      {required this.fromIdx, required this.label, required this.toIdx})
      : super._();
  @override
  LabeledRange rebuild(void Function(LabeledRangeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LabeledRangeBuilder toBuilder() => LabeledRangeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LabeledRange &&
        fromIdx == other.fromIdx &&
        label == other.label &&
        toIdx == other.toIdx;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, fromIdx.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, toIdx.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LabeledRange')
          ..add('fromIdx', fromIdx)
          ..add('label', label)
          ..add('toIdx', toIdx))
        .toString();
  }
}

class LabeledRangeBuilder
    implements Builder<LabeledRange, LabeledRangeBuilder> {
  _$LabeledRange? _$v;

  int? _fromIdx;
  int? get fromIdx => _$this._fromIdx;
  set fromIdx(int? fromIdx) => _$this._fromIdx = fromIdx;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  int? _toIdx;
  int? get toIdx => _$this._toIdx;
  set toIdx(int? toIdx) => _$this._toIdx = toIdx;

  LabeledRangeBuilder() {
    LabeledRange._defaults(this);
  }

  LabeledRangeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fromIdx = $v.fromIdx;
      _label = $v.label;
      _toIdx = $v.toIdx;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LabeledRange other) {
    _$v = other as _$LabeledRange;
  }

  @override
  void update(void Function(LabeledRangeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LabeledRange build() => _build();

  _$LabeledRange _build() {
    final _$result = _$v ??
        _$LabeledRange._(
          fromIdx: BuiltValueNullFieldError.checkNotNull(
              fromIdx, r'LabeledRange', 'fromIdx'),
          label: BuiltValueNullFieldError.checkNotNull(
              label, r'LabeledRange', 'label'),
          toIdx: BuiltValueNullFieldError.checkNotNull(
              toIdx, r'LabeledRange', 'toIdx'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
