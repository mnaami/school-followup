//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'subject_create_request.g.dart';

/// SubjectCreateRequest
///
/// Properties:
/// * [kind] 
/// * [nameAr] 
@BuiltValue()
abstract class SubjectCreateRequest implements Built<SubjectCreateRequest, SubjectCreateRequestBuilder> {
  @BuiltValueField(wireName: r'kind')
  SubjectCreateRequestKindEnum get kind;
  // enum kindEnum {  QURAN,  GENERAL,  };

  @BuiltValueField(wireName: r'nameAr')
  String get nameAr;

  SubjectCreateRequest._();

  factory SubjectCreateRequest([void updates(SubjectCreateRequestBuilder b)]) = _$SubjectCreateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SubjectCreateRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SubjectCreateRequest> get serializer => _$SubjectCreateRequestSerializer();
}

class _$SubjectCreateRequestSerializer implements PrimitiveSerializer<SubjectCreateRequest> {
  @override
  final Iterable<Type> types = const [SubjectCreateRequest, _$SubjectCreateRequest];

  @override
  final String wireName = r'SubjectCreateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SubjectCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(SubjectCreateRequestKindEnum),
    );
    yield r'nameAr';
    yield serializers.serialize(
      object.nameAr,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SubjectCreateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SubjectCreateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SubjectCreateRequestKindEnum),
          ) as SubjectCreateRequestKindEnum;
          result.kind = valueDes;
          break;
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
  SubjectCreateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SubjectCreateRequestBuilder();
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

class SubjectCreateRequestKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'QURAN')
  static const SubjectCreateRequestKindEnum QURAN = _$subjectCreateRequestKindEnum_QURAN;
  @BuiltValueEnumConst(wireName: r'GENERAL')
  static const SubjectCreateRequestKindEnum GENERAL = _$subjectCreateRequestKindEnum_GENERAL;

  static Serializer<SubjectCreateRequestKindEnum> get serializer => _$subjectCreateRequestKindEnumSerializer;

  const SubjectCreateRequestKindEnum._(String name): super(name);

  static BuiltSet<SubjectCreateRequestKindEnum> get values => _$subjectCreateRequestKindEnumValues;
  static SubjectCreateRequestKindEnum valueOf(String name) => _$subjectCreateRequestKindEnumValueOf(name);
}

