//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'prayer_settings_response.g.dart';

/// PrayerSettingsResponse
///
/// Properties:
/// * [corrections] - All five prayers, minutes -15..15
/// * [wilaya] 
@BuiltValue()
abstract class PrayerSettingsResponse implements Built<PrayerSettingsResponse, PrayerSettingsResponseBuilder> {
  /// All five prayers, minutes -15..15
  @BuiltValueField(wireName: r'corrections')
  BuiltMap<String, int> get corrections;

  @BuiltValueField(wireName: r'wilaya')
  String? get wilaya;

  PrayerSettingsResponse._();

  factory PrayerSettingsResponse([void updates(PrayerSettingsResponseBuilder b)]) = _$PrayerSettingsResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PrayerSettingsResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PrayerSettingsResponse> get serializer => _$PrayerSettingsResponseSerializer();
}

class _$PrayerSettingsResponseSerializer implements PrimitiveSerializer<PrayerSettingsResponse> {
  @override
  final Iterable<Type> types = const [PrayerSettingsResponse, _$PrayerSettingsResponse];

  @override
  final String wireName = r'PrayerSettingsResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PrayerSettingsResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'corrections';
    yield serializers.serialize(
      object.corrections,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(int)]),
    );
    if (object.wilaya != null) {
      yield r'wilaya';
      yield serializers.serialize(
        object.wilaya,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PrayerSettingsResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PrayerSettingsResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'corrections':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(int)]),
          ) as BuiltMap<String, int>;
          result.corrections.replace(valueDes);
          break;
        case r'wilaya':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.wilaya = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PrayerSettingsResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PrayerSettingsResponseBuilder();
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

