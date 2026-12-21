//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/scheduled_slot_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'class_response.g.dart';

/// ClassResponse
///
/// Properties:
/// * [archived] 
/// * [id] 
/// * [name] 
/// * [schedule] 
/// * [studentCount] 
/// * [subjectHint] 
/// * [teacherIds] 
@BuiltValue()
abstract class ClassResponse implements Built<ClassResponse, ClassResponseBuilder> {
  @BuiltValueField(wireName: r'archived')
  bool get archived;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'schedule')
  BuiltList<ScheduledSlotDto> get schedule;

  @BuiltValueField(wireName: r'studentCount')
  int get studentCount;

  @BuiltValueField(wireName: r'subjectHint')
  String? get subjectHint;

  @BuiltValueField(wireName: r'teacherIds')
  BuiltList<String> get teacherIds;

  ClassResponse._();

  factory ClassResponse([void updates(ClassResponseBuilder b)]) = _$ClassResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ClassResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ClassResponse> get serializer => _$ClassResponseSerializer();
}

class _$ClassResponseSerializer implements PrimitiveSerializer<ClassResponse> {
  @override
  final Iterable<Type> types = const [ClassResponse, _$ClassResponse];

  @override
  final String wireName = r'ClassResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ClassResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'archived';
    yield serializers.serialize(
      object.archived,
      specifiedType: const FullType(bool),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'schedule';
    yield serializers.serialize(
      object.schedule,
      specifiedType: const FullType(BuiltList, [FullType(ScheduledSlotDto)]),
    );
    yield r'studentCount';
    yield serializers.serialize(
      object.studentCount,
      specifiedType: const FullType(int),
    );
    if (object.subjectHint != null) {
      yield r'subjectHint';
      yield serializers.serialize(
        object.subjectHint,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'teacherIds';
    yield serializers.serialize(
      object.teacherIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ClassResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ClassResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'archived':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.archived = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'schedule':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ScheduledSlotDto)]),
          ) as BuiltList<ScheduledSlotDto>;
          result.schedule.replace(valueDes);
          break;
        case r'studentCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.studentCount = valueDes;
          break;
        case r'subjectHint':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.subjectHint = valueDes;
          break;
        case r'teacherIds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.teacherIds.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ClassResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ClassResponseBuilder();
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

