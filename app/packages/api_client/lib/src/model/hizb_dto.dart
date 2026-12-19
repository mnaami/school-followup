//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'hizb_dto.g.dart';

/// HizbDto
///
/// Properties:
/// * [memorizedFraction] 
/// * [needsRevision] 
/// * [number] 
@BuiltValue()
abstract class HizbDto implements Built<HizbDto, HizbDtoBuilder> {
  @BuiltValueField(wireName: r'memorizedFraction')
  double get memorizedFraction;

  @BuiltValueField(wireName: r'needsRevision')
  bool get needsRevision;

  @BuiltValueField(wireName: r'number')
  int get number;

  HizbDto._();

  factory HizbDto([void updates(HizbDtoBuilder b)]) = _$HizbDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(HizbDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<HizbDto> get serializer => _$HizbDtoSerializer();
}

class _$HizbDtoSerializer implements PrimitiveSerializer<HizbDto> {
  @override
  final Iterable<Type> types = const [HizbDto, _$HizbDto];

  @override
  final String wireName = r'HizbDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    HizbDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'memorizedFraction';
    yield serializers.serialize(
      object.memorizedFraction,
      specifiedType: const FullType(double),
    );
    yield r'needsRevision';
    yield serializers.serialize(
      object.needsRevision,
      specifiedType: const FullType(bool),
    );
    yield r'number';
    yield serializers.serialize(
      object.number,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    HizbDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required HizbDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'memorizedFraction':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(double),
          ) as double;
          result.memorizedFraction = valueDes;
          break;
        case r'needsRevision':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.needsRevision = valueDes;
          break;
        case r'number':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.number = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  HizbDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = HizbDtoBuilder();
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

