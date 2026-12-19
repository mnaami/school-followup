//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/role.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'member_response.g.dart';

/// MemberResponse
///
/// Properties:
/// * [displayName] 
/// * [email] 
/// * [membershipId] 
/// * [roles] 
/// * [status] 
/// * [userId] 
@BuiltValue()
abstract class MemberResponse implements Built<MemberResponse, MemberResponseBuilder> {
  @BuiltValueField(wireName: r'displayName')
  String get displayName;

  @BuiltValueField(wireName: r'email')
  String get email;

  @BuiltValueField(wireName: r'membershipId')
  String get membershipId;

  @BuiltValueField(wireName: r'roles')
  BuiltList<Role> get roles;

  @BuiltValueField(wireName: r'status')
  MemberResponseStatusEnum get status;
  // enum statusEnum {  ACTIVE,  DISABLED,  };

  @BuiltValueField(wireName: r'userId')
  String get userId;

  MemberResponse._();

  factory MemberResponse([void updates(MemberResponseBuilder b)]) = _$MemberResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MemberResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MemberResponse> get serializer => _$MemberResponseSerializer();
}

class _$MemberResponseSerializer implements PrimitiveSerializer<MemberResponse> {
  @override
  final Iterable<Type> types = const [MemberResponse, _$MemberResponse];

  @override
  final String wireName = r'MemberResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MemberResponse object, {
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
    yield r'membershipId';
    yield serializers.serialize(
      object.membershipId,
      specifiedType: const FullType(String),
    );
    yield r'roles';
    yield serializers.serialize(
      object.roles,
      specifiedType: const FullType(BuiltList, [FullType(Role)]),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(MemberResponseStatusEnum),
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
    MemberResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MemberResponseBuilder result,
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
        case r'membershipId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.membershipId = valueDes;
          break;
        case r'roles':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Role)]),
          ) as BuiltList<Role>;
          result.roles.replace(valueDes);
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MemberResponseStatusEnum),
          ) as MemberResponseStatusEnum;
          result.status = valueDes;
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
  MemberResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MemberResponseBuilder();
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

class MemberResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ACTIVE')
  static const MemberResponseStatusEnum ACTIVE = _$memberResponseStatusEnum_ACTIVE;
  @BuiltValueEnumConst(wireName: r'DISABLED')
  static const MemberResponseStatusEnum DISABLED = _$memberResponseStatusEnum_DISABLED;

  static Serializer<MemberResponseStatusEnum> get serializer => _$memberResponseStatusEnumSerializer;

  const MemberResponseStatusEnum._(String name): super(name);

  static BuiltSet<MemberResponseStatusEnum> get values => _$memberResponseStatusEnumValues;
  static MemberResponseStatusEnum valueOf(String name) => _$memberResponseStatusEnumValueOf(name);
}

