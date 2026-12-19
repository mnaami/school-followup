//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'rating_level_request.g.dart';

/// RatingLevelRequest
///
/// Properties:
/// * [color] 
/// * [countsAsMemorized] 
/// * [flagsRevision] 
/// * [labelAr] 
/// * [rank] 
@BuiltValue()
abstract class RatingLevelRequest implements Built<RatingLevelRequest, RatingLevelRequestBuilder> {
  @BuiltValueField(wireName: r'color')
  String get color;

  @BuiltValueField(wireName: r'countsAsMemorized')
  bool get countsAsMemorized;

  @BuiltValueField(wireName: r'flagsRevision')
  bool get flagsRevision;

  @BuiltValueField(wireName: r'labelAr')
  String get labelAr;

  @BuiltValueField(wireName: r'rank')
  int get rank;

  RatingLevelRequest._();

  factory RatingLevelRequest([void updates(RatingLevelRequestBuilder b)]) = _$RatingLevelRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RatingLevelRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RatingLevelRequest> get serializer => _$RatingLevelRequestSerializer();
}

class _$RatingLevelRequestSerializer implements PrimitiveSerializer<RatingLevelRequest> {
  @override
  final Iterable<Type> types = const [RatingLevelRequest, _$RatingLevelRequest];

  @override
  final String wireName = r'RatingLevelRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RatingLevelRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
    RatingLevelRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RatingLevelRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
  RatingLevelRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RatingLevelRequestBuilder();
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

