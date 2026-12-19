//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'device_token_remove_request.g.dart';

/// DeviceTokenRemoveRequest
///
/// Properties:
/// * [token] 
@BuiltValue()
abstract class DeviceTokenRemoveRequest implements Built<DeviceTokenRemoveRequest, DeviceTokenRemoveRequestBuilder> {
  @BuiltValueField(wireName: r'token')
  String get token;

  DeviceTokenRemoveRequest._();

  factory DeviceTokenRemoveRequest([void updates(DeviceTokenRemoveRequestBuilder b)]) = _$DeviceTokenRemoveRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DeviceTokenRemoveRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DeviceTokenRemoveRequest> get serializer => _$DeviceTokenRemoveRequestSerializer();
}

class _$DeviceTokenRemoveRequestSerializer implements PrimitiveSerializer<DeviceTokenRemoveRequest> {
  @override
  final Iterable<Type> types = const [DeviceTokenRemoveRequest, _$DeviceTokenRemoveRequest];

  @override
  final String wireName = r'DeviceTokenRemoveRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DeviceTokenRemoveRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'token';
    yield serializers.serialize(
      object.token,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DeviceTokenRemoveRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DeviceTokenRemoveRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.token = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DeviceTokenRemoveRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DeviceTokenRemoveRequestBuilder();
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

