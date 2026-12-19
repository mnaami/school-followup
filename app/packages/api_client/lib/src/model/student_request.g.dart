// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StudentRequestDirectionEnum _$studentRequestDirectionEnum_BACKWARD =
    const StudentRequestDirectionEnum._('BACKWARD');
const StudentRequestDirectionEnum _$studentRequestDirectionEnum_FORWARD =
    const StudentRequestDirectionEnum._('FORWARD');

StudentRequestDirectionEnum _$studentRequestDirectionEnumValueOf(String name) {
  switch (name) {
    case 'BACKWARD':
      return _$studentRequestDirectionEnum_BACKWARD;
    case 'FORWARD':
      return _$studentRequestDirectionEnum_FORWARD;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentRequestDirectionEnum>
    _$studentRequestDirectionEnumValues =
    BuiltSet<StudentRequestDirectionEnum>(const <StudentRequestDirectionEnum>[
  _$studentRequestDirectionEnum_BACKWARD,
  _$studentRequestDirectionEnum_FORWARD,
]);

const StudentRequestGenderEnum _$studentRequestGenderEnum_MALE =
    const StudentRequestGenderEnum._('MALE');
const StudentRequestGenderEnum _$studentRequestGenderEnum_FEMALE =
    const StudentRequestGenderEnum._('FEMALE');

StudentRequestGenderEnum _$studentRequestGenderEnumValueOf(String name) {
  switch (name) {
    case 'MALE':
      return _$studentRequestGenderEnum_MALE;
    case 'FEMALE':
      return _$studentRequestGenderEnum_FEMALE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentRequestGenderEnum> _$studentRequestGenderEnumValues =
    BuiltSet<StudentRequestGenderEnum>(const <StudentRequestGenderEnum>[
  _$studentRequestGenderEnum_MALE,
  _$studentRequestGenderEnum_FEMALE,
]);

const StudentRequestRiwayaEnum _$studentRequestRiwayaEnum_WARSH =
    const StudentRequestRiwayaEnum._('WARSH');
const StudentRequestRiwayaEnum _$studentRequestRiwayaEnum_HAFS =
    const StudentRequestRiwayaEnum._('HAFS');

StudentRequestRiwayaEnum _$studentRequestRiwayaEnumValueOf(String name) {
  switch (name) {
    case 'WARSH':
      return _$studentRequestRiwayaEnum_WARSH;
    case 'HAFS':
      return _$studentRequestRiwayaEnum_HAFS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentRequestRiwayaEnum> _$studentRequestRiwayaEnumValues =
    BuiltSet<StudentRequestRiwayaEnum>(const <StudentRequestRiwayaEnum>[
  _$studentRequestRiwayaEnum_WARSH,
  _$studentRequestRiwayaEnum_HAFS,
]);

const StudentRequestTrackingUnitEnum _$studentRequestTrackingUnitEnum_SURAH =
    const StudentRequestTrackingUnitEnum._('SURAH');
const StudentRequestTrackingUnitEnum _$studentRequestTrackingUnitEnum_JUZ =
    const StudentRequestTrackingUnitEnum._('JUZ');
const StudentRequestTrackingUnitEnum _$studentRequestTrackingUnitEnum_HIZB =
    const StudentRequestTrackingUnitEnum._('HIZB');
const StudentRequestTrackingUnitEnum _$studentRequestTrackingUnitEnum_SMALL =
    const StudentRequestTrackingUnitEnum._('SMALL');
const StudentRequestTrackingUnitEnum _$studentRequestTrackingUnitEnum_CUSTOM =
    const StudentRequestTrackingUnitEnum._('CUSTOM');

StudentRequestTrackingUnitEnum _$studentRequestTrackingUnitEnumValueOf(
    String name) {
  switch (name) {
    case 'SURAH':
      return _$studentRequestTrackingUnitEnum_SURAH;
    case 'JUZ':
      return _$studentRequestTrackingUnitEnum_JUZ;
    case 'HIZB':
      return _$studentRequestTrackingUnitEnum_HIZB;
    case 'SMALL':
      return _$studentRequestTrackingUnitEnum_SMALL;
    case 'CUSTOM':
      return _$studentRequestTrackingUnitEnum_CUSTOM;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StudentRequestTrackingUnitEnum>
    _$studentRequestTrackingUnitEnumValues = BuiltSet<
        StudentRequestTrackingUnitEnum>(const <StudentRequestTrackingUnitEnum>[
  _$studentRequestTrackingUnitEnum_SURAH,
  _$studentRequestTrackingUnitEnum_JUZ,
  _$studentRequestTrackingUnitEnum_HIZB,
  _$studentRequestTrackingUnitEnum_SMALL,
  _$studentRequestTrackingUnitEnum_CUSTOM,
]);

Serializer<StudentRequestDirectionEnum>
    _$studentRequestDirectionEnumSerializer =
    _$StudentRequestDirectionEnumSerializer();
Serializer<StudentRequestGenderEnum> _$studentRequestGenderEnumSerializer =
    _$StudentRequestGenderEnumSerializer();
Serializer<StudentRequestRiwayaEnum> _$studentRequestRiwayaEnumSerializer =
    _$StudentRequestRiwayaEnumSerializer();
Serializer<StudentRequestTrackingUnitEnum>
    _$studentRequestTrackingUnitEnumSerializer =
    _$StudentRequestTrackingUnitEnumSerializer();

class _$StudentRequestDirectionEnumSerializer
    implements PrimitiveSerializer<StudentRequestDirectionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'BACKWARD': 'BACKWARD',
    'FORWARD': 'FORWARD',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'BACKWARD': 'BACKWARD',
    'FORWARD': 'FORWARD',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentRequestDirectionEnum];
  @override
  final String wireName = 'StudentRequestDirectionEnum';

  @override
  Object serialize(Serializers serializers, StudentRequestDirectionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StudentRequestDirectionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StudentRequestDirectionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$StudentRequestGenderEnumSerializer
    implements PrimitiveSerializer<StudentRequestGenderEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'MALE': 'MALE',
    'FEMALE': 'FEMALE',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentRequestGenderEnum];
  @override
  final String wireName = 'StudentRequestGenderEnum';

  @override
  Object serialize(Serializers serializers, StudentRequestGenderEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StudentRequestGenderEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StudentRequestGenderEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$StudentRequestRiwayaEnumSerializer
    implements PrimitiveSerializer<StudentRequestRiwayaEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };

  @override
  final Iterable<Type> types = const <Type>[StudentRequestRiwayaEnum];
  @override
  final String wireName = 'StudentRequestRiwayaEnum';

  @override
  Object serialize(Serializers serializers, StudentRequestRiwayaEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StudentRequestRiwayaEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StudentRequestRiwayaEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$StudentRequestTrackingUnitEnumSerializer
    implements PrimitiveSerializer<StudentRequestTrackingUnitEnum> {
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
  final Iterable<Type> types = const <Type>[StudentRequestTrackingUnitEnum];
  @override
  final String wireName = 'StudentRequestTrackingUnitEnum';

  @override
  Object serialize(
          Serializers serializers, StudentRequestTrackingUnitEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StudentRequestTrackingUnitEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StudentRequestTrackingUnitEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$StudentRequest extends StudentRequest {
  @override
  final String? birthDate;
  @override
  final String? classId;
  @override
  final StudentRequestDirectionEnum? direction;
  @override
  final String firstName;
  @override
  final StudentRequestGenderEnum gender;
  @override
  final String lastName;
  @override
  final StudentRequestRiwayaEnum? riwaya;
  @override
  final int? targetFromIdx;
  @override
  final int? targetToIdx;
  @override
  final StudentRequestTrackingUnitEnum? trackingUnit;

  factory _$StudentRequest([void Function(StudentRequestBuilder)? updates]) =>
      (StudentRequestBuilder()..update(updates))._build();

  _$StudentRequest._(
      {this.birthDate,
      this.classId,
      this.direction,
      required this.firstName,
      required this.gender,
      required this.lastName,
      this.riwaya,
      this.targetFromIdx,
      this.targetToIdx,
      this.trackingUnit})
      : super._();
  @override
  StudentRequest rebuild(void Function(StudentRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StudentRequestBuilder toBuilder() => StudentRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentRequest &&
        birthDate == other.birthDate &&
        classId == other.classId &&
        direction == other.direction &&
        firstName == other.firstName &&
        gender == other.gender &&
        lastName == other.lastName &&
        riwaya == other.riwaya &&
        targetFromIdx == other.targetFromIdx &&
        targetToIdx == other.targetToIdx &&
        trackingUnit == other.trackingUnit;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, birthDate.hashCode);
    _$hash = $jc(_$hash, classId.hashCode);
    _$hash = $jc(_$hash, direction.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, gender.hashCode);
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
    return (newBuiltValueToStringHelper(r'StudentRequest')
          ..add('birthDate', birthDate)
          ..add('classId', classId)
          ..add('direction', direction)
          ..add('firstName', firstName)
          ..add('gender', gender)
          ..add('lastName', lastName)
          ..add('riwaya', riwaya)
          ..add('targetFromIdx', targetFromIdx)
          ..add('targetToIdx', targetToIdx)
          ..add('trackingUnit', trackingUnit))
        .toString();
  }
}

class StudentRequestBuilder
    implements Builder<StudentRequest, StudentRequestBuilder> {
  _$StudentRequest? _$v;

  String? _birthDate;
  String? get birthDate => _$this._birthDate;
  set birthDate(String? birthDate) => _$this._birthDate = birthDate;

  String? _classId;
  String? get classId => _$this._classId;
  set classId(String? classId) => _$this._classId = classId;

  StudentRequestDirectionEnum? _direction;
  StudentRequestDirectionEnum? get direction => _$this._direction;
  set direction(StudentRequestDirectionEnum? direction) =>
      _$this._direction = direction;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  StudentRequestGenderEnum? _gender;
  StudentRequestGenderEnum? get gender => _$this._gender;
  set gender(StudentRequestGenderEnum? gender) => _$this._gender = gender;

  String? _lastName;
  String? get lastName => _$this._lastName;
  set lastName(String? lastName) => _$this._lastName = lastName;

  StudentRequestRiwayaEnum? _riwaya;
  StudentRequestRiwayaEnum? get riwaya => _$this._riwaya;
  set riwaya(StudentRequestRiwayaEnum? riwaya) => _$this._riwaya = riwaya;

  int? _targetFromIdx;
  int? get targetFromIdx => _$this._targetFromIdx;
  set targetFromIdx(int? targetFromIdx) =>
      _$this._targetFromIdx = targetFromIdx;

  int? _targetToIdx;
  int? get targetToIdx => _$this._targetToIdx;
  set targetToIdx(int? targetToIdx) => _$this._targetToIdx = targetToIdx;

  StudentRequestTrackingUnitEnum? _trackingUnit;
  StudentRequestTrackingUnitEnum? get trackingUnit => _$this._trackingUnit;
  set trackingUnit(StudentRequestTrackingUnitEnum? trackingUnit) =>
      _$this._trackingUnit = trackingUnit;

  StudentRequestBuilder() {
    StudentRequest._defaults(this);
  }

  StudentRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _birthDate = $v.birthDate;
      _classId = $v.classId;
      _direction = $v.direction;
      _firstName = $v.firstName;
      _gender = $v.gender;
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
  void replace(StudentRequest other) {
    _$v = other as _$StudentRequest;
  }

  @override
  void update(void Function(StudentRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentRequest build() => _build();

  _$StudentRequest _build() {
    final _$result = _$v ??
        _$StudentRequest._(
          birthDate: birthDate,
          classId: classId,
          direction: direction,
          firstName: BuiltValueNullFieldError.checkNotNull(
              firstName, r'StudentRequest', 'firstName'),
          gender: BuiltValueNullFieldError.checkNotNull(
              gender, r'StudentRequest', 'gender'),
          lastName: BuiltValueNullFieldError.checkNotNull(
              lastName, r'StudentRequest', 'lastName'),
          riwaya: riwaya,
          targetFromIdx: targetFromIdx,
          targetToIdx: targetToIdx,
          trackingUnit: trackingUnit,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
