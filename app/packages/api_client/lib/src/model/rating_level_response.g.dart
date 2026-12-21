// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_level_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RatingLevelResponse extends RatingLevelResponse {
  @override
  final bool archived;
  @override
  final String color;
  @override
  final bool countsAsMemorized;
  @override
  final bool flagsRevision;
  @override
  final String id;
  @override
  final String label;
  @override
  final String labelAr;
  @override
  final int rank;

  factory _$RatingLevelResponse(
          [void Function(RatingLevelResponseBuilder)? updates]) =>
      (RatingLevelResponseBuilder()..update(updates))._build();

  _$RatingLevelResponse._(
      {required this.archived,
      required this.color,
      required this.countsAsMemorized,
      required this.flagsRevision,
      required this.id,
      required this.label,
      required this.labelAr,
      required this.rank})
      : super._();
  @override
  RatingLevelResponse rebuild(
          void Function(RatingLevelResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RatingLevelResponseBuilder toBuilder() =>
      RatingLevelResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RatingLevelResponse &&
        archived == other.archived &&
        color == other.color &&
        countsAsMemorized == other.countsAsMemorized &&
        flagsRevision == other.flagsRevision &&
        id == other.id &&
        label == other.label &&
        labelAr == other.labelAr &&
        rank == other.rank;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, archived.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, countsAsMemorized.hashCode);
    _$hash = $jc(_$hash, flagsRevision.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, labelAr.hashCode);
    _$hash = $jc(_$hash, rank.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RatingLevelResponse')
          ..add('archived', archived)
          ..add('color', color)
          ..add('countsAsMemorized', countsAsMemorized)
          ..add('flagsRevision', flagsRevision)
          ..add('id', id)
          ..add('label', label)
          ..add('labelAr', labelAr)
          ..add('rank', rank))
        .toString();
  }
}

class RatingLevelResponseBuilder
    implements Builder<RatingLevelResponse, RatingLevelResponseBuilder> {
  _$RatingLevelResponse? _$v;

  bool? _archived;
  bool? get archived => _$this._archived;
  set archived(bool? archived) => _$this._archived = archived;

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

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  String? _labelAr;
  String? get labelAr => _$this._labelAr;
  set labelAr(String? labelAr) => _$this._labelAr = labelAr;

  int? _rank;
  int? get rank => _$this._rank;
  set rank(int? rank) => _$this._rank = rank;

  RatingLevelResponseBuilder() {
    RatingLevelResponse._defaults(this);
  }

  RatingLevelResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _archived = $v.archived;
      _color = $v.color;
      _countsAsMemorized = $v.countsAsMemorized;
      _flagsRevision = $v.flagsRevision;
      _id = $v.id;
      _label = $v.label;
      _labelAr = $v.labelAr;
      _rank = $v.rank;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RatingLevelResponse other) {
    _$v = other as _$RatingLevelResponse;
  }

  @override
  void update(void Function(RatingLevelResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RatingLevelResponse build() => _build();

  _$RatingLevelResponse _build() {
    final _$result = _$v ??
        _$RatingLevelResponse._(
          archived: BuiltValueNullFieldError.checkNotNull(
              archived, r'RatingLevelResponse', 'archived'),
          color: BuiltValueNullFieldError.checkNotNull(
              color, r'RatingLevelResponse', 'color'),
          countsAsMemorized: BuiltValueNullFieldError.checkNotNull(
              countsAsMemorized, r'RatingLevelResponse', 'countsAsMemorized'),
          flagsRevision: BuiltValueNullFieldError.checkNotNull(
              flagsRevision, r'RatingLevelResponse', 'flagsRevision'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'RatingLevelResponse', 'id'),
          label: BuiltValueNullFieldError.checkNotNull(
              label, r'RatingLevelResponse', 'label'),
          labelAr: BuiltValueNullFieldError.checkNotNull(
              labelAr, r'RatingLevelResponse', 'labelAr'),
          rank: BuiltValueNullFieldError.checkNotNull(
              rank, r'RatingLevelResponse', 'rank'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
