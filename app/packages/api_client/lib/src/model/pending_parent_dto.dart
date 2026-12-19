//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'pending_parent_dto.g.dart';

/// PendingParentDto
///
/// Properties:
/// * [email] 
/// * [expiresAt] 
/// * [invitationId] 
/// * [relation] 
@BuiltValue()
abstract class PendingParentDto implements Built<PendingParentDto, PendingParentDtoBuilder> {
  @BuiltValueField(wireName: r'email')
  String get email;

  @BuiltValueField(wireName: r'expiresAt')
  DateTime get expiresAt;

  @BuiltValueField(wireName: r'invitationId')
  String get invitationId;

  @BuiltValueField(wireName: r'relation')
  PendingParentDtoRelationEnum get relation;
  // enum relationEnum {  FATHER,  MOTHER,  GUARDIAN,  };

  PendingParentDto._();

  factory PendingParentDto([void updates(PendingParentDtoBuilder b)]) = _$PendingParentDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PendingParentDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PendingParentDto> get serializer => _$PendingParentDtoSerializer();
}

class _$PendingParentDtoSerializer implements PrimitiveSerializer<PendingParentDto> {
  @override
  final Iterable<Type> types = const [PendingParentDto, _$PendingParentDto];

  @override
  final String wireName = r'PendingParentDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PendingParentDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'email';
    yield serializers.serialize(
      object.email,
      specifiedType: const FullType(String),
    );
    yield r'expiresAt';
    yield serializers.serialize(
      object.expiresAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'invitationId';
    yield serializers.serialize(
      object.invitationId,
      specifiedType: const FullType(String),
    );
    yield r'relation';
    yield serializers.serialize(
      object.relation,
      specifiedType: const FullType(PendingParentDtoRelationEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PendingParentDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PendingParentDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.email = valueDes;
          break;
        case r'expiresAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.expiresAt = valueDes;
          break;
        case r'invitationId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.invitationId = valueDes;
          break;
        case r'relation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PendingParentDtoRelationEnum),
          ) as PendingParentDtoRelationEnum;
          result.relation = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PendingParentDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PendingParentDtoBuilder();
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

class PendingParentDtoRelationEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'FATHER')
  static const PendingParentDtoRelationEnum FATHER = _$pendingParentDtoRelationEnum_FATHER;
  @BuiltValueEnumConst(wireName: r'MOTHER')
  static const PendingParentDtoRelationEnum MOTHER = _$pendingParentDtoRelationEnum_MOTHER;
  @BuiltValueEnumConst(wireName: r'GUARDIAN')
  static const PendingParentDtoRelationEnum GUARDIAN = _$pendingParentDtoRelationEnum_GUARDIAN;

  static Serializer<PendingParentDtoRelationEnum> get serializer => _$pendingParentDtoRelationEnumSerializer;

  const PendingParentDtoRelationEnum._(String name): super(name);

  static BuiltSet<PendingParentDtoRelationEnum> get values => _$pendingParentDtoRelationEnumValues;
  static PendingParentDtoRelationEnum valueOf(String name) => _$pendingParentDtoRelationEnumValueOf(name);
}

