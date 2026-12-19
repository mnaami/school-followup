//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'teachers_request.g.dart';

/// TeachersRequest
///
/// Properties:
/// * [userIds] 
@BuiltValue()
abstract class TeachersRequest implements Built<TeachersRequest, TeachersRequestBuilder> {
  @BuiltValueField(wireName: r'userIds')
  BuiltList<String> get userIds;

  TeachersRequest._();

  factory TeachersRequest([void updates(TeachersRequestBuilder b)]) = _$TeachersRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TeachersRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TeachersRequest> get serializer => _$TeachersRequestSerializer();
}

class _$TeachersRequestSerializer implements PrimitiveSerializer<TeachersRequest> {
  @override
  final Iterable<Type> types = const [TeachersRequest, _$TeachersRequest];

  @override
  final String wireName = r'TeachersRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TeachersRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'userIds';
    yield serializers.serialize(
      object.userIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TeachersRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TeachersRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'userIds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.userIds.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TeachersRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TeachersRequestBuilder();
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

