//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/template_student.dart';
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'template_response.g.dart';

/// TemplateResponse
///
/// Properties:
/// * [classId] 
/// * [date] 
/// * [existingSessionIds] 
/// * [students] 
/// * [subjectId] 
@BuiltValue()
abstract class TemplateResponse implements Built<TemplateResponse, TemplateResponseBuilder> {
  @BuiltValueField(wireName: r'classId')
  String get classId;

  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'existingSessionIds')
  BuiltList<String> get existingSessionIds;

  @BuiltValueField(wireName: r'students')
  BuiltList<TemplateStudent> get students;

  @BuiltValueField(wireName: r'subjectId')
  String get subjectId;

  TemplateResponse._();

  factory TemplateResponse([void updates(TemplateResponseBuilder b)]) = _$TemplateResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TemplateResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TemplateResponse> get serializer => _$TemplateResponseSerializer();
}

class _$TemplateResponseSerializer implements PrimitiveSerializer<TemplateResponse> {
  @override
  final Iterable<Type> types = const [TemplateResponse, _$TemplateResponse];

  @override
  final String wireName = r'TemplateResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TemplateResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'classId';
    yield serializers.serialize(
      object.classId,
      specifiedType: const FullType(String),
    );
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(Date),
    );
    yield r'existingSessionIds';
    yield serializers.serialize(
      object.existingSessionIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'students';
    yield serializers.serialize(
      object.students,
      specifiedType: const FullType(BuiltList, [FullType(TemplateStudent)]),
    );
    yield r'subjectId';
    yield serializers.serialize(
      object.subjectId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TemplateResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TemplateResponseBuilder result,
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
        case r'date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.date = valueDes;
          break;
        case r'existingSessionIds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.existingSessionIds.replace(valueDes);
          break;
        case r'students':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(TemplateStudent)]),
          ) as BuiltList<TemplateStudent>;
          result.students.replace(valueDes);
          break;
        case r'subjectId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.subjectId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TemplateResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TemplateResponseBuilder();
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

