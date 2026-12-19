//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/range.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'baseline_request.g.dart';

/// BaselineRequest
///
/// Properties:
/// * [date] 
/// * [ranges] 
@BuiltValue()
abstract class BaselineRequest implements Built<BaselineRequest, BaselineRequestBuilder> {
  @BuiltValueField(wireName: r'date')
  String? get date;

  @BuiltValueField(wireName: r'ranges')
  BuiltList<Range> get ranges;

  BaselineRequest._();

  factory BaselineRequest([void updates(BaselineRequestBuilder b)]) = _$BaselineRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BaselineRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BaselineRequest> get serializer => _$BaselineRequestSerializer();
}

class _$BaselineRequestSerializer implements PrimitiveSerializer<BaselineRequest> {
  @override
  final Iterable<Type> types = const [BaselineRequest, _$BaselineRequest];

  @override
  final String wireName = r'BaselineRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BaselineRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.date != null) {
      yield r'date';
      yield serializers.serialize(
        object.date,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'ranges';
    yield serializers.serialize(
      object.ranges,
      specifiedType: const FullType(BuiltList, [FullType(Range)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BaselineRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BaselineRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.date = valueDes;
          break;
        case r'ranges':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Range)]),
          ) as BuiltList<Range>;
          result.ranges.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BaselineRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BaselineRequestBuilder();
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

