// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'range_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RangeDto extends RangeDto {
  @override
  final int fromIdx;
  @override
  final int toIdx;

  factory _$RangeDto([void Function(RangeDtoBuilder)? updates]) =>
      (RangeDtoBuilder()..update(updates))._build();

  _$RangeDto._({required this.fromIdx, required this.toIdx}) : super._();
  @override
  RangeDto rebuild(void Function(RangeDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RangeDtoBuilder toBuilder() => RangeDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RangeDto &&
        fromIdx == other.fromIdx &&
        toIdx == other.toIdx;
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
    return (newBuiltValueToStringHelper(r'RangeDto')
          ..add('fromIdx', fromIdx)
          ..add('toIdx', toIdx))
        .toString();
  }
}

class RangeDtoBuilder implements Builder<RangeDto, RangeDtoBuilder> {
  _$RangeDto? _$v;

  int? _fromIdx;
  int? get fromIdx => _$this._fromIdx;
  set fromIdx(int? fromIdx) => _$this._fromIdx = fromIdx;

  int? _toIdx;
  int? get toIdx => _$this._toIdx;
  set toIdx(int? toIdx) => _$this._toIdx = toIdx;

  RangeDtoBuilder() {
    RangeDto._defaults(this);
  }

  RangeDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fromIdx = $v.fromIdx;
      _toIdx = $v.toIdx;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RangeDto other) {
    _$v = other as _$RangeDto;
  }

  @override
  void update(void Function(RangeDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RangeDto build() => _build();

  _$RangeDto _build() {
    final _$result = _$v ??
        _$RangeDto._(
          fromIdx: BuiltValueNullFieldError.checkNotNull(
              fromIdx, r'RangeDto', 'fromIdx'),
          toIdx: BuiltValueNullFieldError.checkNotNull(
              toIdx, r'RangeDto', 'toIdx'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
