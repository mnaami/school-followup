//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'enrollment_response.g.dart';

/// EnrollmentResponse
///
/// Properties:
/// * [classId] 
/// * [endDate] 
/// * [id] 
/// * [startDate] 
@BuiltValue()
abstract class EnrollmentResponse implements Built<EnrollmentResponse, EnrollmentResponseBuilder> {
  @BuiltValueField(wireName: r'classId')
  String get classId;

  @BuiltValueField(wireName: r'endDate')
  Date? get endDate;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'startDate')
  Date get startDate;

  EnrollmentResponse._();

  factory EnrollmentResponse([void updates(EnrollmentResponseBuilder b)]) = _$EnrollmentResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EnrollmentResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EnrollmentResponse> get serializer => _$EnrollmentResponseSerializer();
}

class _$EnrollmentResponseSerializer implements PrimitiveSerializer<EnrollmentResponse> {
  @override
  final Iterable<Type> types = const [EnrollmentResponse, _$EnrollmentResponse];

  @override
  final String wireName = r'EnrollmentResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EnrollmentResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'classId';
    yield serializers.serialize(
      object.classId,
      specifiedType: const FullType(String),
    );
    if (object.endDate != null) {
      yield r'endDate';
      yield serializers.serialize(
        object.endDate,
        specifiedType: const FullType.nullable(Date),
      );
    }
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'startDate';
    yield serializers.serialize(
      object.startDate,
      specifiedType: const FullType(Date),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    EnrollmentResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EnrollmentResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'classId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.classId = valueDes;
          break;
        case r'endDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.endDate = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'startDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.startDate = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EnrollmentResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EnrollmentResponseBuilder();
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

