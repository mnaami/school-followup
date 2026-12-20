//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'linked_parent_dto.g.dart';

/// LinkedParentDto
///
/// Properties:
/// * [displayName] 
/// * [email] 
/// * [relation] 
/// * [userId] 
@BuiltValue()
abstract class LinkedParentDto implements Built<LinkedParentDto, LinkedParentDtoBuilder> {
  @BuiltValueField(wireName: r'displayName')
  String get displayName;

  @BuiltValueField(wireName: r'email')
  String get email;

  @BuiltValueField(wireName: r'relation')
  LinkedParentDtoRelationEnum get relation;
  // enum relationEnum {  FATHER,  MOTHER,  GUARDIAN,  };

  @BuiltValueField(wireName: r'userId')
  String get userId;

  LinkedParentDto._();

  factory LinkedParentDto([void updates(LinkedParentDtoBuilder b)]) = _$LinkedParentDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LinkedParentDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LinkedParentDto> get serializer => _$LinkedParentDtoSerializer();
}

class _$LinkedParentDtoSerializer implements PrimitiveSerializer<LinkedParentDto> {
  @override
  final Iterable<Type> types = const [LinkedParentDto, _$LinkedParentDto];

  @override
  final String wireName = r'LinkedParentDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LinkedParentDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'displayName';
    yield serializers.serialize(
      object.displayName,
      specifiedType: const FullType(String),
    );
    yield r'email';
    yield serializers.serialize(
      object.email,
      specifiedType: const FullType(String),
    );
    yield r'relation';
    yield serializers.serialize(
      object.relation,
      specifiedType: const FullType(LinkedParentDtoRelationEnum),
    );
    yield r'userId';
    yield serializers.serialize(
      object.userId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    LinkedParentDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LinkedParentDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'displayName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.displayName = valueDes;
          break;
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.email = valueDes;
          break;
        case r'relation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LinkedParentDtoRelationEnum),
          ) as LinkedParentDtoRelationEnum;
          result.relation = valueDes;
          break;
        case r'userId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.userId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  LinkedParentDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LinkedParentDtoBuilder();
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

class LinkedParentDtoRelationEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'FATHER')
  static const LinkedParentDtoRelationEnum FATHER = _$linkedParentDtoRelationEnum_FATHER;
  @BuiltValueEnumConst(wireName: r'MOTHER')
  static const LinkedParentDtoRelationEnum MOTHER = _$linkedParentDtoRelationEnum_MOTHER;
  @BuiltValueEnumConst(wireName: r'GUARDIAN')
  static const LinkedParentDtoRelationEnum GUARDIAN = _$linkedParentDtoRelationEnum_GUARDIAN;

  static Serializer<LinkedParentDtoRelationEnum> get serializer => _$linkedParentDtoRelationEnumSerializer;

  const LinkedParentDtoRelationEnum._(String name): super(name);

  static BuiltSet<LinkedParentDtoRelationEnum> get values => _$linkedParentDtoRelationEnumValues;
  static LinkedParentDtoRelationEnum valueOf(String name) => _$linkedParentDtoRelationEnumValueOf(name);
}

