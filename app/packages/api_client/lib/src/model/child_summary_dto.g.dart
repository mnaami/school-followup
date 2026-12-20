// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_summary_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ChildSummaryDtoRelationEnum _$childSummaryDtoRelationEnum_FATHER =
    const ChildSummaryDtoRelationEnum._('FATHER');
const ChildSummaryDtoRelationEnum _$childSummaryDtoRelationEnum_MOTHER =
    const ChildSummaryDtoRelationEnum._('MOTHER');
const ChildSummaryDtoRelationEnum _$childSummaryDtoRelationEnum_GUARDIAN =
    const ChildSummaryDtoRelationEnum._('GUARDIAN');

ChildSummaryDtoRelationEnum _$childSummaryDtoRelationEnumValueOf(String name) {
  switch (name) {
    case 'FATHER':
      return _$childSummaryDtoRelationEnum_FATHER;
    case 'MOTHER':
      return _$childSummaryDtoRelationEnum_MOTHER;
    case 'GUARDIAN':
      return _$childSummaryDtoRelationEnum_GUARDIAN;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ChildSummaryDtoRelationEnum>
    _$childSummaryDtoRelationEnumValues =
    BuiltSet<ChildSummaryDtoRelationEnum>(const <ChildSummaryDtoRelationEnum>[
  _$childSummaryDtoRelationEnum_FATHER,
  _$childSummaryDtoRelationEnum_MOTHER,
  _$childSummaryDtoRelationEnum_GUARDIAN,
]);

const ChildSummaryDtoRiwayaEnum _$childSummaryDtoRiwayaEnum_WARSH =
    const ChildSummaryDtoRiwayaEnum._('WARSH');
const ChildSummaryDtoRiwayaEnum _$childSummaryDtoRiwayaEnum_HAFS =
    const ChildSummaryDtoRiwayaEnum._('HAFS');

ChildSummaryDtoRiwayaEnum _$childSummaryDtoRiwayaEnumValueOf(String name) {
  switch (name) {
    case 'WARSH':
      return _$childSummaryDtoRiwayaEnum_WARSH;
    case 'HAFS':
      return _$childSummaryDtoRiwayaEnum_HAFS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ChildSummaryDtoRiwayaEnum> _$childSummaryDtoRiwayaEnumValues =
    BuiltSet<ChildSummaryDtoRiwayaEnum>(const <ChildSummaryDtoRiwayaEnum>[
  _$childSummaryDtoRiwayaEnum_WARSH,
  _$childSummaryDtoRiwayaEnum_HAFS,
]);

Serializer<ChildSummaryDtoRelationEnum>
    _$childSummaryDtoRelationEnumSerializer =
    _$ChildSummaryDtoRelationEnumSerializer();
Serializer<ChildSummaryDtoRiwayaEnum> _$childSummaryDtoRiwayaEnumSerializer =
    _$ChildSummaryDtoRiwayaEnumSerializer();

class _$ChildSummaryDtoRelationEnumSerializer
    implements PrimitiveSerializer<ChildSummaryDtoRelationEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'FATHER': 'FATHER',
    'MOTHER': 'MOTHER',
    'GUARDIAN': 'GUARDIAN',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'FATHER': 'FATHER',
    'MOTHER': 'MOTHER',
    'GUARDIAN': 'GUARDIAN',
  };

  @override
  final Iterable<Type> types = const <Type>[ChildSummaryDtoRelationEnum];
  @override
  final String wireName = 'ChildSummaryDtoRelationEnum';

  @override
  Object serialize(Serializers serializers, ChildSummaryDtoRelationEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ChildSummaryDtoRelationEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ChildSummaryDtoRelationEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ChildSummaryDtoRiwayaEnumSerializer
    implements PrimitiveSerializer<ChildSummaryDtoRiwayaEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };

  @override
  final Iterable<Type> types = const <Type>[ChildSummaryDtoRiwayaEnum];
  @override
  final String wireName = 'ChildSummaryDtoRiwayaEnum';

  @override
  Object serialize(Serializers serializers, ChildSummaryDtoRiwayaEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ChildSummaryDtoRiwayaEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ChildSummaryDtoRiwayaEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ChildSummaryDto extends ChildSummaryDto {
  @override
  final String? className;
  @override
  final String firstName;
  @override
  final String institutionId;
  @override
  final String institutionName;
  @override
  final String lastName;
  @override
  final double percent;
  @override
  final LabeledRange? reached;
  @override
  final ChildSummaryDtoRelationEnum relation;
  @override
  final ChildSummaryDtoRiwayaEnum riwaya;
  @override
  final String studentId;

  factory _$ChildSummaryDto([void Function(ChildSummaryDtoBuilder)? updates]) =>
      (ChildSummaryDtoBuilder()..update(updates))._build();

  _$ChildSummaryDto._(
      {this.className,
      required this.firstName,
      required this.institutionId,
      required this.institutionName,
      required this.lastName,
      required this.percent,
      this.reached,
      required this.relation,
      required this.riwaya,
      required this.studentId})
      : super._();
  @override
  ChildSummaryDto rebuild(void Function(ChildSummaryDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ChildSummaryDtoBuilder toBuilder() => ChildSummaryDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ChildSummaryDto &&
        className == other.className &&
        firstName == other.firstName &&
        institutionId == other.institutionId &&
        institutionName == other.institutionName &&
        lastName == other.lastName &&
        percent == other.percent &&
        reached == other.reached &&
        relation == other.relation &&
        riwaya == other.riwaya &&
        studentId == other.studentId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, className.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, institutionId.hashCode);
    _$hash = $jc(_$hash, institutionName.hashCode);
    _$hash = $jc(_$hash, lastName.hashCode);
    _$hash = $jc(_$hash, percent.hashCode);
    _$hash = $jc(_$hash, reached.hashCode);
    _$hash = $jc(_$hash, relation.hashCode);
    _$hash = $jc(_$hash, riwaya.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ChildSummaryDto')
          ..add('className', className)
          ..add('firstName', firstName)
          ..add('institutionId', institutionId)
          ..add('institutionName', institutionName)
          ..add('lastName', lastName)
          ..add('percent', percent)
          ..add('reached', reached)
          ..add('relation', relation)
          ..add('riwaya', riwaya)
          ..add('studentId', studentId))
        .toString();
  }
}

class ChildSummaryDtoBuilder
    implements Builder<ChildSummaryDto, ChildSummaryDtoBuilder> {
  _$ChildSummaryDto? _$v;

  String? _className;
  String? get className => _$this._className;
  set className(String? className) => _$this._className = className;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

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

  double? _percent;
  double? get percent => _$this._percent;
  set percent(double? percent) => _$this._percent = percent;

  LabeledRangeBuilder? _reached;
  LabeledRangeBuilder get reached => _$this._reached ??= LabeledRangeBuilder();
  set reached(LabeledRangeBuilder? reached) => _$this._reached = reached;

  ChildSummaryDtoRelationEnum? _relation;
  ChildSummaryDtoRelationEnum? get relation => _$this._relation;
  set relation(ChildSummaryDtoRelationEnum? relation) =>
      _$this._relation = relation;

  ChildSummaryDtoRiwayaEnum? _riwaya;
  ChildSummaryDtoRiwayaEnum? get riwaya => _$this._riwaya;
  set riwaya(ChildSummaryDtoRiwayaEnum? riwaya) => _$this._riwaya = riwaya;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  ChildSummaryDtoBuilder() {
    ChildSummaryDto._defaults(this);
  }

  ChildSummaryDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _className = $v.className;
      _firstName = $v.firstName;
      _institutionId = $v.institutionId;
      _institutionName = $v.institutionName;
      _lastName = $v.lastName;
      _percent = $v.percent;
      _reached = $v.reached?.toBuilder();
      _relation = $v.relation;
      _riwaya = $v.riwaya;
      _studentId = $v.studentId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ChildSummaryDto other) {
    _$v = other as _$ChildSummaryDto;
  }

  @override
  void update(void Function(ChildSummaryDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ChildSummaryDto build() => _build();

  _$ChildSummaryDto _build() {
    _$ChildSummaryDto _$result;
    try {
      _$result = _$v ??
          _$ChildSummaryDto._(
            className: className,
            firstName: BuiltValueNullFieldError.checkNotNull(
                firstName, r'ChildSummaryDto', 'firstName'),
            institutionId: BuiltValueNullFieldError.checkNotNull(
                institutionId, r'ChildSummaryDto', 'institutionId'),
            institutionName: BuiltValueNullFieldError.checkNotNull(
                institutionName, r'ChildSummaryDto', 'institutionName'),
            lastName: BuiltValueNullFieldError.checkNotNull(
                lastName, r'ChildSummaryDto', 'lastName'),
            percent: BuiltValueNullFieldError.checkNotNull(
                percent, r'ChildSummaryDto', 'percent'),
            reached: _reached?.build(),
            relation: BuiltValueNullFieldError.checkNotNull(
                relation, r'ChildSummaryDto', 'relation'),
            riwaya: BuiltValueNullFieldError.checkNotNull(
                riwaya, r'ChildSummaryDto', 'riwaya'),
            studentId: BuiltValueNullFieldError.checkNotNull(
                studentId, r'ChildSummaryDto', 'studentId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'reached';
        _reached?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ChildSummaryDto', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
