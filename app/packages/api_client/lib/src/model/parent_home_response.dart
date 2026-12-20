//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/notification_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/child_card_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'parent_home_response.g.dart';

/// ParentHomeResponse
///
/// Properties:
/// * [children] 
/// * [latestNotifications] 
/// * [unreadNotifications] 
@BuiltValue()
abstract class ParentHomeResponse implements Built<ParentHomeResponse, ParentHomeResponseBuilder> {
  @BuiltValueField(wireName: r'children')
  BuiltList<ChildCardDto> get children;

  @BuiltValueField(wireName: r'latestNotifications')
  BuiltList<NotificationDto> get latestNotifications;

  @BuiltValueField(wireName: r'unreadNotifications')
  int get unreadNotifications;

  ParentHomeResponse._();

  factory ParentHomeResponse([void updates(ParentHomeResponseBuilder b)]) = _$ParentHomeResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ParentHomeResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ParentHomeResponse> get serializer => _$ParentHomeResponseSerializer();
}

class _$ParentHomeResponseSerializer implements PrimitiveSerializer<ParentHomeResponse> {
  @override
  final Iterable<Type> types = const [ParentHomeResponse, _$ParentHomeResponse];

  @override
  final String wireName = r'ParentHomeResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ParentHomeResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'children';
    yield serializers.serialize(
      object.children,
      specifiedType: const FullType(BuiltList, [FullType(ChildCardDto)]),
    );
    yield r'latestNotifications';
    yield serializers.serialize(
      object.latestNotifications,
      specifiedType: const FullType(BuiltList, [FullType(NotificationDto)]),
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
    ParentHomeResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ParentHomeResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'children':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ChildCardDto)]),
          ) as BuiltList<ChildCardDto>;
          result.children.replace(valueDes);
          break;
        case r'latestNotifications':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(NotificationDto)]),
          ) as BuiltList<NotificationDto>;
          result.latestNotifications.replace(valueDes);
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
  ParentHomeResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ParentHomeResponseBuilder();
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

