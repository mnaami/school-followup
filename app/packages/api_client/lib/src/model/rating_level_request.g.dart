// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_level_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RatingLevelRequest extends RatingLevelRequest {
  @override
  final String color;
  @override
  final bool countsAsMemorized;
  @override
  final bool flagsRevision;
  @override
  final String labelAr;
  @override
  final int rank;

  factory _$RatingLevelRequest(
          [void Function(RatingLevelRequestBuilder)? updates]) =>
      (RatingLevelRequestBuilder()..update(updates))._build();

  _$RatingLevelRequest._(
      {required this.color,
      required this.countsAsMemorized,
      required this.flagsRevision,
      required this.labelAr,
      required this.rank})
      : super._();
  @override
  RatingLevelRequest rebuild(
          void Function(RatingLevelRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RatingLevelRequestBuilder toBuilder() =>
      RatingLevelRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RatingLevelRequest &&
        color == other.color &&
        countsAsMemorized == other.countsAsMemorized &&
        flagsRevision == other.flagsRevision &&
        labelAr == other.labelAr &&
        rank == other.rank;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, countsAsMemorized.hashCode);
    _$hash = $jc(_$hash, flagsRevision.hashCode);
    _$hash = $jc(_$hash, labelAr.hashCode);
    _$hash = $jc(_$hash, rank.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RatingLevelRequest')
          ..add('color', color)
          ..add('countsAsMemorized', countsAsMemorized)
          ..add('flagsRevision', flagsRevision)
          ..add('labelAr', labelAr)
          ..add('rank', rank))
        .toString();
  }
}

class RatingLevelRequestBuilder
    implements Builder<RatingLevelRequest, RatingLevelRequestBuilder> {
  _$RatingLevelRequest? _$v;

  String? _color;
  String? get color => _$this._color;
  set color(String? color) => _$this._color = color;

  bool? _countsAsMemorized;
  bool? get countsAsMemorized => _$this._countsAsMemorized;
  set countsAsMemorized(bool? countsAsMemorized) =>
      _$this._countsAsMemorized = countsAsMemorized;

  bool? _flagsRevision;
  bool? get flagsRevision => _$this._flagsRevision;
  set flagsRevision(bool? flagsRevision) =>
      _$this._flagsRevision = flagsRevision;

  String? _labelAr;
  String? get labelAr => _$this._labelAr;
  set labelAr(String? labelAr) => _$this._labelAr = labelAr;

  int? _rank;
  int? get rank => _$this._rank;
  set rank(int? rank) => _$this._rank = rank;

  RatingLevelRequestBuilder() {
    RatingLevelRequest._defaults(this);
  }

  RatingLevelRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _color = $v.color;
      _countsAsMemorized = $v.countsAsMemorized;
      _flagsRevision = $v.flagsRevision;
      _labelAr = $v.labelAr;
      _rank = $v.rank;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RatingLevelRequest other) {
    _$v = other as _$RatingLevelRequest;
  }

  @override
  void update(void Function(RatingLevelRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RatingLevelRequest build() => _build();

  _$RatingLevelRequest _build() {
    final _$result = _$v ??
        _$RatingLevelRequest._(
          color: BuiltValueNullFieldError.checkNotNull(
              color, r'RatingLevelRequest', 'color'),
          countsAsMemorized: BuiltValueNullFieldError.checkNotNull(
              countsAsMemorized, r'RatingLevelRequest', 'countsAsMemorized'),
          flagsRevision: BuiltValueNullFieldError.checkNotNull(
              flagsRevision, r'RatingLevelRequest', 'flagsRevision'),
          labelAr: BuiltValueNullFieldError.checkNotNull(
              labelAr, r'RatingLevelRequest', 'labelAr'),
          rank: BuiltValueNullFieldError.checkNotNull(
              rank, r'RatingLevelRequest', 'rank'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
