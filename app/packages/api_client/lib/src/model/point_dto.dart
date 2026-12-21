//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'point_dto.g.dart';

/// PointDto
///
/// Properties:
/// * [prayer] 
/// * [time] - Clock time \"HH:mm\", whole minutes; exactly one of time and prayer
@BuiltValue()
abstract class PointDto implements Built<PointDto, PointDtoBuilder> {
  @BuiltValueField(wireName: r'prayer')
  PointDtoPrayerEnum? get prayer;
  // enum prayerEnum {  FAJR,  DHUHR,  ASR,  MAGHRIB,  ISHA,  };

  /// Clock time \"HH:mm\", whole minutes; exactly one of time and prayer
  @BuiltValueField(wireName: r'time')
  String? get time;

  PointDto._();

  factory PointDto([void updates(PointDtoBuilder b)]) = _$PointDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PointDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PointDto> get serializer => _$PointDtoSerializer();
}

class _$PointDtoSerializer implements PrimitiveSerializer<PointDto> {
  @override
  final Iterable<Type> types = const [PointDto, _$PointDto];

  @override
  final String wireName = r'PointDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PointDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.prayer != null) {
      yield r'prayer';
      yield serializers.serialize(
        object.prayer,
        specifiedType: const FullType.nullable(PointDtoPrayerEnum),
      );
    }
    if (object.time != null) {
      yield r'time';
      yield serializers.serialize(
        object.time,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PointDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PointDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'prayer':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PointDtoPrayerEnum),
          ) as PointDtoPrayerEnum?;
          if (valueDes == null) continue;
          result.prayer = valueDes;
          break;
        case r'time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.time = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PointDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PointDtoBuilder();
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

class PointDtoPrayerEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'FAJR')
  static const PointDtoPrayerEnum FAJR = _$pointDtoPrayerEnum_FAJR;
  @BuiltValueEnumConst(wireName: r'DHUHR')
  static const PointDtoPrayerEnum DHUHR = _$pointDtoPrayerEnum_DHUHR;
  @BuiltValueEnumConst(wireName: r'ASR')
  static const PointDtoPrayerEnum ASR = _$pointDtoPrayerEnum_ASR;
  @BuiltValueEnumConst(wireName: r'MAGHRIB')
  static const PointDtoPrayerEnum MAGHRIB = _$pointDtoPrayerEnum_MAGHRIB;
  @BuiltValueEnumConst(wireName: r'ISHA')
  static const PointDtoPrayerEnum ISHA = _$pointDtoPrayerEnum_ISHA;

  static Serializer<PointDtoPrayerEnum> get serializer => _$pointDtoPrayerEnumSerializer;

  const PointDtoPrayerEnum._(String name): super(name);

  static BuiltSet<PointDtoPrayerEnum> get values => _$pointDtoPrayerEnumValues;
  static PointDtoPrayerEnum valueOf(String name) => _$pointDtoPrayerEnumValueOf(name);
}

