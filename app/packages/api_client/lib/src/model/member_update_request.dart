//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/role.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'member_update_request.g.dart';

/// MemberUpdateRequest
///
/// Properties:
/// * [roles] 
/// * [status] 
@BuiltValue()
abstract class MemberUpdateRequest implements Built<MemberUpdateRequest, MemberUpdateRequestBuilder> {
  @BuiltValueField(wireName: r'roles')
  BuiltList<Role> get roles;

  @BuiltValueField(wireName: r'status')
  MemberUpdateRequestStatusEnum get status;
  // enum statusEnum {  ACTIVE,  DISABLED,  };

  MemberUpdateRequest._();

  factory MemberUpdateRequest([void updates(MemberUpdateRequestBuilder b)]) = _$MemberUpdateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MemberUpdateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MemberUpdateRequest> get serializer => _$MemberUpdateRequestSerializer();
}

class _$MemberUpdateRequestSerializer implements PrimitiveSerializer<MemberUpdateRequest> {
  @override
  final Iterable<Type> types = const [MemberUpdateRequest, _$MemberUpdateRequest];

  @override
  final String wireName = r'MemberUpdateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MemberUpdateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'roles';
    yield serializers.serialize(
      object.roles,
      specifiedType: const FullType(BuiltList, [FullType(Role)]),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(MemberUpdateRequestStatusEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MemberUpdateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MemberUpdateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
            specifiedType: const FullType(MemberUpdateRequestStatusEnum),
          ) as MemberUpdateRequestStatusEnum;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MemberUpdateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MemberUpdateRequestBuilder();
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

class MemberUpdateRequestStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ACTIVE')
  static const MemberUpdateRequestStatusEnum ACTIVE = _$memberUpdateRequestStatusEnum_ACTIVE;
  @BuiltValueEnumConst(wireName: r'DISABLED')
  static const MemberUpdateRequestStatusEnum DISABLED = _$memberUpdateRequestStatusEnum_DISABLED;

  static Serializer<MemberUpdateRequestStatusEnum> get serializer => _$memberUpdateRequestStatusEnumSerializer;

  const MemberUpdateRequestStatusEnum._(String name): super(name);

  static BuiltSet<MemberUpdateRequestStatusEnum> get values => _$memberUpdateRequestStatusEnumValues;
  static MemberUpdateRequestStatusEnum valueOf(String name) => _$memberUpdateRequestStatusEnumValueOf(name);
}

