//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'add_parent_result.g.dart';

/// AddParentResult
///
/// Properties:
/// * [status] 
@BuiltValue()
abstract class AddParentResult implements Built<AddParentResult, AddParentResultBuilder> {
  @BuiltValueField(wireName: r'status')
  AddParentResultStatusEnum get status;
  // enum statusEnum {  LINKED,  INVITED,  };

  AddParentResult._();

  factory AddParentResult([void updates(AddParentResultBuilder b)]) = _$AddParentResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AddParentResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AddParentResult> get serializer => _$AddParentResultSerializer();
}

class _$AddParentResultSerializer implements PrimitiveSerializer<AddParentResult> {
  @override
  final Iterable<Type> types = const [AddParentResult, _$AddParentResult];

  @override
  final String wireName = r'AddParentResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AddParentResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(AddParentResultStatusEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AddParentResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AddParentResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AddParentResultStatusEnum),
          ) as AddParentResultStatusEnum;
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
  AddParentResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AddParentResultBuilder();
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

class AddParentResultStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'LINKED')
  static const AddParentResultStatusEnum LINKED = _$addParentResultStatusEnum_LINKED;
  @BuiltValueEnumConst(wireName: r'INVITED')
  static const AddParentResultStatusEnum INVITED = _$addParentResultStatusEnum_INVITED;

  static Serializer<AddParentResultStatusEnum> get serializer => _$addParentResultStatusEnumSerializer;

  const AddParentResultStatusEnum._(String name): super(name);

  static BuiltSet<AddParentResultStatusEnum> get values => _$addParentResultStatusEnumValues;
  static AddParentResultStatusEnum valueOf(String name) => _$addParentResultStatusEnumValueOf(name);
}

