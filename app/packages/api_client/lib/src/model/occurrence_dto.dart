//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/date.dart';
import 'package:api_client/src/model/point_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'occurrence_dto.g.dart';

/// OccurrenceDto
///
/// Properties:
/// * [date] 
/// * [end] 
/// * [endsAt] 
/// * [start] 
/// * [startsAt] 
/// * [weekday] - 1 = Monday .. 7 = Sunday
@BuiltValue()
abstract class OccurrenceDto implements Built<OccurrenceDto, OccurrenceDtoBuilder> {
  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'end')
  PointDto? get end;

  @BuiltValueField(wireName: r'endsAt')
  String? get endsAt;

  @BuiltValueField(wireName: r'start')
  PointDto get start;

  @BuiltValueField(wireName: r'startsAt')
  String? get startsAt;

  /// 1 = Monday .. 7 = Sunday
  @BuiltValueField(wireName: r'weekday')
  int get weekday;

  OccurrenceDto._();

  factory OccurrenceDto([void updates(OccurrenceDtoBuilder b)]) = _$OccurrenceDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OccurrenceDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OccurrenceDto> get serializer => _$OccurrenceDtoSerializer();
}

class _$OccurrenceDtoSerializer implements PrimitiveSerializer<OccurrenceDto> {
  @override
  final Iterable<Type> types = const [OccurrenceDto, _$OccurrenceDto];

  @override
  final String wireName = r'OccurrenceDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OccurrenceDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(Date),
    );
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
    OccurrenceDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OccurrenceDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.date = valueDes;
          break;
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
  OccurrenceDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OccurrenceDtoBuilder();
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

