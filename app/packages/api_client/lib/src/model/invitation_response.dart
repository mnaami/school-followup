//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'invitation_response.g.dart';

/// InvitationResponse
///
/// Properties:
/// * [email] 
/// * [expiresAt] 
/// * [id] 
/// * [role] 
@BuiltValue()
abstract class InvitationResponse implements Built<InvitationResponse, InvitationResponseBuilder> {
  @BuiltValueField(wireName: r'email')
  String get email;

  @BuiltValueField(wireName: r'expiresAt')
  DateTime get expiresAt;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'role')
  InvitationResponseRoleEnum get role;
  // enum roleEnum {  ADMIN,  TEACHER,  };

  InvitationResponse._();

  factory InvitationResponse([void updates(InvitationResponseBuilder b)]) = _$InvitationResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InvitationResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InvitationResponse> get serializer => _$InvitationResponseSerializer();
}

class _$InvitationResponseSerializer implements PrimitiveSerializer<InvitationResponse> {
  @override
  final Iterable<Type> types = const [InvitationResponse, _$InvitationResponse];

  @override
  final String wireName = r'InvitationResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InvitationResponse object, {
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
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(InvitationResponseRoleEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    InvitationResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InvitationResponseBuilder result,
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
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(InvitationResponseRoleEnum),
          ) as InvitationResponseRoleEnum;
          result.role = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  InvitationResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InvitationResponseBuilder();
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

class InvitationResponseRoleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ADMIN')
  static const InvitationResponseRoleEnum ADMIN = _$invitationResponseRoleEnum_ADMIN;
  @BuiltValueEnumConst(wireName: r'TEACHER')
  static const InvitationResponseRoleEnum TEACHER = _$invitationResponseRoleEnum_TEACHER;

  static Serializer<InvitationResponseRoleEnum> get serializer => _$invitationResponseRoleEnumSerializer;

  const InvitationResponseRoleEnum._(String name): super(name);

  static BuiltSet<InvitationResponseRoleEnum> get values => _$invitationResponseRoleEnumValues;
  static InvitationResponseRoleEnum valueOf(String name) => _$invitationResponseRoleEnumValueOf(name);
}

