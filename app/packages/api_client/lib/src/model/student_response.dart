//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'student_response.g.dart';

/// StudentResponse
///
/// Properties:
/// * [active] 
/// * [birthDate] 
/// * [classId] 
/// * [createdAt] 
/// * [direction] 
/// * [effectiveRiwaya] 
/// * [firstName] 
/// * [gender] 
/// * [id] 
/// * [lastName] 
/// * [riwaya] 
/// * [targetFromIdx] 
/// * [targetToIdx] 
/// * [trackingUnit] 
@BuiltValue()
abstract class StudentResponse implements Built<StudentResponse, StudentResponseBuilder> {
  @BuiltValueField(wireName: r'active')
  bool get active;

  @BuiltValueField(wireName: r'birthDate')
  Date? get birthDate;

  @BuiltValueField(wireName: r'classId')
  String? get classId;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'direction')
  StudentResponseDirectionEnum get direction;
  // enum directionEnum {  BACKWARD,  FORWARD,  };

  @BuiltValueField(wireName: r'effectiveRiwaya')
  StudentResponseEffectiveRiwayaEnum get effectiveRiwaya;
  // enum effectiveRiwayaEnum {  WARSH,  HAFS,  };

  @BuiltValueField(wireName: r'firstName')
  String get firstName;

  @BuiltValueField(wireName: r'gender')
  StudentResponseGenderEnum get gender;
  // enum genderEnum {  MALE,  FEMALE,  };

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'lastName')
  String get lastName;

  @BuiltValueField(wireName: r'riwaya')
  StudentResponseRiwayaEnum? get riwaya;
  // enum riwayaEnum {  WARSH,  HAFS,  };

  @BuiltValueField(wireName: r'targetFromIdx')
  int? get targetFromIdx;

  @BuiltValueField(wireName: r'targetToIdx')
  int? get targetToIdx;

  @BuiltValueField(wireName: r'trackingUnit')
  StudentResponseTrackingUnitEnum get trackingUnit;
  // enum trackingUnitEnum {  SURAH,  JUZ,  HIZB,  SMALL,  CUSTOM,  };

  StudentResponse._();

  factory StudentResponse([void updates(StudentResponseBuilder b)]) = _$StudentResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentResponse> get serializer => _$StudentResponseSerializer();
}

class _$StudentResponseSerializer implements PrimitiveSerializer<StudentResponse> {
  @override
  final Iterable<Type> types = const [StudentResponse, _$StudentResponse];

  @override
  final String wireName = r'StudentResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'active';
    yield serializers.serialize(
      object.active,
      specifiedType: const FullType(bool),
    );
    if (object.birthDate != null) {
      yield r'birthDate';
      yield serializers.serialize(
        object.birthDate,
        specifiedType: const FullType.nullable(Date),
      );
    }
    if (object.classId != null) {
      yield r'classId';
      yield serializers.serialize(
        object.classId,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'direction';
    yield serializers.serialize(
      object.direction,
      specifiedType: const FullType(StudentResponseDirectionEnum),
    );
    yield r'effectiveRiwaya';
    yield serializers.serialize(
      object.effectiveRiwaya,
      specifiedType: const FullType(StudentResponseEffectiveRiwayaEnum),
    );
    yield r'firstName';
    yield serializers.serialize(
      object.firstName,
      specifiedType: const FullType(String),
    );
    yield r'gender';
    yield serializers.serialize(
      object.gender,
      specifiedType: const FullType(StudentResponseGenderEnum),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'lastName';
    yield serializers.serialize(
      object.lastName,
      specifiedType: const FullType(String),
    );
    if (object.riwaya != null) {
      yield r'riwaya';
      yield serializers.serialize(
        object.riwaya,
        specifiedType: const FullType.nullable(StudentResponseRiwayaEnum),
      );
    }
    if (object.targetFromIdx != null) {
      yield r'targetFromIdx';
      yield serializers.serialize(
        object.targetFromIdx,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.targetToIdx != null) {
      yield r'targetToIdx';
      yield serializers.serialize(
        object.targetToIdx,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'trackingUnit';
    yield serializers.serialize(
      object.trackingUnit,
      specifiedType: const FullType(StudentResponseTrackingUnitEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StudentResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StudentResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'active':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.active = valueDes;
          break;
        case r'birthDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.birthDate = valueDes;
          break;
        case r'classId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.classId = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'direction':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(StudentResponseDirectionEnum),
          ) as StudentResponseDirectionEnum;
          result.direction = valueDes;
          break;
        case r'effectiveRiwaya':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(StudentResponseEffectiveRiwayaEnum),
          ) as StudentResponseEffectiveRiwayaEnum;
          result.effectiveRiwaya = valueDes;
          break;
        case r'firstName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.firstName = valueDes;
          break;
        case r'gender':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(StudentResponseGenderEnum),
          ) as StudentResponseGenderEnum;
          result.gender = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'lastName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.lastName = valueDes;
          break;
        case r'riwaya':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(StudentResponseRiwayaEnum),
          ) as StudentResponseRiwayaEnum?;
          if (valueDes == null) continue;
          result.riwaya = valueDes;
          break;
        case r'targetFromIdx':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.targetFromIdx = valueDes;
          break;
        case r'targetToIdx':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.targetToIdx = valueDes;
          break;
        case r'trackingUnit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(StudentResponseTrackingUnitEnum),
          ) as StudentResponseTrackingUnitEnum;
          result.trackingUnit = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StudentResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentResponseBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

class StudentResponseDirectionEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'BACKWARD')
  static const StudentResponseDirectionEnum BACKWARD = _$studentResponseDirectionEnum_BACKWARD;
  @BuiltValueEnumConst(wireName: r'FORWARD')
  static const StudentResponseDirectionEnum FORWARD = _$studentResponseDirectionEnum_FORWARD;

  static Serializer<StudentResponseDirectionEnum> get serializer => _$studentResponseDirectionEnumSerializer;

  const StudentResponseDirectionEnum._(String name): super(name);

  static BuiltSet<StudentResponseDirectionEnum> get values => _$studentResponseDirectionEnumValues;
  static StudentResponseDirectionEnum valueOf(String name) => _$studentResponseDirectionEnumValueOf(name);
}

class StudentResponseEffectiveRiwayaEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'WARSH')
  static const StudentResponseEffectiveRiwayaEnum WARSH = _$studentResponseEffectiveRiwayaEnum_WARSH;
  @BuiltValueEnumConst(wireName: r'HAFS')
  static const StudentResponseEffectiveRiwayaEnum HAFS = _$studentResponseEffectiveRiwayaEnum_HAFS;

