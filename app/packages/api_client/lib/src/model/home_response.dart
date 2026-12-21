//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/admin_home.dart';
import 'package:api_client/src/model/teacher_home.dart';
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'home_response.g.dart';

/// HomeResponse
///
/// Properties:
/// * [admin] 
/// * [institutionId] 
/// * [institutionName] 
/// * [teacher] 
/// * [today] 
/// * [unreadNotifications] 
@BuiltValue()
abstract class HomeResponse implements Built<HomeResponse, HomeResponseBuilder> {
  @BuiltValueField(wireName: r'admin')
  AdminHome? get admin;

  @BuiltValueField(wireName: r'institutionId')
  String get institutionId;

  @BuiltValueField(wireName: r'institutionName')
  String get institutionName;

  @BuiltValueField(wireName: r'teacher')
  TeacherHome? get teacher;

  @BuiltValueField(wireName: r'today')
  Date get today;

  @BuiltValueField(wireName: r'unreadNotifications')
  int get unreadNotifications;

  HomeResponse._();

  factory HomeResponse([void updates(HomeResponseBuilder b)]) = _$HomeResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(HomeResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<HomeResponse> get serializer => _$HomeResponseSerializer();
}

class _$HomeResponseSerializer implements PrimitiveSerializer<HomeResponse> {
  @override
  final Iterable<Type> types = const [HomeResponse, _$HomeResponse];

  @override
  final String wireName = r'HomeResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    HomeResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.admin != null) {
      yield r'admin';
      yield serializers.serialize(
        object.admin,
        specifiedType: const FullType(AdminHome),
      );
    }
    yield r'institutionId';
    yield serializers.serialize(
      object.institutionId,
      specifiedType: const FullType(String),
    );
    yield r'institutionName';
    yield serializers.serialize(
      object.institutionName,
      specifiedType: const FullType(String),
    );
    if (object.teacher != null) {
      yield r'teacher';
      yield serializers.serialize(
        object.teacher,
        specifiedType: const FullType(TeacherHome),
      );
    }
    yield r'today';
    yield serializers.serialize(
      object.today,
      specifiedType: const FullType(Date),
    );
    yield r'unreadNotifications';
    yield serializers.serialize(
      object.unreadNotifications,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    HomeResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required HomeResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'admin':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AdminHome),
          ) as AdminHome;
          result.admin.replace(valueDes);
          break;
        case r'institutionId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.institutionId = valueDes;
          break;
        case r'institutionName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.institutionName = valueDes;
          break;
        case r'teacher':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(TeacherHome),
          ) as TeacherHome;
          result.teacher.replace(valueDes);
          break;
        case r'today':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.today = valueDes;
          break;
        case r'unreadNotifications':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.unreadNotifications = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  HomeResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = HomeResponseBuilder();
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

