//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'accept_response.g.dart';

/// AcceptResponse
///
/// Properties:
/// * [institutionId] 
@BuiltValue()
abstract class AcceptResponse implements Built<AcceptResponse, AcceptResponseBuilder> {
  @BuiltValueField(wireName: r'institutionId')
  String get institutionId;

  AcceptResponse._();

  factory AcceptResponse([void updates(AcceptResponseBuilder b)]) = _$AcceptResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AcceptResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AcceptResponse> get serializer => _$AcceptResponseSerializer();
}

class _$AcceptResponseSerializer implements PrimitiveSerializer<AcceptResponse> {
  @override
  final Iterable<Type> types = const [AcceptResponse, _$AcceptResponse];

  @override
  final String wireName = r'AcceptResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AcceptResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'institutionId';
    yield serializers.serialize(
      object.institutionId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AcceptResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AcceptResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'institutionId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.institutionId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AcceptResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AcceptResponseBuilder();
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

