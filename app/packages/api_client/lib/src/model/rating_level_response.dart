//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'rating_level_response.g.dart';

/// RatingLevelResponse
///
/// Properties:
/// * [archived] 
/// * [color] 
/// * [countsAsMemorized] 
/// * [flagsRevision] 
/// * [id] 
/// * [label] 
/// * [labelAr] 
/// * [rank] 
@BuiltValue()
abstract class RatingLevelResponse implements Built<RatingLevelResponse, RatingLevelResponseBuilder> {
  @BuiltValueField(wireName: r'archived')
  bool get archived;

  @BuiltValueField(wireName: r'color')
  String get color;

  @BuiltValueField(wireName: r'countsAsMemorized')
  bool get countsAsMemorized;

  @BuiltValueField(wireName: r'flagsRevision')
  bool get flagsRevision;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'label')
  String get label;

  @BuiltValueField(wireName: r'labelAr')
  String get labelAr;

  @BuiltValueField(wireName: r'rank')
  int get rank;

  RatingLevelResponse._();

  factory RatingLevelResponse([void updates(RatingLevelResponseBuilder b)]) = _$RatingLevelResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RatingLevelResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RatingLevelResponse> get serializer => _$RatingLevelResponseSerializer();
}

class _$RatingLevelResponseSerializer implements PrimitiveSerializer<RatingLevelResponse> {
  @override
  final Iterable<Type> types = const [RatingLevelResponse, _$RatingLevelResponse];

  @override
  final String wireName = r'RatingLevelResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RatingLevelResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'archived';
    yield serializers.serialize(
      object.archived,
      specifiedType: const FullType(bool),
    );
    yield r'color';
    yield serializers.serialize(
      object.color,
      specifiedType: const FullType(String),
    );
    yield r'countsAsMemorized';
    yield serializers.serialize(
      object.countsAsMemorized,
      specifiedType: const FullType(bool),
    );
    yield r'flagsRevision';
    yield serializers.serialize(
      object.flagsRevision,
      specifiedType: const FullType(bool),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'label';
    yield serializers.serialize(
      object.label,
      specifiedType: const FullType(String),
    );
    yield r'labelAr';
    yield serializers.serialize(
      object.labelAr,
      specifiedType: const FullType(String),
    );
    yield r'rank';
    yield serializers.serialize(
      object.rank,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RatingLevelResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RatingLevelResponseBuilder result,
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
        case r'color':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.color = valueDes;
          break;
        case r'countsAsMemorized':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.countsAsMemorized = valueDes;
          break;
        case r'flagsRevision':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.flagsRevision = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'label':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.label = valueDes;
          break;
        case r'labelAr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.labelAr = valueDes;
          break;
        case r'rank':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.rank = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RatingLevelResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RatingLevelResponseBuilder();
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

