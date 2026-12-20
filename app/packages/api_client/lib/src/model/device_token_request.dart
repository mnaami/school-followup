//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'device_token_request.g.dart';

/// DeviceTokenRequest
///
/// Properties:
/// * [platform] 
/// * [token] 
@BuiltValue()
abstract class DeviceTokenRequest implements Built<DeviceTokenRequest, DeviceTokenRequestBuilder> {
  @BuiltValueField(wireName: r'platform')
  DeviceTokenRequestPlatformEnum get platform;
  // enum platformEnum {  ANDROID,  WEB,  MACOS,  };

  @BuiltValueField(wireName: r'token')
  String get token;

  DeviceTokenRequest._();

  factory DeviceTokenRequest([void updates(DeviceTokenRequestBuilder b)]) = _$DeviceTokenRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DeviceTokenRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DeviceTokenRequest> get serializer => _$DeviceTokenRequestSerializer();
}

class _$DeviceTokenRequestSerializer implements PrimitiveSerializer<DeviceTokenRequest> {
  @override
  final Iterable<Type> types = const [DeviceTokenRequest, _$DeviceTokenRequest];

  @override
  final String wireName = r'DeviceTokenRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DeviceTokenRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'platform';
    yield serializers.serialize(
      object.platform,
      specifiedType: const FullType(DeviceTokenRequestPlatformEnum),
    );
    yield r'token';
    yield serializers.serialize(
      object.token,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DeviceTokenRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DeviceTokenRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'platform':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DeviceTokenRequestPlatformEnum),
          ) as DeviceTokenRequestPlatformEnum;
          result.platform = valueDes;
          break;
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
  DeviceTokenRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DeviceTokenRequestBuilder();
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

class DeviceTokenRequestPlatformEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ANDROID')
  static const DeviceTokenRequestPlatformEnum ANDROID = _$deviceTokenRequestPlatformEnum_ANDROID;
  @BuiltValueEnumConst(wireName: r'WEB')
  static const DeviceTokenRequestPlatformEnum WEB = _$deviceTokenRequestPlatformEnum_WEB;
  @BuiltValueEnumConst(wireName: r'MACOS')
  static const DeviceTokenRequestPlatformEnum MACOS = _$deviceTokenRequestPlatformEnum_MACOS;

  static Serializer<DeviceTokenRequestPlatformEnum> get serializer => _$deviceTokenRequestPlatformEnumSerializer;

  const DeviceTokenRequestPlatformEnum._(String name): super(name);

  static BuiltSet<DeviceTokenRequestPlatformEnum> get values => _$deviceTokenRequestPlatformEnumValues;
  static DeviceTokenRequestPlatformEnum valueOf(String name) => _$deviceTokenRequestPlatformEnumValueOf(name);
}

