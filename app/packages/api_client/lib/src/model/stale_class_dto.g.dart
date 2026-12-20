// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stale_class_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StaleClassDto extends StaleClassDto {
  @override
  final String classId;
  @override
  final Date? lastSessionDate;
  @override
  final String name;

  factory _$StaleClassDto([void Function(StaleClassDtoBuilder)? updates]) =>
      (StaleClassDtoBuilder()..update(updates))._build();

  _$StaleClassDto._(
      {required this.classId, this.lastSessionDate, required this.name})
      : super._();
  @override
  StaleClassDto rebuild(void Function(StaleClassDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StaleClassDtoBuilder toBuilder() => StaleClassDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StaleClassDto &&
        classId == other.classId &&
        lastSessionDate == other.lastSessionDate &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, classId.hashCode);
    _$hash = $jc(_$hash, lastSessionDate.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StaleClassDto')
          ..add('classId', classId)
          ..add('lastSessionDate', lastSessionDate)
          ..add('name', name))
        .toString();
  }
}

class StaleClassDtoBuilder
    implements Builder<StaleClassDto, StaleClassDtoBuilder> {
  _$StaleClassDto? _$v;

  String? _classId;
  String? get classId => _$this._classId;
  set classId(String? classId) => _$this._classId = classId;

  Date? _lastSessionDate;
  Date? get lastSessionDate => _$this._lastSessionDate;
  set lastSessionDate(Date? lastSessionDate) =>
      _$this._lastSessionDate = lastSessionDate;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  StaleClassDtoBuilder() {
    StaleClassDto._defaults(this);
  }

  StaleClassDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _classId = $v.classId;
      _lastSessionDate = $v.lastSessionDate;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StaleClassDto other) {
    _$v = other as _$StaleClassDto;
  }

  @override
  void update(void Function(StaleClassDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StaleClassDto build() => _build();

  _$StaleClassDto _build() {
    final _$result = _$v ??
        _$StaleClassDto._(
          classId: BuiltValueNullFieldError.checkNotNull(
              classId, r'StaleClassDto', 'classId'),
          lastSessionDate: lastSessionDate,
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'StaleClassDto', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
