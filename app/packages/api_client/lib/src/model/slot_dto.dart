//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/point_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'slot_dto.g.dart';

/// SlotDto
///
/// Properties:
/// * [end] 
/// * [start] 
/// * [weekday] - 1 = Monday .. 7 = Sunday
@BuiltValue()
abstract class SlotDto implements Built<SlotDto, SlotDtoBuilder> {
  @BuiltValueField(wireName: r'end')
  PointDto? get end;

  @BuiltValueField(wireName: r'start')
  PointDto get start;

  /// 1 = Monday .. 7 = Sunday
  @BuiltValueField(wireName: r'weekday')
  int get weekday;

  SlotDto._();

  factory SlotDto([void updates(SlotDtoBuilder b)]) = _$SlotDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SlotDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SlotDto> get serializer => _$SlotDtoSerializer();
}

class _$SlotDtoSerializer implements PrimitiveSerializer<SlotDto> {
  @override
  final Iterable<Type> types = const [SlotDto, _$SlotDto];

  @override
  final String wireName = r'SlotDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SlotDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.end != null) {
      yield r'end';
      yield serializers.serialize(
        object.end,
        specifiedType: const FullType(PointDto),
      );
    }
    yield r'start';
    yield serializers.serialize(
      object.start,
      specifiedType: const FullType(PointDto),
    );
    yield r'weekday';
    yield serializers.serialize(
      object.weekday,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SlotDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SlotDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PointDto),
          ) as PointDto;
          result.end.replace(valueDes);
          break;
        case r'start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PointDto),
          ) as PointDto;
          result.start.replace(valueDes);
          break;
        case r'weekday':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.weekday = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SlotDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SlotDtoBuilder();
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

