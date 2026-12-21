//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/date.dart';
import 'package:api_client/src/model/point_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'scheduled_slot_dto.g.dart';

/// ScheduledSlotDto
///
/// Properties:
/// * [end] 
/// * [endsAt] - Calculated or clock end on nextDate, \"HH:mm\"
/// * [nextDate] - The slot's next date, today included
/// * [start] 
/// * [startsAt] - Calculated or clock start on nextDate, \"HH:mm\"
/// * [weekday] - 1 = Monday .. 7 = Sunday
@BuiltValue()
abstract class ScheduledSlotDto implements Built<ScheduledSlotDto, ScheduledSlotDtoBuilder> {
  @BuiltValueField(wireName: r'end')
  PointDto? get end;

  /// Calculated or clock end on nextDate, \"HH:mm\"
  @BuiltValueField(wireName: r'endsAt')
  String? get endsAt;

  /// The slot's next date, today included
  @BuiltValueField(wireName: r'nextDate')
  Date get nextDate;

  @BuiltValueField(wireName: r'start')
  PointDto get start;

  /// Calculated or clock start on nextDate, \"HH:mm\"
  @BuiltValueField(wireName: r'startsAt')
  String? get startsAt;

  /// 1 = Monday .. 7 = Sunday
  @BuiltValueField(wireName: r'weekday')
  int get weekday;

  ScheduledSlotDto._();

  factory ScheduledSlotDto([void updates(ScheduledSlotDtoBuilder b)]) = _$ScheduledSlotDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ScheduledSlotDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ScheduledSlotDto> get serializer => _$ScheduledSlotDtoSerializer();
}

class _$ScheduledSlotDtoSerializer implements PrimitiveSerializer<ScheduledSlotDto> {
  @override
  final Iterable<Type> types = const [ScheduledSlotDto, _$ScheduledSlotDto];

  @override
  final String wireName = r'ScheduledSlotDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ScheduledSlotDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.end != null) {
      yield r'end';
      yield serializers.serialize(
        object.end,
        specifiedType: const FullType(PointDto),
      );
    }
    if (object.endsAt != null) {
      yield r'endsAt';
      yield serializers.serialize(
        object.endsAt,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'nextDate';
    yield serializers.serialize(
      object.nextDate,
      specifiedType: const FullType(Date),
    );
    yield r'start';
    yield serializers.serialize(
      object.start,
      specifiedType: const FullType(PointDto),
    );
    if (object.startsAt != null) {
      yield r'startsAt';
      yield serializers.serialize(
        object.startsAt,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'weekday';
    yield serializers.serialize(
      object.weekday,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ScheduledSlotDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ScheduledSlotDtoBuilder result,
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
        case r'endsAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.endsAt = valueDes;
          break;
        case r'nextDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.nextDate = valueDes;
          break;
        case r'start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PointDto),
          ) as PointDto;
          result.start.replace(valueDes);
          break;
        case r'startsAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.startsAt = valueDes;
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
  ScheduledSlotDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ScheduledSlotDtoBuilder();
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

