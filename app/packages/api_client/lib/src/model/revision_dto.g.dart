// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revision_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RevisionDto extends RevisionDto {
  @override
  final int fromIdx;
  @override
  final String label;
  @override
  final Date since;
  @override
  final int toIdx;
  @override
  final bool weak;

  factory _$RevisionDto([void Function(RevisionDtoBuilder)? updates]) =>
      (RevisionDtoBuilder()..update(updates))._build();

  _$RevisionDto._(
      {required this.fromIdx,
      required this.label,
      required this.since,
      required this.toIdx,
      required this.weak})
      : super._();
  @override
  RevisionDto rebuild(void Function(RevisionDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RevisionDtoBuilder toBuilder() => RevisionDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RevisionDto &&
        fromIdx == other.fromIdx &&
        label == other.label &&
        since == other.since &&
        toIdx == other.toIdx &&
        weak == other.weak;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, fromIdx.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, since.hashCode);
    _$hash = $jc(_$hash, toIdx.hashCode);
    _$hash = $jc(_$hash, weak.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RevisionDto')
          ..add('fromIdx', fromIdx)
          ..add('label', label)
          ..add('since', since)
          ..add('toIdx', toIdx)
          ..add('weak', weak))
        .toString();
  }
}

class RevisionDtoBuilder implements Builder<RevisionDto, RevisionDtoBuilder> {
  _$RevisionDto? _$v;

  int? _fromIdx;
  int? get fromIdx => _$this._fromIdx;
  set fromIdx(int? fromIdx) => _$this._fromIdx = fromIdx;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  Date? _since;
  Date? get since => _$this._since;
  set since(Date? since) => _$this._since = since;

  int? _toIdx;
  int? get toIdx => _$this._toIdx;
  set toIdx(int? toIdx) => _$this._toIdx = toIdx;

  bool? _weak;
  bool? get weak => _$this._weak;
  set weak(bool? weak) => _$this._weak = weak;

  RevisionDtoBuilder() {
    RevisionDto._defaults(this);
  }

  RevisionDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fromIdx = $v.fromIdx;
      _label = $v.label;
      _since = $v.since;
      _toIdx = $v.toIdx;
      _weak = $v.weak;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RevisionDto other) {
    _$v = other as _$RevisionDto;
  }

  @override
  void update(void Function(RevisionDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RevisionDto build() => _build();

  _$RevisionDto _build() {
    final _$result = _$v ??
        _$RevisionDto._(
          fromIdx: BuiltValueNullFieldError.checkNotNull(
              fromIdx, r'RevisionDto', 'fromIdx'),
          label: BuiltValueNullFieldError.checkNotNull(
              label, r'RevisionDto', 'label'),
          since: BuiltValueNullFieldError.checkNotNull(
              since, r'RevisionDto', 'since'),
          toIdx: BuiltValueNullFieldError.checkNotNull(
              toIdx, r'RevisionDto', 'toIdx'),
          weak: BuiltValueNullFieldError.checkNotNull(
              weak, r'RevisionDto', 'weak'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
