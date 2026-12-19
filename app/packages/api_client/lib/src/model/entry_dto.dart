//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'entry_dto.g.dart';

/// EntryDto
///
/// Properties:
/// * [date] 
/// * [fromIdx] 
/// * [id] 
/// * [kind] 
/// * [label] 
/// * [mistakesNote] 
/// * [privateNote] 
/// * [ratingLabel] 
/// * [ratingLevelId] 
/// * [sessionId] 
/// * [toIdx] 
@BuiltValue()
abstract class EntryDto implements Built<EntryDto, EntryDtoBuilder> {
  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'fromIdx')
  int get fromIdx;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  EntryDtoKindEnum get kind;
  // enum kindEnum {  NEW,  REVISION,  BASELINE,  };

  @BuiltValueField(wireName: r'label')
  String get label;

  @BuiltValueField(wireName: r'mistakesNote')
  String? get mistakesNote;

  @BuiltValueField(wireName: r'privateNote')
  String? get privateNote;

  @BuiltValueField(wireName: r'ratingLabel')
  String? get ratingLabel;

  @BuiltValueField(wireName: r'ratingLevelId')
  String? get ratingLevelId;

  @BuiltValueField(wireName: r'sessionId')
  String? get sessionId;

  @BuiltValueField(wireName: r'toIdx')
  int get toIdx;

  EntryDto._();

  factory EntryDto([void updates(EntryDtoBuilder b)]) = _$EntryDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EntryDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EntryDto> get serializer => _$EntryDtoSerializer();
}

class _$EntryDtoSerializer implements PrimitiveSerializer<EntryDto> {
  @override
  final Iterable<Type> types = const [EntryDto, _$EntryDto];

  @override
  final String wireName = r'EntryDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EntryDto object, {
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
      specifiedType: const FullType(EntryDtoKindEnum),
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
    if (object.privateNote != null) {
      yield r'privateNote';
      yield serializers.serialize(
        object.privateNote,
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
    EntryDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EntryDtoBuilder result,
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
            specifiedType: const FullType(EntryDtoKindEnum),
          ) as EntryDtoKindEnum;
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
        case r'privateNote':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.privateNote = valueDes;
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
  EntryDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EntryDtoBuilder();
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

class EntryDtoKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NEW')
  static const EntryDtoKindEnum NEW = _$entryDtoKindEnum_NEW;
  @BuiltValueEnumConst(wireName: r'REVISION')
  static const EntryDtoKindEnum REVISION = _$entryDtoKindEnum_REVISION;
  @BuiltValueEnumConst(wireName: r'BASELINE')
  static const EntryDtoKindEnum BASELINE = _$entryDtoKindEnum_BASELINE;

  static Serializer<EntryDtoKindEnum> get serializer => _$entryDtoKindEnumSerializer;

  const EntryDtoKindEnum._(String name): super(name);

  static BuiltSet<EntryDtoKindEnum> get values => _$entryDtoKindEnumValues;
  static EntryDtoKindEnum valueOf(String name) => _$entryDtoKindEnumValueOf(name);
}

