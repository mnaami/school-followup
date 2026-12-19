//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_dto.g.dart';

/// AttendanceDto
///
/// Properties:
/// * [attendance] 
/// * [classId] 
/// * [date] 
/// * [privateNote] 
/// * [sessionId] 
/// * [subjectId] 
/// * [teacherNote] 
@BuiltValue()
abstract class AttendanceDto implements Built<AttendanceDto, AttendanceDtoBuilder> {
  @BuiltValueField(wireName: r'attendance')
  AttendanceDtoAttendanceEnum get attendance;
  // enum attendanceEnum {  PRESENT,  ABSENT,  LATE,  EXCUSED,  };

  @BuiltValueField(wireName: r'classId')
  String get classId;

  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'privateNote')
  String? get privateNote;

  @BuiltValueField(wireName: r'sessionId')
  String get sessionId;

  @BuiltValueField(wireName: r'subjectId')
  String get subjectId;

  @BuiltValueField(wireName: r'teacherNote')
  String? get teacherNote;

  AttendanceDto._();

  factory AttendanceDto([void updates(AttendanceDtoBuilder b)]) = _$AttendanceDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendanceDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendanceDto> get serializer => _$AttendanceDtoSerializer();
}

class _$AttendanceDtoSerializer implements PrimitiveSerializer<AttendanceDto> {
  @override
  final Iterable<Type> types = const [AttendanceDto, _$AttendanceDto];

  @override
  final String wireName = r'AttendanceDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendanceDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'attendance';
    yield serializers.serialize(
      object.attendance,
      specifiedType: const FullType(AttendanceDtoAttendanceEnum),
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
    if (object.privateNote != null) {
      yield r'privateNote';
      yield serializers.serialize(
        object.privateNote,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'sessionId';
    yield serializers.serialize(
      object.sessionId,
      specifiedType: const FullType(String),
    );
    yield r'subjectId';
    yield serializers.serialize(
      object.subjectId,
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
    AttendanceDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendanceDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'attendance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendanceDtoAttendanceEnum),
          ) as AttendanceDtoAttendanceEnum;
          result.attendance = valueDes;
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
        case r'privateNote':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.privateNote = valueDes;
          break;
        case r'sessionId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sessionId = valueDes;
          break;
        case r'subjectId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.subjectId = valueDes;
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
  AttendanceDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendanceDtoBuilder();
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

class AttendanceDtoAttendanceEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PRESENT')
  static const AttendanceDtoAttendanceEnum PRESENT = _$attendanceDtoAttendanceEnum_PRESENT;
  @BuiltValueEnumConst(wireName: r'ABSENT')
  static const AttendanceDtoAttendanceEnum ABSENT = _$attendanceDtoAttendanceEnum_ABSENT;
  @BuiltValueEnumConst(wireName: r'LATE')
  static const AttendanceDtoAttendanceEnum LATE = _$attendanceDtoAttendanceEnum_LATE;
  @BuiltValueEnumConst(wireName: r'EXCUSED')
  static const AttendanceDtoAttendanceEnum EXCUSED = _$attendanceDtoAttendanceEnum_EXCUSED;

  static Serializer<AttendanceDtoAttendanceEnum> get serializer => _$attendanceDtoAttendanceEnumSerializer;

  const AttendanceDtoAttendanceEnum._(String name): super(name);

  static BuiltSet<AttendanceDtoAttendanceEnum> get values => _$attendanceDtoAttendanceEnumValues;
  static AttendanceDtoAttendanceEnum valueOf(String name) => _$attendanceDtoAttendanceEnumValueOf(name);
}

