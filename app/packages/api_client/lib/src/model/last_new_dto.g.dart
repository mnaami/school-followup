// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'last_new_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LastNewDto extends LastNewDto {
  @override
  final Date date;
  @override
  final String label;

  factory _$LastNewDto([void Function(LastNewDtoBuilder)? updates]) =>
      (LastNewDtoBuilder()..update(updates))._build();

  _$LastNewDto._({required this.date, required this.label}) : super._();
  @override
  LastNewDto rebuild(void Function(LastNewDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LastNewDtoBuilder toBuilder() => LastNewDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LastNewDto && date == other.date && label == other.label;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LastNewDto')
          ..add('date', date)
          ..add('label', label))
        .toString();
  }
}

class LastNewDtoBuilder implements Builder<LastNewDto, LastNewDtoBuilder> {
  _$LastNewDto? _$v;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  LastNewDtoBuilder() {
    LastNewDto._defaults(this);
  }

  LastNewDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _date = $v.date;
      _label = $v.label;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LastNewDto other) {
    _$v = other as _$LastNewDto;
  }

  @override
  void update(void Function(LastNewDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LastNewDto build() => _build();

  _$LastNewDto _build() {
    final _$result = _$v ??
        _$LastNewDto._(
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'LastNewDto', 'date'),
          label: BuiltValueNullFieldError.checkNotNull(
              label, r'LastNewDto', 'label'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