  static Serializer<StudentResponseEffectiveRiwayaEnum> get serializer => _$studentResponseEffectiveRiwayaEnumSerializer;

  const StudentResponseEffectiveRiwayaEnum._(String name): super(name);

  static BuiltSet<StudentResponseEffectiveRiwayaEnum> get values => _$studentResponseEffectiveRiwayaEnumValues;
  static StudentResponseEffectiveRiwayaEnum valueOf(String name) => _$studentResponseEffectiveRiwayaEnumValueOf(name);
}

class StudentResponseGenderEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'MALE')
  static const StudentResponseGenderEnum MALE = _$studentResponseGenderEnum_MALE;
  @BuiltValueEnumConst(wireName: r'FEMALE')
  static const StudentResponseGenderEnum FEMALE = _$studentResponseGenderEnum_FEMALE;

  static Serializer<StudentResponseGenderEnum> get serializer => _$studentResponseGenderEnumSerializer;

  const StudentResponseGenderEnum._(String name): super(name);

  static BuiltSet<StudentResponseGenderEnum> get values => _$studentResponseGenderEnumValues;
  static StudentResponseGenderEnum valueOf(String name) => _$studentResponseGenderEnumValueOf(name);
}

class StudentResponseRiwayaEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'WARSH')
  static const StudentResponseRiwayaEnum WARSH = _$studentResponseRiwayaEnum_WARSH;
  @BuiltValueEnumConst(wireName: r'HAFS')
  static const StudentResponseRiwayaEnum HAFS = _$studentResponseRiwayaEnum_HAFS;

  static Serializer<StudentResponseRiwayaEnum> get serializer => _$studentResponseRiwayaEnumSerializer;

  const StudentResponseRiwayaEnum._(String name): super(name);

  static BuiltSet<StudentResponseRiwayaEnum> get values => _$studentResponseRiwayaEnumValues;
  static StudentResponseRiwayaEnum valueOf(String name) => _$studentResponseRiwayaEnumValueOf(name);
}

class StudentResponseTrackingUnitEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'SURAH')
  static const StudentResponseTrackingUnitEnum SURAH = _$studentResponseTrackingUnitEnum_SURAH;
  @BuiltValueEnumConst(wireName: r'JUZ')
  static const StudentResponseTrackingUnitEnum JUZ = _$studentResponseTrackingUnitEnum_JUZ;
  @BuiltValueEnumConst(wireName: r'HIZB')
  static const StudentResponseTrackingUnitEnum HIZB = _$studentResponseTrackingUnitEnum_HIZB;
  @BuiltValueEnumConst(wireName: r'SMALL')
  static const StudentResponseTrackingUnitEnum SMALL = _$studentResponseTrackingUnitEnum_SMALL;
  @BuiltValueEnumConst(wireName: r'CUSTOM')
  static const StudentResponseTrackingUnitEnum CUSTOM = _$studentResponseTrackingUnitEnum_CUSTOM;

  static Serializer<StudentResponseTrackingUnitEnum> get serializer => _$studentResponseTrackingUnitEnumSerializer;

  const StudentResponseTrackingUnitEnum._(String name): super(name);

  static BuiltSet<StudentResponseTrackingUnitEnum> get values => _$studentResponseTrackingUnitEnumValues;
  static StudentResponseTrackingUnitEnum valueOf(String name) => _$studentResponseTrackingUnitEnumValueOf(name);
}

