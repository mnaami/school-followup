//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'parent_attendance_dto.g.dart';

/// ParentAttendanceDto
///
/// Properties:
/// * [attendance] 
/// * [date] 
/// * [sessionId] 
/// * [subjectName] 
/// * [teacherNote] 
@BuiltValue()
abstract class ParentAttendanceDto implements Built<ParentAttendanceDto, ParentAttendanceDtoBuilder> {
  @BuiltValueField(wireName: r'attendance')
  ParentAttendanceDtoAttendanceEnum get attendance;
  // enum attendanceEnum {  PRESENT,  ABSENT,  LATE,  EXCUSED,  };

  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'sessionId')
  String get sessionId;

  @BuiltValueField(wireName: r'subjectName')
  String get subjectName;

  @BuiltValueField(wireName: r'teacherNote')
  String? get teacherNote;

  ParentAttendanceDto._();

  factory ParentAttendanceDto([void updates(ParentAttendanceDtoBuilder b)]) = _$ParentAttendanceDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ParentAttendanceDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ParentAttendanceDto> get serializer => _$ParentAttendanceDtoSerializer();
}

class _$ParentAttendanceDtoSerializer implements PrimitiveSerializer<ParentAttendanceDto> {
  @override
  final Iterable<Type> types = const [ParentAttendanceDto, _$ParentAttendanceDto];

  @override
  final String wireName = r'ParentAttendanceDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ParentAttendanceDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'attendance';
    yield serializers.serialize(
      object.attendance,
      specifiedType: const FullType(ParentAttendanceDtoAttendanceEnum),
    );
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(Date),
    );
    yield r'sessionId';
    yield serializers.serialize(
      object.sessionId,
      specifiedType: const FullType(String),
    );
    yield r'subjectName';
    yield serializers.serialize(
      object.subjectName,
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
    ParentAttendanceDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ParentAttendanceDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'attendance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ParentAttendanceDtoAttendanceEnum),
          ) as ParentAttendanceDtoAttendanceEnum;
          result.attendance = valueDes;
          break;
        case r'date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.date = valueDes;
          break;
        case r'sessionId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sessionId = valueDes;
          break;
        case r'subjectName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.subjectName = valueDes;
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
  ParentAttendanceDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ParentAttendanceDtoBuilder();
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

class ParentAttendanceDtoAttendanceEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PRESENT')
  static const ParentAttendanceDtoAttendanceEnum PRESENT = _$parentAttendanceDtoAttendanceEnum_PRESENT;
  @BuiltValueEnumConst(wireName: r'ABSENT')
  static const ParentAttendanceDtoAttendanceEnum ABSENT = _$parentAttendanceDtoAttendanceEnum_ABSENT;
  @BuiltValueEnumConst(wireName: r'LATE')
  static const ParentAttendanceDtoAttendanceEnum LATE = _$parentAttendanceDtoAttendanceEnum_LATE;
  @BuiltValueEnumConst(wireName: r'EXCUSED')
  static const ParentAttendanceDtoAttendanceEnum EXCUSED = _$parentAttendanceDtoAttendanceEnum_EXCUSED;

  static Serializer<ParentAttendanceDtoAttendanceEnum> get serializer => _$parentAttendanceDtoAttendanceEnumSerializer;

  const ParentAttendanceDtoAttendanceEnum._(String name): super(name);

  static BuiltSet<ParentAttendanceDtoAttendanceEnum> get values => _$parentAttendanceDtoAttendanceEnumValues;
  static ParentAttendanceDtoAttendanceEnum valueOf(String name) => _$parentAttendanceDtoAttendanceEnumValueOf(name);
}

