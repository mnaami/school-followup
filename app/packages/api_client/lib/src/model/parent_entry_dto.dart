//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'parent_entry_dto.g.dart';

/// ParentEntryDto
///
/// Properties:
/// * [date] 
/// * [fromIdx] 
/// * [id] 
/// * [kind] 
/// * [label] 
/// * [mistakesNote] 
/// * [ratingLabel] 
/// * [ratingLevelId] 
/// * [sessionId] 
/// * [toIdx] 
@BuiltValue()
abstract class ParentEntryDto implements Built<ParentEntryDto, ParentEntryDtoBuilder> {
  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'fromIdx')
  int get fromIdx;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  ParentEntryDtoKindEnum get kind;
  // enum kindEnum {  NEW,  REVISION,  BASELINE,  };

  @BuiltValueField(wireName: r'label')
  String get label;

  @BuiltValueField(wireName: r'mistakesNote')
  String? get mistakesNote;

  @BuiltValueField(wireName: r'ratingLabel')
  String? get ratingLabel;

  @BuiltValueField(wireName: r'ratingLevelId')
  String? get ratingLevelId;

  @BuiltValueField(wireName: r'sessionId')
  String? get sessionId;

  @BuiltValueField(wireName: r'toIdx')
  int get toIdx;

  ParentEntryDto._();

  factory ParentEntryDto([void updates(ParentEntryDtoBuilder b)]) = _$ParentEntryDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ParentEntryDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ParentEntryDto> get serializer => _$ParentEntryDtoSerializer();
}

class _$ParentEntryDtoSerializer implements PrimitiveSerializer<ParentEntryDto> {
  @override
  final Iterable<Type> types = const [ParentEntryDto, _$ParentEntryDto];

  @override
  final String wireName = r'ParentEntryDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ParentEntryDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(Date),
    );
    yield r'fromIdx';
    yield serializers.serialize(
      object.fromIdx,
      specifiedType: const FullType(int),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(ParentEntryDtoKindEnum),
    );
    yield r'label';
    yield serializers.serialize(
      object.label,
      specifiedType: const FullType(String),
    );
    if (object.mistakesNote != null) {
      yield r'mistakesNote';
      yield serializers.serialize(
        object.mistakesNote,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.ratingLabel != null) {
      yield r'ratingLabel';
      yield serializers.serialize(
        object.ratingLabel,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.ratingLevelId != null) {
      yield r'ratingLevelId';
      yield serializers.serialize(
        object.ratingLevelId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.sessionId != null) {
      yield r'sessionId';
      yield serializers.serialize(
        object.sessionId,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'toIdx';
    yield serializers.serialize(
      object.toIdx,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ParentEntryDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ParentEntryDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.date = valueDes;
          break;
        case r'fromIdx':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.fromIdx = valueDes;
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
            specifiedType: const FullType(ParentEntryDtoKindEnum),
          ) as ParentEntryDtoKindEnum;
          result.kind = valueDes;
          break;
        case r'label':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.label = valueDes;
          break;
        case r'mistakesNote':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.mistakesNote = valueDes;
          break;
        case r'ratingLabel':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.ratingLabel = valueDes;
          break;
        case r'ratingLevelId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.ratingLevelId = valueDes;
          break;
        case r'sessionId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sessionId = valueDes;
          break;
        case r'toIdx':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.toIdx = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ParentEntryDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ParentEntryDtoBuilder();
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

class ParentEntryDtoKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NEW')
  static const ParentEntryDtoKindEnum NEW = _$parentEntryDtoKindEnum_NEW;
  @BuiltValueEnumConst(wireName: r'REVISION')
  static const ParentEntryDtoKindEnum REVISION = _$parentEntryDtoKindEnum_REVISION;
  @BuiltValueEnumConst(wireName: r'BASELINE')
  static const ParentEntryDtoKindEnum BASELINE = _$parentEntryDtoKindEnum_BASELINE;

  static Serializer<ParentEntryDtoKindEnum> get serializer => _$parentEntryDtoKindEnumSerializer;

  const ParentEntryDtoKindEnum._(String name): super(name);

  static BuiltSet<ParentEntryDtoKindEnum> get values => _$parentEntryDtoKindEnumValues;
  static ParentEntryDtoKindEnum valueOf(String name) => _$parentEntryDtoKindEnumValueOf(name);
}

