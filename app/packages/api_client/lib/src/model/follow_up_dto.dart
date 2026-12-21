//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'follow_up_dto.g.dart';

/// FollowUpDto
///
/// Properties:
/// * [classId] 
/// * [className] 
/// * [firstName] 
/// * [lastName] 
/// * [reason] 
/// * [studentId] 
@BuiltValue()
abstract class FollowUpDto implements Built<FollowUpDto, FollowUpDtoBuilder> {
  @BuiltValueField(wireName: r'classId')
  String get classId;

  @BuiltValueField(wireName: r'className')
  String get className;

  @BuiltValueField(wireName: r'firstName')
  String get firstName;

  @BuiltValueField(wireName: r'lastName')
  String get lastName;

  @BuiltValueField(wireName: r'reason')
  FollowUpDtoReasonEnum get reason;
  // enum reasonEnum {  ABSENT_TWICE,  WEAK_REVISION,  NO_NEW_MEMORIZATION,  };

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  FollowUpDto._();

  factory FollowUpDto([void updates(FollowUpDtoBuilder b)]) = _$FollowUpDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FollowUpDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FollowUpDto> get serializer => _$FollowUpDtoSerializer();
}

class _$FollowUpDtoSerializer implements PrimitiveSerializer<FollowUpDto> {
  @override
  final Iterable<Type> types = const [FollowUpDto, _$FollowUpDto];

  @override
  final String wireName = r'FollowUpDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FollowUpDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'classId';
    yield serializers.serialize(
      object.classId,
      specifiedType: const FullType(String),
    );
    yield r'className';
    yield serializers.serialize(
      object.className,
      specifiedType: const FullType(String),
    );
    yield r'firstName';
    yield serializers.serialize(
      object.firstName,
      specifiedType: const FullType(String),
    );
    yield r'lastName';
    yield serializers.serialize(
      object.lastName,
      specifiedType: const FullType(String),
    );
    yield r'reason';
    yield serializers.serialize(
      object.reason,
      specifiedType: const FullType(FollowUpDtoReasonEnum),
    );
    yield r'studentId';
    yield serializers.serialize(
      object.studentId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    FollowUpDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FollowUpDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'classId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.classId = valueDes;
          break;
        case r'className':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.className = valueDes;
          break;
        case r'firstName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.firstName = valueDes;
          break;
        case r'lastName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.lastName = valueDes;
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FollowUpDtoReasonEnum),
          ) as FollowUpDtoReasonEnum;
          result.reason = valueDes;
          break;
        case r'studentId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.studentId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FollowUpDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FollowUpDtoBuilder();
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

class FollowUpDtoReasonEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ABSENT_TWICE')
  static const FollowUpDtoReasonEnum ABSENT_TWICE = _$followUpDtoReasonEnum_ABSENT_TWICE;
  @BuiltValueEnumConst(wireName: r'WEAK_REVISION')
  static const FollowUpDtoReasonEnum WEAK_REVISION = _$followUpDtoReasonEnum_WEAK_REVISION;
  @BuiltValueEnumConst(wireName: r'NO_NEW_MEMORIZATION')
  static const FollowUpDtoReasonEnum NO_NEW_MEMORIZATION = _$followUpDtoReasonEnum_NO_NEW_MEMORIZATION;

  static Serializer<FollowUpDtoReasonEnum> get serializer => _$followUpDtoReasonEnumSerializer;

  const FollowUpDtoReasonEnum._(String name): super(name);

  static BuiltSet<FollowUpDtoReasonEnum> get values => _$followUpDtoReasonEnumValues;
  static FollowUpDtoReasonEnum valueOf(String name) => _$followUpDtoReasonEnumValueOf(name);
}

