//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/occurrence_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'home_class_dto.g.dart';

/// HomeClassDto
///
/// Properties:
/// * [classId] 
/// * [lastSessionDate] 
/// * [name] 
/// * [next] 
/// * [recordedToday] 
/// * [studentCount] 
/// * [today] 
@BuiltValue()
abstract class HomeClassDto implements Built<HomeClassDto, HomeClassDtoBuilder> {
  @BuiltValueField(wireName: r'classId')
  String get classId;

  @BuiltValueField(wireName: r'lastSessionDate')
  Date? get lastSessionDate;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'next')
  OccurrenceDto? get next;

  @BuiltValueField(wireName: r'recordedToday')
  bool get recordedToday;

  @BuiltValueField(wireName: r'studentCount')
  int get studentCount;

  @BuiltValueField(wireName: r'today')
  BuiltList<OccurrenceDto> get today;

  HomeClassDto._();

  factory HomeClassDto([void updates(HomeClassDtoBuilder b)]) = _$HomeClassDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(HomeClassDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<HomeClassDto> get serializer => _$HomeClassDtoSerializer();
}

class _$HomeClassDtoSerializer implements PrimitiveSerializer<HomeClassDto> {
  @override
  final Iterable<Type> types = const [HomeClassDto, _$HomeClassDto];

  @override
  final String wireName = r'HomeClassDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    HomeClassDto object, {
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
    if (object.next != null) {
      yield r'next';
      yield serializers.serialize(
        object.next,
        specifiedType: const FullType(OccurrenceDto),
      );
    }
    yield r'recordedToday';
    yield serializers.serialize(
      object.recordedToday,
      specifiedType: const FullType(bool),
    );
    yield r'studentCount';
    yield serializers.serialize(
      object.studentCount,
      specifiedType: const FullType(int),
    );
    yield r'today';
    yield serializers.serialize(
      object.today,
      specifiedType: const FullType(BuiltList, [FullType(OccurrenceDto)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    HomeClassDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required HomeClassDtoBuilder result,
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
        case r'next':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(OccurrenceDto),
          ) as OccurrenceDto;
          result.next.replace(valueDes);
          break;
        case r'recordedToday':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.recordedToday = valueDes;
          break;
        case r'studentCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.studentCount = valueDes;
          break;
        case r'today':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(OccurrenceDto)]),
          ) as BuiltList<OccurrenceDto>;
          result.today.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  HomeClassDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = HomeClassDtoBuilder();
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

