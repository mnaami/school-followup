//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/entry_line.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'student_line.g.dart';

/// StudentLine
///
/// Properties:
/// * [attendance] 
/// * [entries] 
/// * [privateNote] 
/// * [studentId] 
/// * [teacherNote] 
@BuiltValue()
abstract class StudentLine implements Built<StudentLine, StudentLineBuilder> {
  @BuiltValueField(wireName: r'attendance')
  StudentLineAttendanceEnum get attendance;
  // enum attendanceEnum {  PRESENT,  ABSENT,  LATE,  EXCUSED,  };

  @BuiltValueField(wireName: r'entries')
  BuiltList<EntryLine>? get entries;

  @BuiltValueField(wireName: r'privateNote')
  String? get privateNote;

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'teacherNote')
  String? get teacherNote;

  StudentLine._();

  factory StudentLine([void updates(StudentLineBuilder b)]) = _$StudentLine;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentLineBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentLine> get serializer => _$StudentLineSerializer();
}

class _$StudentLineSerializer implements PrimitiveSerializer<StudentLine> {
  @override
  final Iterable<Type> types = const [StudentLine, _$StudentLine];

  @override
  final String wireName = r'StudentLine';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentLine object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'attendance';
    yield serializers.serialize(
      object.attendance,
      specifiedType: const FullType(StudentLineAttendanceEnum),
    );
    if (object.entries != null) {
      yield r'entries';
      yield serializers.serialize(
        object.entries,
        specifiedType: const FullType.nullable(BuiltList, [FullType(EntryLine)]),
      );
    }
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
    StudentLine object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StudentLineBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'attendance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(StudentLineAttendanceEnum),
          ) as StudentLineAttendanceEnum;
          result.attendance = valueDes;
          break;
        case r'entries':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(EntryLine)]),
          ) as BuiltList<EntryLine>?;
          if (valueDes == null) continue;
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
  StudentLine deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentLineBuilder();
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

class StudentLineAttendanceEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PRESENT')
  static const StudentLineAttendanceEnum PRESENT = _$studentLineAttendanceEnum_PRESENT;
  @BuiltValueEnumConst(wireName: r'ABSENT')
  static const StudentLineAttendanceEnum ABSENT = _$studentLineAttendanceEnum_ABSENT;
  @BuiltValueEnumConst(wireName: r'LATE')
  static const StudentLineAttendanceEnum LATE = _$studentLineAttendanceEnum_LATE;
  @BuiltValueEnumConst(wireName: r'EXCUSED')
  static const StudentLineAttendanceEnum EXCUSED = _$studentLineAttendanceEnum_EXCUSED;

  static Serializer<StudentLineAttendanceEnum> get serializer => _$studentLineAttendanceEnumSerializer;

  const StudentLineAttendanceEnum._(String name): super(name);

  static BuiltSet<StudentLineAttendanceEnum> get values => _$studentLineAttendanceEnumValues;
  static StudentLineAttendanceEnum valueOf(String name) => _$studentLineAttendanceEnumValueOf(name);
}

