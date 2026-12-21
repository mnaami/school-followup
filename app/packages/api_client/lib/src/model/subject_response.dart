//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'subject_response.g.dart';

/// SubjectResponse
///
/// Properties:
/// * [archived] 
/// * [builtIn] 
/// * [code] 
/// * [id] 
/// * [kind] 
/// * [name] 
/// * [nameAr] 
@BuiltValue()
abstract class SubjectResponse implements Built<SubjectResponse, SubjectResponseBuilder> {
  @BuiltValueField(wireName: r'archived')
  bool get archived;

  @BuiltValueField(wireName: r'builtIn')
  bool get builtIn;

  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  SubjectResponseKindEnum get kind;
  // enum kindEnum {  QURAN,  GENERAL,  };

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'nameAr')
  String get nameAr;

  SubjectResponse._();

  factory SubjectResponse([void updates(SubjectResponseBuilder b)]) = _$SubjectResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SubjectResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SubjectResponse> get serializer => _$SubjectResponseSerializer();
}

class _$SubjectResponseSerializer implements PrimitiveSerializer<SubjectResponse> {
  @override
  final Iterable<Type> types = const [SubjectResponse, _$SubjectResponse];

  @override
  final String wireName = r'SubjectResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SubjectResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'archived';
    yield serializers.serialize(
      object.archived,
      specifiedType: const FullType(bool),
    );
    yield r'builtIn';
    yield serializers.serialize(
      object.builtIn,
      specifiedType: const FullType(bool),
    );
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(SubjectResponseKindEnum),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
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
    SubjectResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SubjectResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'archived':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.archived = valueDes;
          break;
        case r'builtIn':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.builtIn = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SubjectResponseKindEnum),
          ) as SubjectResponseKindEnum;
          result.kind = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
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
  SubjectResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SubjectResponseBuilder();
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

class SubjectResponseKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'QURAN')
  static const SubjectResponseKindEnum QURAN = _$subjectResponseKindEnum_QURAN;
  @BuiltValueEnumConst(wireName: r'GENERAL')
  static const SubjectResponseKindEnum GENERAL = _$subjectResponseKindEnum_GENERAL;

  static Serializer<SubjectResponseKindEnum> get serializer => _$subjectResponseKindEnumSerializer;

  const SubjectResponseKindEnum._(String name): super(name);

  static BuiltSet<SubjectResponseKindEnum> get values => _$subjectResponseKindEnumValues;
  static SubjectResponseKindEnum valueOf(String name) => _$subjectResponseKindEnumValueOf(name);
}

