//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'locale_request.g.dart';

/// LocaleRequest
///
/// Properties:
/// * [locale] - A supported language code: ar, en
@BuiltValue()
abstract class LocaleRequest implements Built<LocaleRequest, LocaleRequestBuilder> {
  /// A supported language code: ar, en
  @BuiltValueField(wireName: r'locale')
  String get locale;

  LocaleRequest._();

  factory LocaleRequest([void updates(LocaleRequestBuilder b)]) = _$LocaleRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LocaleRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LocaleRequest> get serializer => _$LocaleRequestSerializer();
}

class _$LocaleRequestSerializer implements PrimitiveSerializer<LocaleRequest> {
  @override
  final Iterable<Type> types = const [LocaleRequest, _$LocaleRequest];

  @override
  final String wireName = r'LocaleRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LocaleRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'locale';
    yield serializers.serialize(
      object.locale,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    LocaleRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LocaleRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'locale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.locale = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  LocaleRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LocaleRequestBuilder();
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

