// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'range.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Range extends Range {
  @override
  final int fromIdx;
  @override
  final int toIdx;

  factory _$Range([void Function(RangeBuilder)? updates]) =>
      (RangeBuilder()..update(updates))._build();

  _$Range._({required this.fromIdx, required this.toIdx}) : super._();
  @override
  Range rebuild(void Function(RangeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RangeBuilder toBuilder() => RangeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Range && fromIdx == other.fromIdx && toIdx == other.toIdx;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, fromIdx.hashCode);
    _$hash = $jc(_$hash, toIdx.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Range')
          ..add('fromIdx', fromIdx)
          ..add('toIdx', toIdx))
        .toString();
  }
}

class RangeBuilder implements Builder<Range, RangeBuilder> {
  _$Range? _$v;

  int? _fromIdx;
  int? get fromIdx => _$this._fromIdx;
  set fromIdx(int? fromIdx) => _$this._fromIdx = fromIdx;

  int? _toIdx;
  int? get toIdx => _$this._toIdx;
  set toIdx(int? toIdx) => _$this._toIdx = toIdx;

  RangeBuilder() {
    Range._defaults(this);
  }

  RangeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fromIdx = $v.fromIdx;
      _toIdx = $v.toIdx;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Range other) {
    _$v = other as _$Range;
  }

  @override
  void update(void Function(RangeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Range build() => _build();

  _$Range _build() {
    final _$result = _$v ??
        _$Range._(
          fromIdx: BuiltValueNullFieldError.checkNotNull(
              fromIdx, r'Range', 'fromIdx'),
          toIdx:
              BuiltValueNullFieldError.checkNotNull(toIdx, r'Range', 'toIdx'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
