//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'surah_dto.g.dart';

/// SurahDto
///
/// Properties:
/// * [ayahCount] 
/// * [firstIdx] 
/// * [lastIdx] 
/// * [nameAr] 
/// * [nameLatin] 
/// * [number] 
/// * [revelation] 
@BuiltValue()
abstract class SurahDto implements Built<SurahDto, SurahDtoBuilder> {
  @BuiltValueField(wireName: r'ayahCount')
  int get ayahCount;

  @BuiltValueField(wireName: r'firstIdx')
  int get firstIdx;

  @BuiltValueField(wireName: r'lastIdx')
  int get lastIdx;

  @BuiltValueField(wireName: r'nameAr')
  String get nameAr;

  @BuiltValueField(wireName: r'nameLatin')
  String get nameLatin;

  @BuiltValueField(wireName: r'number')
  int get number;

  @BuiltValueField(wireName: r'revelation')
  String get revelation;

  SurahDto._();

  factory SurahDto([void updates(SurahDtoBuilder b)]) = _$SurahDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SurahDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SurahDto> get serializer => _$SurahDtoSerializer();
}

class _$SurahDtoSerializer implements PrimitiveSerializer<SurahDto> {
  @override
  final Iterable<Type> types = const [SurahDto, _$SurahDto];

  @override
  final String wireName = r'SurahDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SurahDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'ayahCount';
    yield serializers.serialize(
      object.ayahCount,
      specifiedType: const FullType(int),
    );
    yield r'firstIdx';
    yield serializers.serialize(
      object.firstIdx,
      specifiedType: const FullType(int),
    );
    yield r'lastIdx';
    yield serializers.serialize(
      object.lastIdx,
      specifiedType: const FullType(int),
    );
    yield r'nameAr';
    yield serializers.serialize(
      object.nameAr,
      specifiedType: const FullType(String),
    );
    yield r'nameLatin';
    yield serializers.serialize(
      object.nameLatin,
      specifiedType: const FullType(String),
    );
    yield r'number';
    yield serializers.serialize(
      object.number,
      specifiedType: const FullType(int),
    );
    yield r'revelation';
    yield serializers.serialize(
      object.revelation,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SurahDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SurahDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'ayahCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.ayahCount = valueDes;
          break;
        case r'firstIdx':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.firstIdx = valueDes;
          break;
        case r'lastIdx':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.lastIdx = valueDes;
          break;
        case r'nameAr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.nameAr = valueDes;
          break;
        case r'nameLatin':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.nameLatin = valueDes;
          break;
        case r'number':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.number = valueDes;
          break;
        case r'revelation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.revelation = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SurahDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SurahDtoBuilder();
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

