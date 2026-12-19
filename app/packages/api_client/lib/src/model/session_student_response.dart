//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/entry_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'session_student_response.g.dart';

/// SessionStudentResponse
///
/// Properties:
/// * [attendance] 
/// * [entries] 
/// * [privateNote] 
/// * [studentId] 
/// * [teacherNote] 
@BuiltValue()
abstract class SessionStudentResponse implements Built<SessionStudentResponse, SessionStudentResponseBuilder> {
  @BuiltValueField(wireName: r'attendance')
  SessionStudentResponseAttendanceEnum get attendance;
  // enum attendanceEnum {  PRESENT,  ABSENT,  LATE,  EXCUSED,  };

  @BuiltValueField(wireName: r'entries')
  BuiltList<EntryResponse> get entries;

  @BuiltValueField(wireName: r'privateNote')
  String? get privateNote;

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'teacherNote')
  String? get teacherNote;

  SessionStudentResponse._();

  factory SessionStudentResponse([void updates(SessionStudentResponseBuilder b)]) = _$SessionStudentResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SessionStudentResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SessionStudentResponse> get serializer => _$SessionStudentResponseSerializer();
}

class _$SessionStudentResponseSerializer implements PrimitiveSerializer<SessionStudentResponse> {
  @override
  final Iterable<Type> types = const [SessionStudentResponse, _$SessionStudentResponse];

  @override
  final String wireName = r'SessionStudentResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SessionStudentResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'attendance';
    yield serializers.serialize(
      object.attendance,
      specifiedType: const FullType(SessionStudentResponseAttendanceEnum),
    );
    yield r'entries';
    yield serializers.serialize(
      object.entries,
      specifiedType: const FullType(BuiltList, [FullType(EntryResponse)]),
    );
    if (object.privateNote != null) {
      yield r'privateNote';
      yield serializers.serialize(
        object.privateNote,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'studentId';
    yield serializers.serialize(
      object.studentId,
      specifiedType: const FullType(String),
    );
    if (object.teacherNote != null) {
      yield r'teacherNote';
      yield serializers.serialize(
        object.teacherNote,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SessionStudentResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SessionStudentResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'attendance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SessionStudentResponseAttendanceEnum),
          ) as SessionStudentResponseAttendanceEnum;
          result.attendance = valueDes;
          break;
        case r'entries':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(EntryResponse)]),
          ) as BuiltList<EntryResponse>;
          result.entries.replace(valueDes);
          break;
        case r'privateNote':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.privateNote = valueDes;
          break;
        case r'studentId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.studentId = valueDes;
          break;
        case r'teacherNote':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.teacherNote = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SessionStudentResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SessionStudentResponseBuilder();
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

class SessionStudentResponseAttendanceEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PRESENT')
  static const SessionStudentResponseAttendanceEnum PRESENT = _$sessionStudentResponseAttendanceEnum_PRESENT;
  @BuiltValueEnumConst(wireName: r'ABSENT')
  static const SessionStudentResponseAttendanceEnum ABSENT = _$sessionStudentResponseAttendanceEnum_ABSENT;
  @BuiltValueEnumConst(wireName: r'LATE')
  static const SessionStudentResponseAttendanceEnum LATE = _$sessionStudentResponseAttendanceEnum_LATE;
  @BuiltValueEnumConst(wireName: r'EXCUSED')
  static const SessionStudentResponseAttendanceEnum EXCUSED = _$sessionStudentResponseAttendanceEnum_EXCUSED;

  static Serializer<SessionStudentResponseAttendanceEnum> get serializer => _$sessionStudentResponseAttendanceEnumSerializer;

  const SessionStudentResponseAttendanceEnum._(String name): super(name);

  static BuiltSet<SessionStudentResponseAttendanceEnum> get values => _$sessionStudentResponseAttendanceEnumValues;
  static SessionStudentResponseAttendanceEnum valueOf(String name) => _$sessionStudentResponseAttendanceEnumValueOf(name);
}

