// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hizb_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$HizbDto extends HizbDto {
  @override
  final double memorizedFraction;
  @override
  final bool needsRevision;
  @override
  final int number;

  factory _$HizbDto([void Function(HizbDtoBuilder)? updates]) =>
      (HizbDtoBuilder()..update(updates))._build();

  _$HizbDto._(
      {required this.memorizedFraction,
      required this.needsRevision,
      required this.number})
      : super._();
  @override
  HizbDto rebuild(void Function(HizbDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  HizbDtoBuilder toBuilder() => HizbDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is HizbDto &&
        memorizedFraction == other.memorizedFraction &&
        needsRevision == other.needsRevision &&
        number == other.number;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, memorizedFraction.hashCode);
    _$hash = $jc(_$hash, needsRevision.hashCode);
    _$hash = $jc(_$hash, number.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'HizbDto')
          ..add('memorizedFraction', memorizedFraction)
          ..add('needsRevision', needsRevision)
          ..add('number', number))
        .toString();
  }
}

class HizbDtoBuilder implements Builder<HizbDto, HizbDtoBuilder> {
  _$HizbDto? _$v;

  double? _memorizedFraction;
  double? get memorizedFraction => _$this._memorizedFraction;
  set memorizedFraction(double? memorizedFraction) =>
      _$this._memorizedFraction = memorizedFraction;

  bool? _needsRevision;
  bool? get needsRevision => _$this._needsRevision;
  set needsRevision(bool? needsRevision) =>
      _$this._needsRevision = needsRevision;

  int? _number;
  int? get number => _$this._number;
  set number(int? number) => _$this._number = number;

  HizbDtoBuilder() {
    HizbDto._defaults(this);
  }

  HizbDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _memorizedFraction = $v.memorizedFraction;
      _needsRevision = $v.needsRevision;
      _number = $v.number;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(HizbDto other) {
    _$v = other as _$HizbDto;
  }

  @override
  void update(void Function(HizbDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  HizbDto build() => _build();

  _$HizbDto _build() {
    final _$result = _$v ??
        _$HizbDto._(
          memorizedFraction: BuiltValueNullFieldError.checkNotNull(
              memorizedFraction, r'HizbDto', 'memorizedFraction'),
          needsRevision: BuiltValueNullFieldError.checkNotNull(
              needsRevision, r'HizbDto', 'needsRevision'),
          number: BuiltValueNullFieldError.checkNotNull(
              number, r'HizbDto', 'number'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
