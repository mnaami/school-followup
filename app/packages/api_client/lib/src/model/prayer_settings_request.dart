//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/model_null.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'prayer_settings_request.g.dart';

/// PrayerSettingsRequest
///
/// Properties:
/// * [corrections] - Minutes -15..15 per FAJR, DHUHR, ASR, MAGHRIB, ISHA; a missing key is 0
/// * [wilaya] - Wilaya code \"01\"..\"69\"; null clears it
@BuiltValue()
abstract class PrayerSettingsRequest implements Built<PrayerSettingsRequest, PrayerSettingsRequestBuilder> {
  /// Minutes -15..15 per FAJR, DHUHR, ASR, MAGHRIB, ISHA; a missing key is 0
  @BuiltValueField(wireName: r'corrections')
  ModelNull<String, int>? get corrections;

  /// Wilaya code \"01\"..\"69\"; null clears it
  @BuiltValueField(wireName: r'wilaya')
  String? get wilaya;

  PrayerSettingsRequest._();

  factory PrayerSettingsRequest([void updates(PrayerSettingsRequestBuilder b)]) = _$PrayerSettingsRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PrayerSettingsRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PrayerSettingsRequest> get serializer => _$PrayerSettingsRequestSerializer();
}

class _$PrayerSettingsRequestSerializer implements PrimitiveSerializer<PrayerSettingsRequest> {
  @override
  final Iterable<Type> types = const [PrayerSettingsRequest, _$PrayerSettingsRequest];

  @override
  final String wireName = r'PrayerSettingsRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PrayerSettingsRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.corrections != null) {
      yield r'corrections';
      yield serializers.serialize(
        object.corrections,
        specifiedType: const FullType(ModelNull<String, int>),
      );
    }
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
    PrayerSettingsRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PrayerSettingsRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'corrections':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ModelNull<String, int>),
          ) as ModelNull<String, int>;
          result.corrections = valueDes;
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
  PrayerSettingsRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PrayerSettingsRequestBuilder();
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

