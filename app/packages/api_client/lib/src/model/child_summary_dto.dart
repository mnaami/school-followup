//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/labeled_range.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'child_summary_dto.g.dart';

/// ChildSummaryDto
///
/// Properties:
/// * [className] 
/// * [firstName] 
/// * [institutionId] 
/// * [institutionName] 
/// * [lastName] 
/// * [percent] 
/// * [reached] 
/// * [relation] 
/// * [riwaya] 
/// * [studentId] 
@BuiltValue()
abstract class ChildSummaryDto implements Built<ChildSummaryDto, ChildSummaryDtoBuilder> {
  @BuiltValueField(wireName: r'className')
  String? get className;

  @BuiltValueField(wireName: r'firstName')
  String get firstName;

  @BuiltValueField(wireName: r'institutionId')
  String get institutionId;

  @BuiltValueField(wireName: r'institutionName')
  String get institutionName;

  @BuiltValueField(wireName: r'lastName')
  String get lastName;

  @BuiltValueField(wireName: r'percent')
  double get percent;

  @BuiltValueField(wireName: r'reached')
  LabeledRange? get reached;

  @BuiltValueField(wireName: r'relation')
  ChildSummaryDtoRelationEnum get relation;
  // enum relationEnum {  FATHER,  MOTHER,  GUARDIAN,  };

  @BuiltValueField(wireName: r'riwaya')
  ChildSummaryDtoRiwayaEnum get riwaya;
  // enum riwayaEnum {  WARSH,  HAFS,  };

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  ChildSummaryDto._();

  factory ChildSummaryDto([void updates(ChildSummaryDtoBuilder b)]) = _$ChildSummaryDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ChildSummaryDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ChildSummaryDto> get serializer => _$ChildSummaryDtoSerializer();
}

class _$ChildSummaryDtoSerializer implements PrimitiveSerializer<ChildSummaryDto> {
  @override
  final Iterable<Type> types = const [ChildSummaryDto, _$ChildSummaryDto];

  @override
  final String wireName = r'ChildSummaryDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ChildSummaryDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.className != null) {
      yield r'className';
      yield serializers.serialize(
        object.className,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'firstName';
    yield serializers.serialize(
      object.firstName,
      specifiedType: const FullType(String),
    );
    yield r'institutionId';
    yield serializers.serialize(
      object.institutionId,
      specifiedType: const FullType(String),
    );
    yield r'institutionName';
    yield serializers.serialize(
      object.institutionName,
      specifiedType: const FullType(String),
    );
    yield r'lastName';
    yield serializers.serialize(
      object.lastName,
      specifiedType: const FullType(String),
    );
    yield r'percent';
    yield serializers.serialize(
      object.percent,
      specifiedType: const FullType(double),
    );
    if (object.reached != null) {
      yield r'reached';
      yield serializers.serialize(
        object.reached,
        specifiedType: const FullType(LabeledRange),
      );
    }
    yield r'relation';
    yield serializers.serialize(
      object.relation,
      specifiedType: const FullType(ChildSummaryDtoRelationEnum),
    );
    yield r'riwaya';
    yield serializers.serialize(
      object.riwaya,
      specifiedType: const FullType(ChildSummaryDtoRiwayaEnum),
    );
    yield r'studentId';
    yield serializers.serialize(
      object.studentId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ChildSummaryDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ChildSummaryDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'className':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.className = valueDes;
          break;
        case r'firstName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.firstName = valueDes;
          break;
        case r'institutionId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.institutionId = valueDes;
          break;
        case r'institutionName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.institutionName = valueDes;
          break;
        case r'lastName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.lastName = valueDes;
          break;
        case r'percent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(double),
          ) as double;
          result.percent = valueDes;
          break;
        case r'reached':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LabeledRange),
          ) as LabeledRange;
          result.reached.replace(valueDes);
          break;
        case r'relation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ChildSummaryDtoRelationEnum),
          ) as ChildSummaryDtoRelationEnum;
          result.relation = valueDes;
          break;
        case r'riwaya':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ChildSummaryDtoRiwayaEnum),
          ) as ChildSummaryDtoRiwayaEnum;
          result.riwaya = valueDes;
          break;
        case r'studentId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.studentId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ChildSummaryDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ChildSummaryDtoBuilder();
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

class ChildSummaryDtoRelationEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'FATHER')
  static const ChildSummaryDtoRelationEnum FATHER = _$childSummaryDtoRelationEnum_FATHER;
  @BuiltValueEnumConst(wireName: r'MOTHER')
  static const ChildSummaryDtoRelationEnum MOTHER = _$childSummaryDtoRelationEnum_MOTHER;
  @BuiltValueEnumConst(wireName: r'GUARDIAN')
  static const ChildSummaryDtoRelationEnum GUARDIAN = _$childSummaryDtoRelationEnum_GUARDIAN;

  static Serializer<ChildSummaryDtoRelationEnum> get serializer => _$childSummaryDtoRelationEnumSerializer;

  const ChildSummaryDtoRelationEnum._(String name): super(name);

  static BuiltSet<ChildSummaryDtoRelationEnum> get values => _$childSummaryDtoRelationEnumValues;
  static ChildSummaryDtoRelationEnum valueOf(String name) => _$childSummaryDtoRelationEnumValueOf(name);
}

class ChildSummaryDtoRiwayaEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'WARSH')
  static const ChildSummaryDtoRiwayaEnum WARSH = _$childSummaryDtoRiwayaEnum_WARSH;
  @BuiltValueEnumConst(wireName: r'HAFS')
  static const ChildSummaryDtoRiwayaEnum HAFS = _$childSummaryDtoRiwayaEnum_HAFS;

  static Serializer<ChildSummaryDtoRiwayaEnum> get serializer => _$childSummaryDtoRiwayaEnumSerializer;

  const ChildSummaryDtoRiwayaEnum._(String name): super(name);

  static BuiltSet<ChildSummaryDtoRiwayaEnum> get values => _$childSummaryDtoRiwayaEnumValues;
  static ChildSummaryDtoRiwayaEnum valueOf(String name) => _$childSummaryDtoRiwayaEnumValueOf(name);
}

