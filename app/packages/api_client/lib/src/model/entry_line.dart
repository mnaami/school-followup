//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'entry_line.g.dart';

/// EntryLine
///
/// Properties:
/// * [fromIdx] 
/// * [id] 
/// * [kind] 
/// * [mistakesNote] 
/// * [privateNote] 
/// * [ratingLevelId] 
/// * [toIdx] 
@BuiltValue()
abstract class EntryLine implements Built<EntryLine, EntryLineBuilder> {
  @BuiltValueField(wireName: r'fromIdx')
  int get fromIdx;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  EntryLineKindEnum get kind;
  // enum kindEnum {  NEW,  REVISION,  };

  @BuiltValueField(wireName: r'mistakesNote')
  String? get mistakesNote;

  @BuiltValueField(wireName: r'privateNote')
  String? get privateNote;

  @BuiltValueField(wireName: r'ratingLevelId')
  String get ratingLevelId;

  @BuiltValueField(wireName: r'toIdx')
  int get toIdx;

  EntryLine._();

  factory EntryLine([void updates(EntryLineBuilder b)]) = _$EntryLine;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EntryLineBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EntryLine> get serializer => _$EntryLineSerializer();
}

class _$EntryLineSerializer implements PrimitiveSerializer<EntryLine> {
  @override
  final Iterable<Type> types = const [EntryLine, _$EntryLine];

  @override
  final String wireName = r'EntryLine';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EntryLine object, {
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
      specifiedType: const FullType(EntryLineKindEnum),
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
    yield r'ratingLevelId';
    yield serializers.serialize(
      object.ratingLevelId,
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
    EntryLine object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EntryLineBuilder result,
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
            specifiedType: const FullType(EntryLineKindEnum),
          ) as EntryLineKindEnum;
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
            specifiedType: const FullType(String),
          ) as String;
          result.ratingLevelId = valueDes;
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
  EntryLine deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EntryLineBuilder();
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

class EntryLineKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NEW')
  static const EntryLineKindEnum NEW = _$entryLineKindEnum_NEW;
  @BuiltValueEnumConst(wireName: r'REVISION')
  static const EntryLineKindEnum REVISION = _$entryLineKindEnum_REVISION;

  static Serializer<EntryLineKindEnum> get serializer => _$entryLineKindEnumSerializer;

  const EntryLineKindEnum._(String name): super(name);

  static BuiltSet<EntryLineKindEnum> get values => _$entryLineKindEnumValues;
  static EntryLineKindEnum valueOf(String name) => _$entryLineKindEnumValueOf(name);
}

