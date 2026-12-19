// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'surah_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SurahDto extends SurahDto {
  @override
  final int ayahCount;
  @override
  final int firstIdx;
  @override
  final int lastIdx;
  @override
  final String nameAr;
  @override
  final String nameLatin;
  @override
  final int number;
  @override
  final String revelation;

  factory _$SurahDto([void Function(SurahDtoBuilder)? updates]) =>
      (SurahDtoBuilder()..update(updates))._build();

  _$SurahDto._(
      {required this.ayahCount,
      required this.firstIdx,
      required this.lastIdx,
      required this.nameAr,
      required this.nameLatin,
      required this.number,
      required this.revelation})
      : super._();
  @override
  SurahDto rebuild(void Function(SurahDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SurahDtoBuilder toBuilder() => SurahDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SurahDto &&
        ayahCount == other.ayahCount &&
        firstIdx == other.firstIdx &&
        lastIdx == other.lastIdx &&
        nameAr == other.nameAr &&
        nameLatin == other.nameLatin &&
        number == other.number &&
        revelation == other.revelation;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, ayahCount.hashCode);
    _$hash = $jc(_$hash, firstIdx.hashCode);
    _$hash = $jc(_$hash, lastIdx.hashCode);
    _$hash = $jc(_$hash, nameAr.hashCode);
    _$hash = $jc(_$hash, nameLatin.hashCode);
    _$hash = $jc(_$hash, number.hashCode);
    _$hash = $jc(_$hash, revelation.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SurahDto')
          ..add('ayahCount', ayahCount)
          ..add('firstIdx', firstIdx)
          ..add('lastIdx', lastIdx)
          ..add('nameAr', nameAr)
          ..add('nameLatin', nameLatin)
          ..add('number', number)
          ..add('revelation', revelation))
        .toString();
  }
}

class SurahDtoBuilder implements Builder<SurahDto, SurahDtoBuilder> {
  _$SurahDto? _$v;

  int? _ayahCount;
  int? get ayahCount => _$this._ayahCount;
  set ayahCount(int? ayahCount) => _$this._ayahCount = ayahCount;

  int? _firstIdx;
  int? get firstIdx => _$this._firstIdx;
  set firstIdx(int? firstIdx) => _$this._firstIdx = firstIdx;

  int? _lastIdx;
  int? get lastIdx => _$this._lastIdx;
  set lastIdx(int? lastIdx) => _$this._lastIdx = lastIdx;

  String? _nameAr;
  String? get nameAr => _$this._nameAr;
  set nameAr(String? nameAr) => _$this._nameAr = nameAr;

  String? _nameLatin;
  String? get nameLatin => _$this._nameLatin;
  set nameLatin(String? nameLatin) => _$this._nameLatin = nameLatin;

  int? _number;
  int? get number => _$this._number;
  set number(int? number) => _$this._number = number;

  String? _revelation;
  String? get revelation => _$this._revelation;
  set revelation(String? revelation) => _$this._revelation = revelation;

  SurahDtoBuilder() {
    SurahDto._defaults(this);
  }

  SurahDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _ayahCount = $v.ayahCount;
      _firstIdx = $v.firstIdx;
      _lastIdx = $v.lastIdx;
      _nameAr = $v.nameAr;
      _nameLatin = $v.nameLatin;
      _number = $v.number;
      _revelation = $v.revelation;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SurahDto other) {
    _$v = other as _$SurahDto;
  }

  @override
  void update(void Function(SurahDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SurahDto build() => _build();

  _$SurahDto _build() {
    final _$result = _$v ??
        _$SurahDto._(
          ayahCount: BuiltValueNullFieldError.checkNotNull(
              ayahCount, r'SurahDto', 'ayahCount'),
          firstIdx: BuiltValueNullFieldError.checkNotNull(
              firstIdx, r'SurahDto', 'firstIdx'),
          lastIdx: BuiltValueNullFieldError.checkNotNull(
              lastIdx, r'SurahDto', 'lastIdx'),
          nameAr: BuiltValueNullFieldError.checkNotNull(
              nameAr, r'SurahDto', 'nameAr'),
          nameLatin: BuiltValueNullFieldError.checkNotNull(
              nameLatin, r'SurahDto', 'nameLatin'),
          number: BuiltValueNullFieldError.checkNotNull(
              number, r'SurahDto', 'number'),
          revelation: BuiltValueNullFieldError.checkNotNull(
              revelation, r'SurahDto', 'revelation'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
