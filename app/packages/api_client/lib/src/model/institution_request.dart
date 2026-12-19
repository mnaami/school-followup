//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'institution_request.g.dart';

/// InstitutionRequest
///
/// Properties:
/// * [city] 
/// * [defaultRiwaya] 
/// * [kind] 
/// * [name] 
/// * [revisionIntervalDays] 
/// * [timezone] 
@BuiltValue()
abstract class InstitutionRequest implements Built<InstitutionRequest, InstitutionRequestBuilder> {
  @BuiltValueField(wireName: r'city')
  String? get city;

  @BuiltValueField(wireName: r'defaultRiwaya')
  InstitutionRequestDefaultRiwayaEnum? get defaultRiwaya;
  // enum defaultRiwayaEnum {  WARSH,  HAFS,  };

  @BuiltValueField(wireName: r'kind')
  InstitutionRequestKindEnum get kind;
  // enum kindEnum {  MOSQUE,  SCHOOL,  OTHER,  };

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'revisionIntervalDays')
  int? get revisionIntervalDays;

  @BuiltValueField(wireName: r'timezone')
  String? get timezone;

  InstitutionRequest._();

  factory InstitutionRequest([void updates(InstitutionRequestBuilder b)]) = _$InstitutionRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InstitutionRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InstitutionRequest> get serializer => _$InstitutionRequestSerializer();
}

class _$InstitutionRequestSerializer implements PrimitiveSerializer<InstitutionRequest> {
  @override
  final Iterable<Type> types = const [InstitutionRequest, _$InstitutionRequest];

  @override
  final String wireName = r'InstitutionRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InstitutionRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.city != null) {
      yield r'city';
      yield serializers.serialize(
        object.city,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.defaultRiwaya != null) {
      yield r'defaultRiwaya';
      yield serializers.serialize(
        object.defaultRiwaya,
        specifiedType: const FullType.nullable(InstitutionRequestDefaultRiwayaEnum),
      );
    }
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(InstitutionRequestKindEnum),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.revisionIntervalDays != null) {
      yield r'revisionIntervalDays';
      yield serializers.serialize(
        object.revisionIntervalDays,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.timezone != null) {
      yield r'timezone';
      yield serializers.serialize(
        object.timezone,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    InstitutionRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InstitutionRequestBuilder result,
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
            specifiedType: const FullType.nullable(InstitutionRequestDefaultRiwayaEnum),
          ) as InstitutionRequestDefaultRiwayaEnum?;
          if (valueDes == null) continue;
          result.defaultRiwaya = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(InstitutionRequestKindEnum),
          ) as InstitutionRequestKindEnum;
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
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.revisionIntervalDays = valueDes;
          break;
        case r'timezone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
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
  InstitutionRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InstitutionRequestBuilder();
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

class InstitutionRequestDefaultRiwayaEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'WARSH')
  static const InstitutionRequestDefaultRiwayaEnum WARSH = _$institutionRequestDefaultRiwayaEnum_WARSH;
  @BuiltValueEnumConst(wireName: r'HAFS')
  static const InstitutionRequestDefaultRiwayaEnum HAFS = _$institutionRequestDefaultRiwayaEnum_HAFS;

  static Serializer<InstitutionRequestDefaultRiwayaEnum> get serializer => _$institutionRequestDefaultRiwayaEnumSerializer;

  const InstitutionRequestDefaultRiwayaEnum._(String name): super(name);

  static BuiltSet<InstitutionRequestDefaultRiwayaEnum> get values => _$institutionRequestDefaultRiwayaEnumValues;
  static InstitutionRequestDefaultRiwayaEnum valueOf(String name) => _$institutionRequestDefaultRiwayaEnumValueOf(name);
}

class InstitutionRequestKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'MOSQUE')
  static const InstitutionRequestKindEnum MOSQUE = _$institutionRequestKindEnum_MOSQUE;
  @BuiltValueEnumConst(wireName: r'SCHOOL')
  static const InstitutionRequestKindEnum SCHOOL = _$institutionRequestKindEnum_SCHOOL;
  @BuiltValueEnumConst(wireName: r'OTHER')
  static const InstitutionRequestKindEnum OTHER = _$institutionRequestKindEnum_OTHER;

  static Serializer<InstitutionRequestKindEnum> get serializer => _$institutionRequestKindEnumSerializer;

  const InstitutionRequestKindEnum._(String name): super(name);

  static BuiltSet<InstitutionRequestKindEnum> get values => _$institutionRequestKindEnumValues;
  static InstitutionRequestKindEnum valueOf(String name) => _$institutionRequestKindEnumValueOf(name);
}

