//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/notification_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'notifications_page.g.dart';

/// NotificationsPage
///
/// Properties:
/// * [items] 
/// * [unreadCount] 
@BuiltValue()
abstract class NotificationsPage implements Built<NotificationsPage, NotificationsPageBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<NotificationDto> get items;

  @BuiltValueField(wireName: r'unreadCount')
  int get unreadCount;

  NotificationsPage._();

  factory NotificationsPage([void updates(NotificationsPageBuilder b)]) = _$NotificationsPage;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NotificationsPageBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NotificationsPage> get serializer => _$NotificationsPageSerializer();
}

class _$NotificationsPageSerializer implements PrimitiveSerializer<NotificationsPage> {
  @override
  final Iterable<Type> types = const [NotificationsPage, _$NotificationsPage];

  @override
  final String wireName = r'NotificationsPage';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NotificationsPage object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(NotificationDto)]),
    );
    yield r'unreadCount';
    yield serializers.serialize(
      object.unreadCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    NotificationsPage object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NotificationsPageBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(NotificationDto)]),
          ) as BuiltList<NotificationDto>;
          result.items.replace(valueDes);
          break;
        case r'unreadCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.unreadCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NotificationsPage deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NotificationsPageBuilder();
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

