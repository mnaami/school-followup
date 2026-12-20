//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'stale_class_dto.g.dart';

/// StaleClassDto
///
/// Properties:
/// * [classId] 
/// * [lastSessionDate] 
/// * [name] 
@BuiltValue()
abstract class StaleClassDto implements Built<StaleClassDto, StaleClassDtoBuilder> {
  @BuiltValueField(wireName: r'classId')
  String get classId;

  @BuiltValueField(wireName: r'lastSessionDate')
  Date? get lastSessionDate;

  @BuiltValueField(wireName: r'name')
  String get name;

  StaleClassDto._();

  factory StaleClassDto([void updates(StaleClassDtoBuilder b)]) = _$StaleClassDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StaleClassDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StaleClassDto> get serializer => _$StaleClassDtoSerializer();
}

class _$StaleClassDtoSerializer implements PrimitiveSerializer<StaleClassDto> {
  @override
  final Iterable<Type> types = const [StaleClassDto, _$StaleClassDto];

  @override
  final String wireName = r'StaleClassDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StaleClassDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'classId';
    yield serializers.serialize(
      object.classId,
      specifiedType: const FullType(String),
    );
    if (object.lastSessionDate != null) {
      yield r'lastSessionDate';
      yield serializers.serialize(
        object.lastSessionDate,
        specifiedType: const FullType.nullable(Date),
      );
    }
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StaleClassDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StaleClassDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'classId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.classId = valueDes;
          break;
        case r'lastSessionDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.lastSessionDate = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StaleClassDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StaleClassDtoBuilder();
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

