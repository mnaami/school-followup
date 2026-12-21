// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_card_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ChildCardDtoRiwayaEnum _$childCardDtoRiwayaEnum_WARSH =
    const ChildCardDtoRiwayaEnum._('WARSH');
const ChildCardDtoRiwayaEnum _$childCardDtoRiwayaEnum_HAFS =
    const ChildCardDtoRiwayaEnum._('HAFS');

ChildCardDtoRiwayaEnum _$childCardDtoRiwayaEnumValueOf(String name) {
  switch (name) {
    case 'WARSH':
      return _$childCardDtoRiwayaEnum_WARSH;
    case 'HAFS':
      return _$childCardDtoRiwayaEnum_HAFS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ChildCardDtoRiwayaEnum> _$childCardDtoRiwayaEnumValues =
    BuiltSet<ChildCardDtoRiwayaEnum>(const <ChildCardDtoRiwayaEnum>[
  _$childCardDtoRiwayaEnum_WARSH,
  _$childCardDtoRiwayaEnum_HAFS,
]);

Serializer<ChildCardDtoRiwayaEnum> _$childCardDtoRiwayaEnumSerializer =
    _$ChildCardDtoRiwayaEnumSerializer();

class _$ChildCardDtoRiwayaEnumSerializer
    implements PrimitiveSerializer<ChildCardDtoRiwayaEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };

  @override
  final Iterable<Type> types = const <Type>[ChildCardDtoRiwayaEnum];
  @override
  final String wireName = 'ChildCardDtoRiwayaEnum';

  @override
  Object serialize(Serializers serializers, ChildCardDtoRiwayaEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ChildCardDtoRiwayaEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ChildCardDtoRiwayaEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ChildCardDto extends ChildCardDto {
  @override
  final num? attendanceRate30d;
  @override
  final String? className;
  @override
  final String firstName;
  @override
  final num hizbMemorized;
  @override
  final int hizbTotal;
  @override
  final String institutionId;
  @override
  final String institutionName;
  @override
  final String lastName;
  @override
  final LastNewDto? lastNew;
  @override
  final Date? lastSessionDate;
  @override
  final OccurrenceDto? nextClass;
  @override
  final num percent;
  @override
  final ChildCardDtoRiwayaEnum riwaya;
  @override
  final String studentId;

  factory _$ChildCardDto([void Function(ChildCardDtoBuilder)? updates]) =>
      (ChildCardDtoBuilder()..update(updates))._build();

  _$ChildCardDto._(
      {this.attendanceRate30d,
      this.className,
      required this.firstName,
      required this.hizbMemorized,
      required this.hizbTotal,
      required this.institutionId,
      required this.institutionName,
      required this.lastName,
      this.lastNew,
      this.lastSessionDate,
      this.nextClass,
      required this.percent,
      required this.riwaya,
      required this.studentId})
      : super._();
  @override
  ChildCardDto rebuild(void Function(ChildCardDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ChildCardDtoBuilder toBuilder() => ChildCardDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ChildCardDto &&
        attendanceRate30d == other.attendanceRate30d &&
        className == other.className &&
        firstName == other.firstName &&
        hizbMemorized == other.hizbMemorized &&
        hizbTotal == other.hizbTotal &&
        institutionId == other.institutionId &&
        institutionName == other.institutionName &&
        lastName == other.lastName &&
        lastNew == other.lastNew &&
        lastSessionDate == other.lastSessionDate &&
        nextClass == other.nextClass &&
        percent == other.percent &&
        riwaya == other.riwaya &&
        studentId == other.studentId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, attendanceRate30d.hashCode);
    _$hash = $jc(_$hash, className.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, hizbMemorized.hashCode);
    _$hash = $jc(_$hash, hizbTotal.hashCode);
    _$hash = $jc(_$hash, institutionId.hashCode);
    _$hash = $jc(_$hash, institutionName.hashCode);
    _$hash = $jc(_$hash, lastName.hashCode);
    _$hash = $jc(_$hash, lastNew.hashCode);
    _$hash = $jc(_$hash, lastSessionDate.hashCode);
    _$hash = $jc(_$hash, nextClass.hashCode);
    _$hash = $jc(_$hash, percent.hashCode);
    _$hash = $jc(_$hash, riwaya.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ChildCardDto')
          ..add('attendanceRate30d', attendanceRate30d)
          ..add('className', className)
          ..add('firstName', firstName)
          ..add('hizbMemorized', hizbMemorized)
          ..add('hizbTotal', hizbTotal)
          ..add('institutionId', institutionId)
          ..add('institutionName', institutionName)
          ..add('lastName', lastName)
          ..add('lastNew', lastNew)
          ..add('lastSessionDate', lastSessionDate)
          ..add('nextClass', nextClass)
          ..add('percent', percent)
          ..add('riwaya', riwaya)
          ..add('studentId', studentId))
        .toString();
  }
}

class ChildCardDtoBuilder
    implements Builder<ChildCardDto, ChildCardDtoBuilder> {
  _$ChildCardDto? _$v;

  num? _attendanceRate30d;
  num? get attendanceRate30d => _$this._attendanceRate30d;
  set attendanceRate30d(num? attendanceRate30d) =>
      _$this._attendanceRate30d = attendanceRate30d;

  String? _className;
  String? get className => _$this._className;
  set className(String? className) => _$this._className = className;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  num? _hizbMemorized;
  num? get hizbMemorized => _$this._hizbMemorized;
  set hizbMemorized(num? hizbMemorized) =>
      _$this._hizbMemorized = hizbMemorized;

  int? _hizbTotal;
  int? get hizbTotal => _$this._hizbTotal;
  set hizbTotal(int? hizbTotal) => _$this._hizbTotal = hizbTotal;

  String? _institutionId;
  String? get institutionId => _$this._institutionId;
  set institutionId(String? institutionId) =>
      _$this._institutionId = institutionId;

  String? _institutionName;
  String? get institutionName => _$this._institutionName;
  set institutionName(String? institutionName) =>
      _$this._institutionName = institutionName;

  String? _lastName;
  String? get lastName => _$this._lastName;
  set lastName(String? lastName) => _$this._lastName = lastName;

  LastNewDtoBuilder? _lastNew;
  LastNewDtoBuilder get lastNew => _$this._lastNew ??= LastNewDtoBuilder();
  set lastNew(LastNewDtoBuilder? lastNew) => _$this._lastNew = lastNew;

  Date? _lastSessionDate;
  Date? get lastSessionDate => _$this._lastSessionDate;
  set lastSessionDate(Date? lastSessionDate) =>
      _$this._lastSessionDate = lastSessionDate;

  OccurrenceDtoBuilder? _nextClass;
  OccurrenceDtoBuilder get nextClass =>
      _$this._nextClass ??= OccurrenceDtoBuilder();
  set nextClass(OccurrenceDtoBuilder? nextClass) =>
      _$this._nextClass = nextClass;

  num? _percent;
  num? get percent => _$this._percent;
  set percent(num? percent) => _$this._percent = percent;

  ChildCardDtoRiwayaEnum? _riwaya;
  ChildCardDtoRiwayaEnum? get riwaya => _$this._riwaya;
  set riwaya(ChildCardDtoRiwayaEnum? riwaya) => _$this._riwaya = riwaya;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  ChildCardDtoBuilder() {
    ChildCardDto._defaults(this);
  }

  ChildCardDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _attendanceRate30d = $v.attendanceRate30d;
      _className = $v.className;
      _firstName = $v.firstName;
      _hizbMemorized = $v.hizbMemorized;
      _hizbTotal = $v.hizbTotal;
      _institutionId = $v.institutionId;
      _institutionName = $v.institutionName;
      _lastName = $v.lastName;
      _lastNew = $v.lastNew?.toBuilder();
      _lastSessionDate = $v.lastSessionDate;
      _nextClass = $v.nextClass?.toBuilder();
      _percent = $v.percent;
      _riwaya = $v.riwaya;
      _studentId = $v.studentId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ChildCardDto other) {
    _$v = other as _$ChildCardDto;
  }

  @override
  void update(void Function(ChildCardDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ChildCardDto build() => _build();

  _$ChildCardDto _build() {
    _$ChildCardDto _$result;
    try {
      _$result = _$v ??
          _$ChildCardDto._(
            attendanceRate30d: attendanceRate30d,
            className: className,
            firstName: BuiltValueNullFieldError.checkNotNull(
                firstName, r'ChildCardDto', 'firstName'),
            hizbMemorized: BuiltValueNullFieldError.checkNotNull(
                hizbMemorized, r'ChildCardDto', 'hizbMemorized'),
            hizbTotal: BuiltValueNullFieldError.checkNotNull(
                hizbTotal, r'ChildCardDto', 'hizbTotal'),
            institutionId: BuiltValueNullFieldError.checkNotNull(
                institutionId, r'ChildCardDto', 'institutionId'),
            institutionName: BuiltValueNullFieldError.checkNotNull(
                institutionName, r'ChildCardDto', 'institutionName'),
            lastName: BuiltValueNullFieldError.checkNotNull(
                lastName, r'ChildCardDto', 'lastName'),
            lastNew: _lastNew?.build(),
            lastSessionDate: lastSessionDate,
            nextClass: _nextClass?.build(),
            percent: BuiltValueNullFieldError.checkNotNull(
                percent, r'ChildCardDto', 'percent'),
            riwaya: BuiltValueNullFieldError.checkNotNull(
                riwaya, r'ChildCardDto', 'riwaya'),
            studentId: BuiltValueNullFieldError.checkNotNull(
                studentId, r'ChildCardDto', 'studentId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'lastNew';
        _lastNew?.build();

        _$failedField = 'nextClass';
        _nextClass?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ChildCardDto', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
