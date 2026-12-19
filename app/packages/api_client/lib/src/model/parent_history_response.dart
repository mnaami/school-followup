//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/parent_entry_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'parent_history_response.g.dart';

/// ParentHistoryResponse
///
/// Properties:
/// * [entries] 
@BuiltValue()
abstract class ParentHistoryResponse implements Built<ParentHistoryResponse, ParentHistoryResponseBuilder> {
  @BuiltValueField(wireName: r'entries')
  BuiltList<ParentEntryDto> get entries;

  ParentHistoryResponse._();

  factory ParentHistoryResponse([void updates(ParentHistoryResponseBuilder b)]) = _$ParentHistoryResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ParentHistoryResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ParentHistoryResponse> get serializer => _$ParentHistoryResponseSerializer();
}

class _$ParentHistoryResponseSerializer implements PrimitiveSerializer<ParentHistoryResponse> {
  @override
  final Iterable<Type> types = const [ParentHistoryResponse, _$ParentHistoryResponse];

  @override
  final String wireName = r'ParentHistoryResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ParentHistoryResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'entries';
    yield serializers.serialize(
      object.entries,
      specifiedType: const FullType(BuiltList, [FullType(ParentEntryDto)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ParentHistoryResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ParentHistoryResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'entries':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ParentEntryDto)]),
          ) as BuiltList<ParentEntryDto>;
          result.entries.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ParentHistoryResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ParentHistoryResponseBuilder();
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

