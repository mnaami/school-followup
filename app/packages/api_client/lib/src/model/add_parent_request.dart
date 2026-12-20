//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'add_parent_request.g.dart';

/// AddParentRequest
///
/// Properties:
/// * [email] 
/// * [relation] 
@BuiltValue()
abstract class AddParentRequest implements Built<AddParentRequest, AddParentRequestBuilder> {
  @BuiltValueField(wireName: r'email')
  String get email;

  @BuiltValueField(wireName: r'relation')
  AddParentRequestRelationEnum get relation;
  // enum relationEnum {  FATHER,  MOTHER,  GUARDIAN,  };

  AddParentRequest._();

  factory AddParentRequest([void updates(AddParentRequestBuilder b)]) = _$AddParentRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AddParentRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AddParentRequest> get serializer => _$AddParentRequestSerializer();
}

class _$AddParentRequestSerializer implements PrimitiveSerializer<AddParentRequest> {
  @override
  final Iterable<Type> types = const [AddParentRequest, _$AddParentRequest];

  @override
  final String wireName = r'AddParentRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AddParentRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'email';
    yield serializers.serialize(
      object.email,
      specifiedType: const FullType(String),
    );
    yield r'relation';
    yield serializers.serialize(
      object.relation,
      specifiedType: const FullType(AddParentRequestRelationEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AddParentRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AddParentRequestBuilder result,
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
        case r'relation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AddParentRequestRelationEnum),
          ) as AddParentRequestRelationEnum;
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
  AddParentRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AddParentRequestBuilder();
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

class AddParentRequestRelationEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'FATHER')
  static const AddParentRequestRelationEnum FATHER = _$addParentRequestRelationEnum_FATHER;
  @BuiltValueEnumConst(wireName: r'MOTHER')
  static const AddParentRequestRelationEnum MOTHER = _$addParentRequestRelationEnum_MOTHER;
  @BuiltValueEnumConst(wireName: r'GUARDIAN')
  static const AddParentRequestRelationEnum GUARDIAN = _$addParentRequestRelationEnum_GUARDIAN;

  static Serializer<AddParentRequestRelationEnum> get serializer => _$addParentRequestRelationEnumSerializer;

  const AddParentRequestRelationEnum._(String name): super(name);

  static BuiltSet<AddParentRequestRelationEnum> get values => _$addParentRequestRelationEnumValues;
  static AddParentRequestRelationEnum valueOf(String name) => _$addParentRequestRelationEnumValueOf(name);
}

