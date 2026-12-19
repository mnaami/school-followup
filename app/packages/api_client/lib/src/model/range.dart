//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'range.g.dart';

/// Range
///
/// Properties:
/// * [fromIdx] 
/// * [toIdx] 
@BuiltValue()
abstract class Range implements Built<Range, RangeBuilder> {
  @BuiltValueField(wireName: r'fromIdx')
  int get fromIdx;

  @BuiltValueField(wireName: r'toIdx')
  int get toIdx;

  Range._();

  factory Range([void updates(RangeBuilder b)]) = _$Range;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RangeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Range> get serializer => _$RangeSerializer();
}

class _$RangeSerializer implements PrimitiveSerializer<Range> {
  @override
  final Iterable<Type> types = const [Range, _$Range];

  @override
  final String wireName = r'Range';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Range object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'fromIdx';
    yield serializers.serialize(
      object.fromIdx,
      specifiedType: const FullType(int),
    );
    yield r'toIdx';
    yield serializers.serialize(
      object.toIdx,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Range object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RangeBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'fromIdx':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.fromIdx = valueDes;
          break;
        case r'toIdx':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.toIdx = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Range deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RangeBuilder();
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

