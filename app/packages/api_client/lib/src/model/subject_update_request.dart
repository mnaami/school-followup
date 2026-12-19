//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'subject_update_request.g.dart';

/// SubjectUpdateRequest
///
/// Properties:
/// * [nameAr] 
@BuiltValue()
abstract class SubjectUpdateRequest implements Built<SubjectUpdateRequest, SubjectUpdateRequestBuilder> {
  @BuiltValueField(wireName: r'nameAr')
  String get nameAr;

  SubjectUpdateRequest._();

  factory SubjectUpdateRequest([void updates(SubjectUpdateRequestBuilder b)]) = _$SubjectUpdateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SubjectUpdateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SubjectUpdateRequest> get serializer => _$SubjectUpdateRequestSerializer();
}

class _$SubjectUpdateRequestSerializer implements PrimitiveSerializer<SubjectUpdateRequest> {
  @override
  final Iterable<Type> types = const [SubjectUpdateRequest, _$SubjectUpdateRequest];

  @override
  final String wireName = r'SubjectUpdateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SubjectUpdateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'nameAr';
    yield serializers.serialize(
      object.nameAr,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SubjectUpdateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SubjectUpdateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'nameAr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.nameAr = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SubjectUpdateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SubjectUpdateRequestBuilder();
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

