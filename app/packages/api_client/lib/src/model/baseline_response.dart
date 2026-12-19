//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/range.dart';
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'baseline_response.g.dart';

/// BaselineResponse
///
/// Properties:
/// * [date] 
/// * [ranges] 
/// * [studentId] 
@BuiltValue()
abstract class BaselineResponse implements Built<BaselineResponse, BaselineResponseBuilder> {
  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'ranges')
  BuiltList<Range> get ranges;

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  BaselineResponse._();

  factory BaselineResponse([void updates(BaselineResponseBuilder b)]) = _$BaselineResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BaselineResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BaselineResponse> get serializer => _$BaselineResponseSerializer();
}

class _$BaselineResponseSerializer implements PrimitiveSerializer<BaselineResponse> {
  @override
  final Iterable<Type> types = const [BaselineResponse, _$BaselineResponse];

  @override
  final String wireName = r'BaselineResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BaselineResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(Date),
    );
    yield r'ranges';
    yield serializers.serialize(
      object.ranges,
      specifiedType: const FullType(BuiltList, [FullType(Range)]),
    );
    yield r'studentId';
    yield serializers.serialize(
      object.studentId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BaselineResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BaselineResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.date = valueDes;
          break;
        case r'ranges':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Range)]),
          ) as BuiltList<Range>;
          result.ranges.replace(valueDes);
          break;
        case r'studentId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.studentId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BaselineResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BaselineResponseBuilder();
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

