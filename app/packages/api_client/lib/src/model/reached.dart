//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reached.g.dart';

/// Reached
///
/// Properties:
/// * [label] 
@BuiltValue()
abstract class Reached implements Built<Reached, ReachedBuilder> {
  @BuiltValueField(wireName: r'label')
  String get label;

  Reached._();

  factory Reached([void updates(ReachedBuilder b)]) = _$Reached;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReachedBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Reached> get serializer => _$ReachedSerializer();
}

class _$ReachedSerializer implements PrimitiveSerializer<Reached> {
  @override
  final Iterable<Type> types = const [Reached, _$Reached];

  @override
  final String wireName = r'Reached';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Reached object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'label';
    yield serializers.serialize(
      object.label,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Reached object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReachedBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'label':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.label = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Reached deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReachedBuilder();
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

