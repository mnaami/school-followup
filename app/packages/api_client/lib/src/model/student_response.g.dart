// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StudentResponseDirectionEnum _$studentResponseDirectionEnum_BACKWARD =
    const StudentResponseDirectionEnum._('BACKWARD');
const StudentResponseDirectionEnum _$studentResponseDirectionEnum_FORWARD =
    const StudentResponseDirectionEnum._('FORWARD');

StudentResponseDirectionEnum _$studentResponseDirectionEnumValueOf(
    String name) {
  switch (name) {
    case 'BACKWARD':
      return _$studentResponseDirectionEnum_BACKWARD;
    case 'FORWARD':
      return _$studentResponseDirectionEnum_FORWARD;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentResponseDirectionEnum>
    _$studentResponseDirectionEnumValues =
    BuiltSet<StudentResponseDirectionEnum>(const <StudentResponseDirectionEnum>[
  _$studentResponseDirectionEnum_BACKWARD,
  _$studentResponseDirectionEnum_FORWARD,
]);

const StudentResponseEffectiveRiwayaEnum
    _$studentResponseEffectiveRiwayaEnum_WARSH =
    const StudentResponseEffectiveRiwayaEnum._('WARSH');
const StudentResponseEffectiveRiwayaEnum
    _$studentResponseEffectiveRiwayaEnum_HAFS =
    const StudentResponseEffectiveRiwayaEnum._('HAFS');

StudentResponseEffectiveRiwayaEnum _$studentResponseEffectiveRiwayaEnumValueOf(
    String name) {
  switch (name) {
    case 'WARSH':
      return _$studentResponseEffectiveRiwayaEnum_WARSH;
    case 'HAFS':
      return _$studentResponseEffectiveRiwayaEnum_HAFS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentResponseEffectiveRiwayaEnum>
    _$studentResponseEffectiveRiwayaEnumValues = BuiltSet<
        StudentResponseEffectiveRiwayaEnum>(const <StudentResponseEffectiveRiwayaEnum>[
  _$studentResponseEffectiveRiwayaEnum_WARSH,
  _$studentResponseEffectiveRiwayaEnum_HAFS,
]);

const StudentResponseGenderEnum _$studentResponseGenderEnum_MALE =
    const StudentResponseGenderEnum._('MALE');
const StudentResponseGenderEnum _$studentResponseGenderEnum_FEMALE =
    const StudentResponseGenderEnum._('FEMALE');

StudentResponseGenderEnum _$studentResponseGenderEnumValueOf(String name) {
  switch (name) {
    case 'MALE':
      return _$studentResponseGenderEnum_MALE;
    case 'FEMALE':
      return _$studentResponseGenderEnum_FEMALE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentResponseGenderEnum> _$studentResponseGenderEnumValues =
    BuiltSet<StudentResponseGenderEnum>(const <StudentResponseGenderEnum>[
  _$studentResponseGenderEnum_MALE,
  _$studentResponseGenderEnum_FEMALE,
]);

const StudentResponseRiwayaEnum _$studentResponseRiwayaEnum_WARSH =
    const StudentResponseRiwayaEnum._('WARSH');
const StudentResponseRiwayaEnum _$studentResponseRiwayaEnum_HAFS =
    const StudentResponseRiwayaEnum._('HAFS');

StudentResponseRiwayaEnum _$studentResponseRiwayaEnumValueOf(String name) {
  switch (name) {
    case 'WARSH':
      return _$studentResponseRiwayaEnum_WARSH;
    case 'HAFS':
      return _$studentResponseRiwayaEnum_HAFS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentResponseRiwayaEnum> _$studentResponseRiwayaEnumValues =
    BuiltSet<StudentResponseRiwayaEnum>(const <StudentResponseRiwayaEnum>[
  _$studentResponseRiwayaEnum_WARSH,
  _$studentResponseRiwayaEnum_HAFS,
]);

const StudentResponseTrackingUnitEnum _$studentResponseTrackingUnitEnum_SURAH =
    const StudentResponseTrackingUnitEnum._('SURAH');
const StudentResponseTrackingUnitEnum _$studentResponseTrackingUnitEnum_JUZ =
    const StudentResponseTrackingUnitEnum._('JUZ');
const StudentResponseTrackingUnitEnum _$studentResponseTrackingUnitEnum_HIZB =
    const StudentResponseTrackingUnitEnum._('HIZB');
const StudentResponseTrackingUnitEnum _$studentResponseTrackingUnitEnum_SMALL =
    const StudentResponseTrackingUnitEnum._('SMALL');
const StudentResponseTrackingUnitEnum _$studentResponseTrackingUnitEnum_CUSTOM =
    const StudentResponseTrackingUnitEnum._('CUSTOM');

StudentResponseTrackingUnitEnum _$studentResponseTrackingUnitEnumValueOf(
    String name) {
  switch (name) {
    case 'SURAH':
      return _$studentResponseTrackingUnitEnum_SURAH;
    case 'JUZ':
      return _$studentResponseTrackingUnitEnum_JUZ;
    case 'HIZB':
      return _$studentResponseTrackingUnitEnum_HIZB;
    case 'SMALL':
      return _$studentResponseTrackingUnitEnum_SMALL;
    case 'CUSTOM':
      return _$studentResponseTrackingUnitEnum_CUSTOM;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentResponseTrackingUnitEnum>
    _$studentResponseTrackingUnitEnumValues = BuiltSet<
        StudentResponseTrackingUnitEnum>(const <StudentResponseTrackingUnitEnum>[
  _$studentResponseTrackingUnitEnum_SURAH,
  _$studentResponseTrackingUnitEnum_JUZ,
  _$studentResponseTrackingUnitEnum_HIZB,
  _$studentResponseTrackingUnitEnum_SMALL,
  _$studentResponseTrackingUnitEnum_CUSTOM,
]);

Serializer<StudentResponseDirectionEnum>
    _$studentResponseDirectionEnumSerializer =
    _$StudentResponseDirectionEnumSerializer();
Serializer<StudentResponseEffectiveRiwayaEnum>
    _$studentResponseEffectiveRiwayaEnumSerializer =
    _$StudentResponseEffectiveRiwayaEnumSerializer();
Serializer<StudentResponseGenderEnum> _$studentResponseGenderEnumSerializer =
    _$StudentResponseGenderEnumSerializer();
Serializer<StudentResponseRiwayaEnum> _$studentResponseRiwayaEnumSerializer =
    _$StudentResponseRiwayaEnumSerializer();
Serializer<StudentResponseTrackingUnitEnum>
    _$studentResponseTrackingUnitEnumSerializer =
    _$StudentResponseTrackingUnitEnumSerializer();

class _$StudentResponseDirectionEnumSerializer
    implements PrimitiveSerializer<StudentResponseDirectionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'BACKWARD': 'BACKWARD',
    'FORWARD': 'FORWARD',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'BACKWARD': 'BACKWARD',
    'FORWARD': 'FORWARD',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentResponseDirectionEnum];
  @override
  final String wireName = 'StudentResponseDirectionEnum';

  @override
  Object serialize(Serializers serializers, StudentResponseDirectionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StudentResponseDirectionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StudentResponseDirectionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$StudentResponseEffectiveRiwayaEnumSerializer
    implements PrimitiveSerializer<StudentResponseEffectiveRiwayaEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentResponseEffectiveRiwayaEnum];
  @override
  final String wireName = 'StudentResponseEffectiveRiwayaEnum';

  @override
  Object serialize(
          Serializers serializers, StudentResponseEffectiveRiwayaEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StudentResponseEffectiveRiwayaEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StudentResponseEffectiveRiwayaEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$StudentResponseGenderEnumSerializer
    implements PrimitiveSerializer<StudentResponseGenderEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentResponseGenderEnum];
  @override
  final String wireName = 'StudentResponseGenderEnum';

  @override
  Object serialize(Serializers serializers, StudentResponseGenderEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StudentResponseGenderEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StudentResponseGenderEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$StudentResponseRiwayaEnumSerializer
    implements PrimitiveSerializer<StudentResponseRiwayaEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentResponseRiwayaEnum];
  @override
  final String wireName = 'StudentResponseRiwayaEnum';

  @override
  Object serialize(Serializers serializers, StudentResponseRiwayaEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StudentResponseRiwayaEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StudentResponseRiwayaEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$StudentResponseTrackingUnitEnumSerializer
    implements PrimitiveSerializer<StudentResponseTrackingUnitEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'SURAH': 'SURAH',
    'JUZ': 'JUZ',
    'HIZB': 'HIZB',
    'SMALL': 'SMALL',
    'CUSTOM': 'CUSTOM',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'SURAH': 'SURAH',
    'JUZ': 'JUZ',
    'HIZB': 'HIZB',
    'SMALL': 'SMALL',
    'CUSTOM': 'CUSTOM',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentResponseTrackingUnitEnum];
  @override
  final String wireName = 'StudentResponseTrackingUnitEnum';

  @override
  Object serialize(
          Serializers serializers, StudentResponseTrackingUnitEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StudentResponseTrackingUnitEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StudentResponseTrackingUnitEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$StudentResponse extends StudentResponse {
  @override
  final bool active;
  @override
  final Date? birthDate;
  @override
  final String? classId;
  @override
  final DateTime createdAt;
  @override
  final StudentResponseDirectionEnum direction;
  @override
  final StudentResponseEffectiveRiwayaEnum effectiveRiwaya;
  @override
  final String firstName;
  @override
  final StudentResponseGenderEnum gender;
  @override
  final String id;
  @override
  final String lastName;
  @override
  final StudentResponseRiwayaEnum? riwaya;
  @override
  final int? targetFromIdx;
  @override
  final int? targetToIdx;
  @override
  final StudentResponseTrackingUnitEnum trackingUnit;

  factory _$StudentResponse([void Function(StudentResponseBuilder)? updates]) =>
      (StudentResponseBuilder()..update(updates))._build();

  _$StudentResponse._(
      {required this.active,
      this.birthDate,
      this.classId,
      required this.createdAt,
      required this.direction,
      required this.effectiveRiwaya,
      required this.firstName,
      required this.gender,
      required this.id,
      required this.lastName,
      this.riwaya,
      this.targetFromIdx,
      this.targetToIdx,
      required this.trackingUnit})
      : super._();
  @override
  StudentResponse rebuild(void Function(StudentResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StudentResponseBuilder toBuilder() => StudentResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentResponse &&
        active == other.active &&
        birthDate == other.birthDate &&
        classId == other.classId &&
        createdAt == other.createdAt &&
        direction == other.direction &&
        effectiveRiwaya == other.effectiveRiwaya &&
        firstName == other.firstName &&
        gender == other.gender &&
        id == other.id &&
        lastName == other.lastName &&
        riwaya == other.riwaya &&
        targetFromIdx == other.targetFromIdx &&
        targetToIdx == other.targetToIdx &&
        trackingUnit == other.trackingUnit;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, active.hashCode);
    _$hash = $jc(_$hash, birthDate.hashCode);
    _$hash = $jc(_$hash, classId.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, direction.hashCode);
    _$hash = $jc(_$hash, effectiveRiwaya.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, gender.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, lastName.hashCode);
    _$hash = $jc(_$hash, riwaya.hashCode);
    _$hash = $jc(_$hash, targetFromIdx.hashCode);
    _$hash = $jc(_$hash, targetToIdx.hashCode);
    _$hash = $jc(_$hash, trackingUnit.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StudentResponse')
          ..add('active', active)
          ..add('birthDate', birthDate)
          ..add('classId', classId)
          ..add('createdAt', createdAt)
          ..add('direction', direction)
          ..add('effectiveRiwaya', effectiveRiwaya)
          ..add('firstName', firstName)
          ..add('gender', gender)
          ..add('id', id)
          ..add('lastName', lastName)
          ..add('riwaya', riwaya)
          ..add('targetFromIdx', targetFromIdx)
          ..add('targetToIdx', targetToIdx)
          ..add('trackingUnit', trackingUnit))
        .toString();
  }
}

class StudentResponseBuilder
    implements Builder<StudentResponse, StudentResponseBuilder> {
  _$StudentResponse? _$v;

  bool? _active;
  bool? get active => _$this._active;
  set active(bool? active) => _$this._active = active;

  Date? _birthDate;
  Date? get birthDate => _$this._birthDate;
  set birthDate(Date? birthDate) => _$this._birthDate = birthDate;

  String? _classId;
  String? get classId => _$this._classId;
  set classId(String? classId) => _$this._classId = classId;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  StudentResponseDirectionEnum? _direction;
  StudentResponseDirectionEnum? get direction => _$this._direction;
  set direction(StudentResponseDirectionEnum? direction) =>
      _$this._direction = direction;

  StudentResponseEffectiveRiwayaEnum? _effectiveRiwaya;
  StudentResponseEffectiveRiwayaEnum? get effectiveRiwaya =>
      _$this._effectiveRiwaya;
  set effectiveRiwaya(StudentResponseEffectiveRiwayaEnum? effectiveRiwaya) =>
      _$this._effectiveRiwaya = effectiveRiwaya;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  StudentResponseGenderEnum? _gender;
  StudentResponseGenderEnum? get gender => _$this._gender;
  set gender(StudentResponseGenderEnum? gender) => _$this._gender = gender;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _lastName;
  String? get lastName => _$this._lastName;
  set lastName(String? lastName) => _$this._lastName = lastName;

  StudentResponseRiwayaEnum? _riwaya;
  StudentResponseRiwayaEnum? get riwaya => _$this._riwaya;
  set riwaya(StudentResponseRiwayaEnum? riwaya) => _$this._riwaya = riwaya;

  int? _targetFromIdx;
  int? get targetFromIdx => _$this._targetFromIdx;
  set targetFromIdx(int? targetFromIdx) =>
      _$this._targetFromIdx = targetFromIdx;

  int? _targetToIdx;
  int? get targetToIdx => _$this._targetToIdx;
  set targetToIdx(int? targetToIdx) => _$this._targetToIdx = targetToIdx;

  StudentResponseTrackingUnitEnum? _trackingUnit;
  StudentResponseTrackingUnitEnum? get trackingUnit => _$this._trackingUnit;
  set trackingUnit(StudentResponseTrackingUnitEnum? trackingUnit) =>
      _$this._trackingUnit = trackingUnit;

  StudentResponseBuilder() {
    StudentResponse._defaults(this);
  }

  StudentResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _active = $v.active;
      _birthDate = $v.birthDate;
      _classId = $v.classId;
      _createdAt = $v.createdAt;
      _direction = $v.direction;
      _effectiveRiwaya = $v.effectiveRiwaya;
      _firstName = $v.firstName;
      _gender = $v.gender;
      _id = $v.id;
      _lastName = $v.lastName;
      _riwaya = $v.riwaya;
      _targetFromIdx = $v.targetFromIdx;
      _targetToIdx = $v.targetToIdx;
      _trackingUnit = $v.trackingUnit;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StudentResponse other) {
    _$v = other as _$StudentResponse;
  }

  @override
  void update(void Function(StudentResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentResponse build() => _build();

  _$StudentResponse _build() {
    final _$result = _$v ??
        _$StudentResponse._(
          active: BuiltValueNullFieldError.checkNotNull(
              active, r'StudentResponse', 'active'),
          birthDate: birthDate,
          classId: classId,
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'StudentResponse', 'createdAt'),
          direction: BuiltValueNullFieldError.checkNotNull(
              direction, r'StudentResponse', 'direction'),
          effectiveRiwaya: BuiltValueNullFieldError.checkNotNull(
              effectiveRiwaya, r'StudentResponse', 'effectiveRiwaya'),
          firstName: BuiltValueNullFieldError.checkNotNull(
              firstName, r'StudentResponse', 'firstName'),
          gender: BuiltValueNullFieldError.checkNotNull(
              gender, r'StudentResponse', 'gender'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'StudentResponse', 'id'),
          lastName: BuiltValueNullFieldError.checkNotNull(
              lastName, r'StudentResponse', 'lastName'),
          riwaya: riwaya,
          targetFromIdx: targetFromIdx,
          targetToIdx: targetToIdx,
          trackingUnit: BuiltValueNullFieldError.checkNotNull(
              trackingUnit, r'StudentResponse', 'trackingUnit'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
