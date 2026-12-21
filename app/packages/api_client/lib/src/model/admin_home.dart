//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/stale_class_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_home.g.dart';

/// AdminHome
///
/// Properties:
/// * [attendanceRate7d] 
/// * [classCount] 
/// * [pendingInvitations] 
/// * [sessionsLast7Days] 
/// * [staleClasses] 
/// * [studentCount] 
@BuiltValue()
abstract class AdminHome implements Built<AdminHome, AdminHomeBuilder> {
  @BuiltValueField(wireName: r'attendanceRate7d')
  num? get attendanceRate7d;

  @BuiltValueField(wireName: r'classCount')
  int get classCount;

  @BuiltValueField(wireName: r'pendingInvitations')
  int get pendingInvitations;

  @BuiltValueField(wireName: r'sessionsLast7Days')
  int get sessionsLast7Days;

  @BuiltValueField(wireName: r'staleClasses')
  BuiltList<StaleClassDto> get staleClasses;

  @BuiltValueField(wireName: r'studentCount')
  int get studentCount;

  AdminHome._();

  factory AdminHome([void updates(AdminHomeBuilder b)]) = _$AdminHome;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminHomeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminHome> get serializer => _$AdminHomeSerializer();
}

class _$AdminHomeSerializer implements PrimitiveSerializer<AdminHome> {
  @override
  final Iterable<Type> types = const [AdminHome, _$AdminHome];

  @override
  final String wireName = r'AdminHome';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminHome object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.attendanceRate7d != null) {
      yield r'attendanceRate7d';
      yield serializers.serialize(
        object.attendanceRate7d,
        specifiedType: const FullType.nullable(num),
      );
    }
    yield r'classCount';
    yield serializers.serialize(
      object.classCount,
      specifiedType: const FullType(int),
    );
    yield r'pendingInvitations';
    yield serializers.serialize(
      object.pendingInvitations,
      specifiedType: const FullType(int),
    );
    yield r'sessionsLast7Days';
    yield serializers.serialize(
      object.sessionsLast7Days,
      specifiedType: const FullType(int),
    );
    yield r'staleClasses';
    yield serializers.serialize(
      object.staleClasses,
      specifiedType: const FullType(BuiltList, [FullType(StaleClassDto)]),
    );
    yield r'studentCount';
    yield serializers.serialize(
      object.studentCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminHome object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminHomeBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'attendanceRate7d':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.attendanceRate7d = valueDes;
          break;
        case r'classCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.classCount = valueDes;
          break;
        case r'pendingInvitations':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.pendingInvitations = valueDes;
          break;
        case r'sessionsLast7Days':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.sessionsLast7Days = valueDes;
          break;
        case r'staleClasses':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(StaleClassDto)]),
          ) as BuiltList<StaleClassDto>;
          result.staleClasses.replace(valueDes);
          break;
        case r'studentCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.studentCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminHome deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminHomeBuilder();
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

