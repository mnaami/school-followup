//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/home_class_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/follow_up_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'teacher_home.g.dart';

/// TeacherHome
///
/// Properties:
/// * [attendanceRate7d] 
/// * [attendanceRatePrevious7d] 
/// * [classCount] 
/// * [classes] 
/// * [expectedTodayCount] 
/// * [followUp] 
/// * [followUpCount] 
/// * [newHizbThisMonth] 
/// * [recordedTodayCount] 
@BuiltValue()
abstract class TeacherHome implements Built<TeacherHome, TeacherHomeBuilder> {
  @BuiltValueField(wireName: r'attendanceRate7d')
  num? get attendanceRate7d;

  @BuiltValueField(wireName: r'attendanceRatePrevious7d')
  num? get attendanceRatePrevious7d;

  @BuiltValueField(wireName: r'classCount')
  int get classCount;

  @BuiltValueField(wireName: r'classes')
  BuiltList<HomeClassDto> get classes;

  @BuiltValueField(wireName: r'expectedTodayCount')
  int? get expectedTodayCount;

  @BuiltValueField(wireName: r'followUp')
  BuiltList<FollowUpDto> get followUp;

  @BuiltValueField(wireName: r'followUpCount')
  int get followUpCount;

  @BuiltValueField(wireName: r'newHizbThisMonth')
  num get newHizbThisMonth;

  @BuiltValueField(wireName: r'recordedTodayCount')
  int get recordedTodayCount;

  TeacherHome._();

  factory TeacherHome([void updates(TeacherHomeBuilder b)]) = _$TeacherHome;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TeacherHomeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TeacherHome> get serializer => _$TeacherHomeSerializer();
}

class _$TeacherHomeSerializer implements PrimitiveSerializer<TeacherHome> {
  @override
  final Iterable<Type> types = const [TeacherHome, _$TeacherHome];

  @override
  final String wireName = r'TeacherHome';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TeacherHome object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.attendanceRate7d != null) {
      yield r'attendanceRate7d';
      yield serializers.serialize(
        object.attendanceRate7d,
        specifiedType: const FullType.nullable(num),
      );
    }
    if (object.attendanceRatePrevious7d != null) {
      yield r'attendanceRatePrevious7d';
      yield serializers.serialize(
        object.attendanceRatePrevious7d,
        specifiedType: const FullType.nullable(num),
      );
    }
    yield r'classCount';
    yield serializers.serialize(
      object.classCount,
      specifiedType: const FullType(int),
    );
    yield r'classes';
    yield serializers.serialize(
      object.classes,
      specifiedType: const FullType(BuiltList, [FullType(HomeClassDto)]),
    );
    if (object.expectedTodayCount != null) {
      yield r'expectedTodayCount';
      yield serializers.serialize(
        object.expectedTodayCount,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'followUp';
    yield serializers.serialize(
      object.followUp,
      specifiedType: const FullType(BuiltList, [FullType(FollowUpDto)]),
    );
    yield r'followUpCount';
    yield serializers.serialize(
      object.followUpCount,
      specifiedType: const FullType(int),
    );
    yield r'newHizbThisMonth';
    yield serializers.serialize(
      object.newHizbThisMonth,
      specifiedType: const FullType(num),
    );
    yield r'recordedTodayCount';
    yield serializers.serialize(
      object.recordedTodayCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TeacherHome object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TeacherHomeBuilder result,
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
        case r'attendanceRatePrevious7d':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.attendanceRatePrevious7d = valueDes;
          break;
        case r'classCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.classCount = valueDes;
          break;
        case r'classes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(HomeClassDto)]),
          ) as BuiltList<HomeClassDto>;
          result.classes.replace(valueDes);
          break;
        case r'expectedTodayCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.expectedTodayCount = valueDes;
          break;
        case r'followUp':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(FollowUpDto)]),
          ) as BuiltList<FollowUpDto>;
          result.followUp.replace(valueDes);
          break;
        case r'followUpCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.followUpCount = valueDes;
          break;
        case r'newHizbThisMonth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.newHizbThisMonth = valueDes;
          break;
        case r'recordedTodayCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.recordedTodayCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TeacherHome deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TeacherHomeBuilder();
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

