// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wilaya_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$WilayaDto extends WilayaDto {
  @override
  final String code;
  @override
  final String nameAr;
  @override
  final String nameLatin;

  factory _$WilayaDto([void Function(WilayaDtoBuilder)? updates]) =>
      (WilayaDtoBuilder()..update(updates))._build();

  _$WilayaDto._(
      {required this.code, required this.nameAr, required this.nameLatin})
      : super._();
  @override
  WilayaDto rebuild(void Function(WilayaDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WilayaDtoBuilder toBuilder() => WilayaDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WilayaDto &&
        code == other.code &&
        nameAr == other.nameAr &&
        nameLatin == other.nameLatin;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, nameAr.hashCode);
    _$hash = $jc(_$hash, nameLatin.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WilayaDto')
          ..add('code', code)
          ..add('nameAr', nameAr)
          ..add('nameLatin', nameLatin))
        .toString();
  }
}

class WilayaDtoBuilder implements Builder<WilayaDto, WilayaDtoBuilder> {
  _$WilayaDto? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _nameAr;
  String? get nameAr => _$this._nameAr;
  set nameAr(String? nameAr) => _$this._nameAr = nameAr;

  String? _nameLatin;
  String? get nameLatin => _$this._nameLatin;
  set nameLatin(String? nameLatin) => _$this._nameLatin = nameLatin;

  WilayaDtoBuilder() {
    WilayaDto._defaults(this);
  }

  WilayaDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _nameAr = $v.nameAr;
      _nameLatin = $v.nameLatin;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WilayaDto other) {
    _$v = other as _$WilayaDto;
  }

  @override
  void update(void Function(WilayaDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WilayaDto build() => _build();

  _$WilayaDto _build() {
    final _$result = _$v ??
        _$WilayaDto._(
          code:
              BuiltValueNullFieldError.checkNotNull(code, r'WilayaDto', 'code'),
          nameAr: BuiltValueNullFieldError.checkNotNull(
              nameAr, r'WilayaDto', 'nameAr'),
          nameLatin: BuiltValueNullFieldError.checkNotNull(
              nameLatin, r'WilayaDto', 'nameLatin'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
