//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'entry_response.g.dart';

/// EntryResponse
///
/// Properties:
/// * [fromIdx] 
/// * [id] 
/// * [kind] 
/// * [mistakesNote] 
/// * [privateNote] 
/// * [ratingLevelId] 
/// * [recordedAt] 
/// * [recordedBy] 
/// * [toIdx] 
@BuiltValue()
abstract class EntryResponse implements Built<EntryResponse, EntryResponseBuilder> {
  @BuiltValueField(wireName: r'fromIdx')
  int get fromIdx;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  EntryResponseKindEnum get kind;
  // enum kindEnum {  NEW,  REVISION,  BASELINE,  };

  @BuiltValueField(wireName: r'mistakesNote')
  String? get mistakesNote;

  @BuiltValueField(wireName: r'privateNote')
  String? get privateNote;

  @BuiltValueField(wireName: r'ratingLevelId')
  String? get ratingLevelId;

  @BuiltValueField(wireName: r'recordedAt')
  DateTime get recordedAt;

  @BuiltValueField(wireName: r'recordedBy')
  String get recordedBy;

  @BuiltValueField(wireName: r'toIdx')
  int get toIdx;

  EntryResponse._();

  factory EntryResponse([void updates(EntryResponseBuilder b)]) = _$EntryResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EntryResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EntryResponse> get serializer => _$EntryResponseSerializer();
}

class _$EntryResponseSerializer implements PrimitiveSerializer<EntryResponse> {
  @override
  final Iterable<Type> types = const [EntryResponse, _$EntryResponse];

  @override
  final String wireName = r'EntryResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EntryResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
      specifiedType: const FullType(EntryResponseKindEnum),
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
    if (object.ratingLevelId != null) {
      yield r'ratingLevelId';
      yield serializers.serialize(
        object.ratingLevelId,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'recordedAt';
    yield serializers.serialize(
      object.recordedAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'recordedBy';
    yield serializers.serialize(
      object.recordedBy,
      specifiedType: const FullType(String),
    );
    yield r'toIdx';
    yield serializers.serialize(
      object.toIdx,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    EntryResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EntryResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
            specifiedType: const FullType(EntryResponseKindEnum),
          ) as EntryResponseKindEnum;
          result.kind = valueDes;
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
        case r'ratingLevelId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.ratingLevelId = valueDes;
          break;
        case r'recordedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.recordedAt = valueDes;
          break;
        case r'recordedBy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.recordedBy = valueDes;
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
  EntryResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EntryResponseBuilder();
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

class EntryResponseKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NEW')
  static const EntryResponseKindEnum NEW = _$entryResponseKindEnum_NEW;
  @BuiltValueEnumConst(wireName: r'REVISION')
  static const EntryResponseKindEnum REVISION = _$entryResponseKindEnum_REVISION;
  @BuiltValueEnumConst(wireName: r'BASELINE')
  static const EntryResponseKindEnum BASELINE = _$entryResponseKindEnum_BASELINE;

  static Serializer<EntryResponseKindEnum> get serializer => _$entryResponseKindEnumSerializer;

  const EntryResponseKindEnum._(String name): super(name);

  static BuiltSet<EntryResponseKindEnum> get values => _$entryResponseKindEnumValues;
  static EntryResponseKindEnum valueOf(String name) => _$entryResponseKindEnumValueOf(name);
}

