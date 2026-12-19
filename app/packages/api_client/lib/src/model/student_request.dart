//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'student_request.g.dart';

/// StudentRequest
///
/// Properties:
/// * [birthDate] 
/// * [classId] 
/// * [direction] 
/// * [firstName] 
/// * [gender] 
/// * [lastName] 
/// * [riwaya] 
/// * [targetFromIdx] 
/// * [targetToIdx] 
/// * [trackingUnit] 
@BuiltValue()
abstract class StudentRequest implements Built<StudentRequest, StudentRequestBuilder> {
  @BuiltValueField(wireName: r'birthDate')
  String? get birthDate;

  @BuiltValueField(wireName: r'classId')
  String? get classId;

  @BuiltValueField(wireName: r'direction')
  StudentRequestDirectionEnum? get direction;
  // enum directionEnum {  BACKWARD,  FORWARD,  };

  @BuiltValueField(wireName: r'firstName')
  String get firstName;

  @BuiltValueField(wireName: r'gender')
  StudentRequestGenderEnum get gender;
  // enum genderEnum {  MALE,  FEMALE,  };

  @BuiltValueField(wireName: r'lastName')
  String get lastName;

  @BuiltValueField(wireName: r'riwaya')
  StudentRequestRiwayaEnum? get riwaya;
  // enum riwayaEnum {  WARSH,  HAFS,  };

  @BuiltValueField(wireName: r'targetFromIdx')
  int? get targetFromIdx;

  @BuiltValueField(wireName: r'targetToIdx')
  int? get targetToIdx;

  @BuiltValueField(wireName: r'trackingUnit')
  StudentRequestTrackingUnitEnum? get trackingUnit;
  // enum trackingUnitEnum {  SURAH,  JUZ,  HIZB,  SMALL,  CUSTOM,  };

  StudentRequest._();

  factory StudentRequest([void updates(StudentRequestBuilder b)]) = _$StudentRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentRequest> get serializer => _$StudentRequestSerializer();
}

class _$StudentRequestSerializer implements PrimitiveSerializer<StudentRequest> {
  @override
  final Iterable<Type> types = const [StudentRequest, _$StudentRequest];

  @override
  final String wireName = r'StudentRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.birthDate != null) {
      yield r'birthDate';
      yield serializers.serialize(
        object.birthDate,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.classId != null) {
      yield r'classId';
      yield serializers.serialize(
        object.classId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.direction != null) {
      yield r'direction';
      yield serializers.serialize(
        object.direction,
        specifiedType: const FullType.nullable(StudentRequestDirectionEnum),
      );
    }
    yield r'firstName';
    yield serializers.serialize(
      object.firstName,
      specifiedType: const FullType(String),
    );
    yield r'gender';
    yield serializers.serialize(
      object.gender,
      specifiedType: const FullType(StudentRequestGenderEnum),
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
        specifiedType: const FullType.nullable(StudentRequestRiwayaEnum),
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
    if (object.trackingUnit != null) {
      yield r'trackingUnit';
      yield serializers.serialize(
        object.trackingUnit,
        specifiedType: const FullType.nullable(StudentRequestTrackingUnitEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    StudentRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StudentRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'birthDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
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
        case r'direction':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(StudentRequestDirectionEnum),
          ) as StudentRequestDirectionEnum?;
          if (valueDes == null) continue;
          result.direction = valueDes;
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
            specifiedType: const FullType(StudentRequestGenderEnum),
          ) as StudentRequestGenderEnum;
          result.gender = valueDes;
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
            specifiedType: const FullType.nullable(StudentRequestRiwayaEnum),
          ) as StudentRequestRiwayaEnum?;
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
            specifiedType: const FullType.nullable(StudentRequestTrackingUnitEnum),
          ) as StudentRequestTrackingUnitEnum?;
          if (valueDes == null) continue;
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
  StudentRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentRequestBuilder();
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

class StudentRequestDirectionEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'BACKWARD')
  static const StudentRequestDirectionEnum BACKWARD = _$studentRequestDirectionEnum_BACKWARD;
  @BuiltValueEnumConst(wireName: r'FORWARD')
  static const StudentRequestDirectionEnum FORWARD = _$studentRequestDirectionEnum_FORWARD;

  static Serializer<StudentRequestDirectionEnum> get serializer => _$studentRequestDirectionEnumSerializer;

  const StudentRequestDirectionEnum._(String name): super(name);

  static BuiltSet<StudentRequestDirectionEnum> get values => _$studentRequestDirectionEnumValues;
  static StudentRequestDirectionEnum valueOf(String name) => _$studentRequestDirectionEnumValueOf(name);
}

class StudentRequestGenderEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'MALE')
  static const StudentRequestGenderEnum MALE = _$studentRequestGenderEnum_MALE;
  @BuiltValueEnumConst(wireName: r'FEMALE')
  static const StudentRequestGenderEnum FEMALE = _$studentRequestGenderEnum_FEMALE;

  static Serializer<StudentRequestGenderEnum> get serializer => _$studentRequestGenderEnumSerializer;

  const StudentRequestGenderEnum._(String name): super(name);

  static BuiltSet<StudentRequestGenderEnum> get values => _$studentRequestGenderEnumValues;
  static StudentRequestGenderEnum valueOf(String name) => _$studentRequestGenderEnumValueOf(name);
}

class StudentRequestRiwayaEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'WARSH')
  static const StudentRequestRiwayaEnum WARSH = _$studentRequestRiwayaEnum_WARSH;
  @BuiltValueEnumConst(wireName: r'HAFS')
  static const StudentRequestRiwayaEnum HAFS = _$studentRequestRiwayaEnum_HAFS;

  static Serializer<StudentRequestRiwayaEnum> get serializer => _$studentRequestRiwayaEnumSerializer;

  const StudentRequestRiwayaEnum._(String name): super(name);

  static BuiltSet<StudentRequestRiwayaEnum> get values => _$studentRequestRiwayaEnumValues;
  static StudentRequestRiwayaEnum valueOf(String name) => _$studentRequestRiwayaEnumValueOf(name);
}

class StudentRequestTrackingUnitEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'SURAH')
  static const StudentRequestTrackingUnitEnum SURAH = _$studentRequestTrackingUnitEnum_SURAH;
  @BuiltValueEnumConst(wireName: r'JUZ')
  static const StudentRequestTrackingUnitEnum JUZ = _$studentRequestTrackingUnitEnum_JUZ;
  @BuiltValueEnumConst(wireName: r'HIZB')
  static const StudentRequestTrackingUnitEnum HIZB = _$studentRequestTrackingUnitEnum_HIZB;
  @BuiltValueEnumConst(wireName: r'SMALL')
  static const StudentRequestTrackingUnitEnum SMALL = _$studentRequestTrackingUnitEnum_SMALL;
  @BuiltValueEnumConst(wireName: r'CUSTOM')
  static const StudentRequestTrackingUnitEnum CUSTOM = _$studentRequestTrackingUnitEnum_CUSTOM;

  static Serializer<StudentRequestTrackingUnitEnum> get serializer => _$studentRequestTrackingUnitEnumSerializer;

  const StudentRequestTrackingUnitEnum._(String name): super(name);

  static BuiltSet<StudentRequestTrackingUnitEnum> get values => _$studentRequestTrackingUnitEnumValues;
  static StudentRequestTrackingUnitEnum valueOf(String name) => _$studentRequestTrackingUnitEnumValueOf(name);
}

