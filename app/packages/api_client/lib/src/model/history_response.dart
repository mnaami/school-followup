//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/attendance_dto.dart';
import 'package:api_client/src/model/entry_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'history_response.g.dart';

/// HistoryResponse
///
/// Properties:
/// * [attendance] 
/// * [entries] 
@BuiltValue()
abstract class HistoryResponse implements Built<HistoryResponse, HistoryResponseBuilder> {
  @BuiltValueField(wireName: r'attendance')
  BuiltList<AttendanceDto> get attendance;

  @BuiltValueField(wireName: r'entries')
  BuiltList<EntryDto> get entries;

  HistoryResponse._();

  factory HistoryResponse([void updates(HistoryResponseBuilder b)]) = _$HistoryResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(HistoryResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<HistoryResponse> get serializer => _$HistoryResponseSerializer();
}

class _$HistoryResponseSerializer implements PrimitiveSerializer<HistoryResponse> {
  @override
  final Iterable<Type> types = const [HistoryResponse, _$HistoryResponse];

  @override
  final String wireName = r'HistoryResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    HistoryResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'attendance';
    yield serializers.serialize(
      object.attendance,
      specifiedType: const FullType(BuiltList, [FullType(AttendanceDto)]),
    );
    yield r'entries';
    yield serializers.serialize(
      object.entries,
      specifiedType: const FullType(BuiltList, [FullType(EntryDto)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    HistoryResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required HistoryResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'attendance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AttendanceDto)]),
          ) as BuiltList<AttendanceDto>;
          result.attendance.replace(valueDes);
          break;
        case r'entries':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(EntryDto)]),
          ) as BuiltList<EntryDto>;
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
  HistoryResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = HistoryResponseBuilder();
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

