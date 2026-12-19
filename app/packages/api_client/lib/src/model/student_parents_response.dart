//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/linked_parent_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/pending_parent_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'student_parents_response.g.dart';

/// StudentParentsResponse
///
/// Properties:
/// * [linked] 
/// * [pending] 
@BuiltValue()
abstract class StudentParentsResponse implements Built<StudentParentsResponse, StudentParentsResponseBuilder> {
  @BuiltValueField(wireName: r'linked')
  BuiltList<LinkedParentDto> get linked;

  @BuiltValueField(wireName: r'pending')
  BuiltList<PendingParentDto> get pending;

  StudentParentsResponse._();

  factory StudentParentsResponse([void updates(StudentParentsResponseBuilder b)]) = _$StudentParentsResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StudentParentsResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StudentParentsResponse> get serializer => _$StudentParentsResponseSerializer();
}

class _$StudentParentsResponseSerializer implements PrimitiveSerializer<StudentParentsResponse> {
  @override
  final Iterable<Type> types = const [StudentParentsResponse, _$StudentParentsResponse];

  @override
  final String wireName = r'StudentParentsResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StudentParentsResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'linked';
    yield serializers.serialize(
      object.linked,
      specifiedType: const FullType(BuiltList, [FullType(LinkedParentDto)]),
    );
    yield r'pending';
    yield serializers.serialize(
      object.pending,
      specifiedType: const FullType(BuiltList, [FullType(PendingParentDto)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StudentParentsResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StudentParentsResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'linked':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(LinkedParentDto)]),
          ) as BuiltList<LinkedParentDto>;
          result.linked.replace(valueDes);
          break;
        case r'pending':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PendingParentDto)]),
          ) as BuiltList<PendingParentDto>;
          result.pending.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StudentParentsResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StudentParentsResponseBuilder();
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

