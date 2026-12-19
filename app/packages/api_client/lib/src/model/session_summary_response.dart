//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'session_summary_response.g.dart';

/// SessionSummaryResponse
///
/// Properties:
/// * [absentCount] 
/// * [classId] 
/// * [date] 
/// * [entryCount] 
/// * [id] 
/// * [note] 
/// * [presentCount] 
/// * [subjectId] 
/// * [teacherId] 
@BuiltValue()
abstract class SessionSummaryResponse implements Built<SessionSummaryResponse, SessionSummaryResponseBuilder> {
  @BuiltValueField(wireName: r'absentCount')
  int get absentCount;

  @BuiltValueField(wireName: r'classId')
  String get classId;

  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'entryCount')
  int get entryCount;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'presentCount')
  int get presentCount;

  @BuiltValueField(wireName: r'subjectId')
  String get subjectId;

  @BuiltValueField(wireName: r'teacherId')
  String get teacherId;

  SessionSummaryResponse._();

  factory SessionSummaryResponse([void updates(SessionSummaryResponseBuilder b)]) = _$SessionSummaryResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SessionSummaryResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SessionSummaryResponse> get serializer => _$SessionSummaryResponseSerializer();
}

class _$SessionSummaryResponseSerializer implements PrimitiveSerializer<SessionSummaryResponse> {
  @override
  final Iterable<Type> types = const [SessionSummaryResponse, _$SessionSummaryResponse];

  @override
  final String wireName = r'SessionSummaryResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SessionSummaryResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'absentCount';
    yield serializers.serialize(
      object.absentCount,
      specifiedType: const FullType(int),
    );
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
    yield r'entryCount';
    yield serializers.serialize(
      object.entryCount,
      specifiedType: const FullType(int),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'presentCount';
    yield serializers.serialize(
      object.presentCount,
      specifiedType: const FullType(int),
    );
    yield r'subjectId';
    yield serializers.serialize(
      object.subjectId,
      specifiedType: const FullType(String),
    );
    yield r'teacherId';
    yield serializers.serialize(
      object.teacherId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SessionSummaryResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SessionSummaryResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'absentCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.absentCount = valueDes;
          break;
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
        case r'entryCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.entryCount = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'presentCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.presentCount = valueDes;
          break;
        case r'subjectId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.subjectId = valueDes;
          break;
        case r'teacherId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.teacherId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SessionSummaryResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SessionSummaryResponseBuilder();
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

