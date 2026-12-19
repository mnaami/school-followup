//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/student_line.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'session_command.g.dart';

/// SessionCommand
///
/// Properties:
/// * [classId] 
/// * [date] 
/// * [note] 
/// * [students] 
/// * [subjectId] 
@BuiltValue()
abstract class SessionCommand implements Built<SessionCommand, SessionCommandBuilder> {
  @BuiltValueField(wireName: r'classId')
  String get classId;

  @BuiltValueField(wireName: r'date')
  String get date;

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'students')
  BuiltList<StudentLine> get students;

  @BuiltValueField(wireName: r'subjectId')
  String get subjectId;

  SessionCommand._();

  factory SessionCommand([void updates(SessionCommandBuilder b)]) = _$SessionCommand;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SessionCommandBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SessionCommand> get serializer => _$SessionCommandSerializer();
}

class _$SessionCommandSerializer implements PrimitiveSerializer<SessionCommand> {
  @override
  final Iterable<Type> types = const [SessionCommand, _$SessionCommand];

  @override
  final String wireName = r'SessionCommand';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SessionCommand object, {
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
      specifiedType: const FullType(String),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'students';
    yield serializers.serialize(
      object.students,
      specifiedType: const FullType(BuiltList, [FullType(StudentLine)]),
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
    SessionCommand object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SessionCommandBuilder result,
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
            specifiedType: const FullType(String),
          ) as String;
          result.date = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'students':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(StudentLine)]),
          ) as BuiltList<StudentLine>;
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
  SessionCommand deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SessionCommandBuilder();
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

