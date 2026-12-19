//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/role.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'institution_summary.g.dart';

/// InstitutionSummary
///
/// Properties:
/// * [id] 
/// * [kind] 
/// * [name] 
/// * [roles] 
@BuiltValue()
abstract class InstitutionSummary implements Built<InstitutionSummary, InstitutionSummaryBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  InstitutionSummaryKindEnum get kind;
  // enum kindEnum {  MOSQUE,  SCHOOL,  OTHER,  };

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'roles')
  BuiltList<Role> get roles;

  InstitutionSummary._();

  factory InstitutionSummary([void updates(InstitutionSummaryBuilder b)]) = _$InstitutionSummary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InstitutionSummaryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InstitutionSummary> get serializer => _$InstitutionSummarySerializer();
}

class _$InstitutionSummarySerializer implements PrimitiveSerializer<InstitutionSummary> {
  @override
  final Iterable<Type> types = const [InstitutionSummary, _$InstitutionSummary];

  @override
  final String wireName = r'InstitutionSummary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InstitutionSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(InstitutionSummaryKindEnum),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'roles';
    yield serializers.serialize(
      object.roles,
      specifiedType: const FullType(BuiltList, [FullType(Role)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    InstitutionSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InstitutionSummaryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
            specifiedType: const FullType(InstitutionSummaryKindEnum),
          ) as InstitutionSummaryKindEnum;
          result.kind = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'roles':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Role)]),
          ) as BuiltList<Role>;
          result.roles.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  InstitutionSummary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InstitutionSummaryBuilder();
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

class InstitutionSummaryKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'MOSQUE')
  static const InstitutionSummaryKindEnum MOSQUE = _$institutionSummaryKindEnum_MOSQUE;
  @BuiltValueEnumConst(wireName: r'SCHOOL')
  static const InstitutionSummaryKindEnum SCHOOL = _$institutionSummaryKindEnum_SCHOOL;
  @BuiltValueEnumConst(wireName: r'OTHER')
  static const InstitutionSummaryKindEnum OTHER = _$institutionSummaryKindEnum_OTHER;

  static Serializer<InstitutionSummaryKindEnum> get serializer => _$institutionSummaryKindEnumSerializer;

  const InstitutionSummaryKindEnum._(String name): super(name);

  static BuiltSet<InstitutionSummaryKindEnum> get values => _$institutionSummaryKindEnumValues;
  static InstitutionSummaryKindEnum valueOf(String name) => _$institutionSummaryKindEnumValueOf(name);
}

