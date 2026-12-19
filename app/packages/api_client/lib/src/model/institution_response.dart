//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'institution_response.g.dart';

/// InstitutionResponse
///
/// Properties:
/// * [city] 
/// * [defaultRiwaya] 
/// * [id] 
/// * [kind] 
/// * [name] 
/// * [revisionIntervalDays] 
/// * [timezone] 
@BuiltValue()
abstract class InstitutionResponse implements Built<InstitutionResponse, InstitutionResponseBuilder> {
  @BuiltValueField(wireName: r'city')
  String? get city;

  @BuiltValueField(wireName: r'defaultRiwaya')
  InstitutionResponseDefaultRiwayaEnum get defaultRiwaya;
  // enum defaultRiwayaEnum {  WARSH,  HAFS,  };

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  InstitutionResponseKindEnum get kind;
  // enum kindEnum {  MOSQUE,  SCHOOL,  OTHER,  };

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'revisionIntervalDays')
  int get revisionIntervalDays;

  @BuiltValueField(wireName: r'timezone')
  String get timezone;

  InstitutionResponse._();

  factory InstitutionResponse([void updates(InstitutionResponseBuilder b)]) = _$InstitutionResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InstitutionResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InstitutionResponse> get serializer => _$InstitutionResponseSerializer();
}

class _$InstitutionResponseSerializer implements PrimitiveSerializer<InstitutionResponse> {
  @override
  final Iterable<Type> types = const [InstitutionResponse, _$InstitutionResponse];

  @override
  final String wireName = r'InstitutionResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InstitutionResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.city != null) {
      yield r'city';
      yield serializers.serialize(
        object.city,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'defaultRiwaya';
    yield serializers.serialize(
      object.defaultRiwaya,
      specifiedType: const FullType(InstitutionResponseDefaultRiwayaEnum),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(InstitutionResponseKindEnum),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'revisionIntervalDays';
    yield serializers.serialize(
      object.revisionIntervalDays,
      specifiedType: const FullType(int),
    );
    yield r'timezone';
    yield serializers.serialize(
      object.timezone,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    InstitutionResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InstitutionResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'city':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.city = valueDes;
          break;
        case r'defaultRiwaya':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(InstitutionResponseDefaultRiwayaEnum),
          ) as InstitutionResponseDefaultRiwayaEnum;
          result.defaultRiwaya = valueDes;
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
            specifiedType: const FullType(InstitutionResponseKindEnum),
          ) as InstitutionResponseKindEnum;
          result.kind = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'revisionIntervalDays':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.revisionIntervalDays = valueDes;
          break;
        case r'timezone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.timezone = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  InstitutionResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InstitutionResponseBuilder();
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

class InstitutionResponseDefaultRiwayaEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'WARSH')
  static const InstitutionResponseDefaultRiwayaEnum WARSH = _$institutionResponseDefaultRiwayaEnum_WARSH;
  @BuiltValueEnumConst(wireName: r'HAFS')
  static const InstitutionResponseDefaultRiwayaEnum HAFS = _$institutionResponseDefaultRiwayaEnum_HAFS;

  static Serializer<InstitutionResponseDefaultRiwayaEnum> get serializer => _$institutionResponseDefaultRiwayaEnumSerializer;

  const InstitutionResponseDefaultRiwayaEnum._(String name): super(name);

  static BuiltSet<InstitutionResponseDefaultRiwayaEnum> get values => _$institutionResponseDefaultRiwayaEnumValues;
  static InstitutionResponseDefaultRiwayaEnum valueOf(String name) => _$institutionResponseDefaultRiwayaEnumValueOf(name);
}

class InstitutionResponseKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'MOSQUE')
  static const InstitutionResponseKindEnum MOSQUE = _$institutionResponseKindEnum_MOSQUE;
  @BuiltValueEnumConst(wireName: r'SCHOOL')
  static const InstitutionResponseKindEnum SCHOOL = _$institutionResponseKindEnum_SCHOOL;
  @BuiltValueEnumConst(wireName: r'OTHER')
  static const InstitutionResponseKindEnum OTHER = _$institutionResponseKindEnum_OTHER;

  static Serializer<InstitutionResponseKindEnum> get serializer => _$institutionResponseKindEnumSerializer;

  const InstitutionResponseKindEnum._(String name): super(name);

  static BuiltSet<InstitutionResponseKindEnum> get values => _$institutionResponseKindEnumValues;
  static InstitutionResponseKindEnum valueOf(String name) => _$institutionResponseKindEnumValueOf(name);
}

