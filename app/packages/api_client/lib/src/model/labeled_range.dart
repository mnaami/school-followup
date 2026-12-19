//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'labeled_range.g.dart';

/// LabeledRange
///
/// Properties:
/// * [fromIdx] 
/// * [label] 
/// * [toIdx] 
@BuiltValue()
abstract class LabeledRange implements Built<LabeledRange, LabeledRangeBuilder> {
  @BuiltValueField(wireName: r'fromIdx')
  int get fromIdx;

  @BuiltValueField(wireName: r'label')
  String get label;

  @BuiltValueField(wireName: r'toIdx')
  int get toIdx;

  LabeledRange._();

  factory LabeledRange([void updates(LabeledRangeBuilder b)]) = _$LabeledRange;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LabeledRangeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LabeledRange> get serializer => _$LabeledRangeSerializer();
}

class _$LabeledRangeSerializer implements PrimitiveSerializer<LabeledRange> {
  @override
  final Iterable<Type> types = const [LabeledRange, _$LabeledRange];

  @override
  final String wireName = r'LabeledRange';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LabeledRange object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'fromIdx';
    yield serializers.serialize(
      object.fromIdx,
      specifiedType: const FullType(int),
    );
    yield r'label';
    yield serializers.serialize(
      object.label,
      specifiedType: const FullType(String),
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
    LabeledRange object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LabeledRangeBuilder result,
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
        case r'label':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.label = valueDes;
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
  LabeledRange deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LabeledRangeBuilder();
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

