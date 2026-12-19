//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/surah_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'quran_structure_dto.g.dart';

/// QuranStructureDto
///
/// Properties:
/// * [ayahCount] 
/// * [dataVersion] 
/// * [divisions] 
/// * [riwaya] 
/// * [smallDivision] 
/// * [surahs] 
@BuiltValue()
abstract class QuranStructureDto implements Built<QuranStructureDto, QuranStructureDtoBuilder> {
  @BuiltValueField(wireName: r'ayahCount')
  int get ayahCount;

  @BuiltValueField(wireName: r'dataVersion')
  String get dataVersion;

  @BuiltValueField(wireName: r'divisions')
  BuiltMap<String, BuiltList<int>> get divisions;

  @BuiltValueField(wireName: r'riwaya')
  QuranStructureDtoRiwayaEnum get riwaya;
  // enum riwayaEnum {  WARSH,  HAFS,  };

  @BuiltValueField(wireName: r'smallDivision')
  QuranStructureDtoSmallDivisionEnum get smallDivision;
  // enum smallDivisionEnum {  JUZ,  HIZB,  THUMN,  RUB,  };

  @BuiltValueField(wireName: r'surahs')
  BuiltList<SurahDto> get surahs;

  QuranStructureDto._();

  factory QuranStructureDto([void updates(QuranStructureDtoBuilder b)]) = _$QuranStructureDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(QuranStructureDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<QuranStructureDto> get serializer => _$QuranStructureDtoSerializer();
}

class _$QuranStructureDtoSerializer implements PrimitiveSerializer<QuranStructureDto> {
  @override
  final Iterable<Type> types = const [QuranStructureDto, _$QuranStructureDto];

  @override
  final String wireName = r'QuranStructureDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    QuranStructureDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'ayahCount';
    yield serializers.serialize(
      object.ayahCount,
      specifiedType: const FullType(int),
    );
    yield r'dataVersion';
    yield serializers.serialize(
      object.dataVersion,
      specifiedType: const FullType(String),
    );
    yield r'divisions';
    yield serializers.serialize(
      object.divisions,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(int)])]),
    );
    yield r'riwaya';
    yield serializers.serialize(
      object.riwaya,
      specifiedType: const FullType(QuranStructureDtoRiwayaEnum),
    );
    yield r'smallDivision';
    yield serializers.serialize(
      object.smallDivision,
      specifiedType: const FullType(QuranStructureDtoSmallDivisionEnum),
    );
    yield r'surahs';
    yield serializers.serialize(
      object.surahs,
      specifiedType: const FullType(BuiltList, [FullType(SurahDto)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    QuranStructureDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required QuranStructureDtoBuilder result,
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
        case r'dataVersion':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.dataVersion = valueDes;
          break;
        case r'divisions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(int)])]),
          ) as BuiltMap<String, BuiltList<int>>;
          result.divisions.replace(valueDes);
          break;
        case r'riwaya':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(QuranStructureDtoRiwayaEnum),
          ) as QuranStructureDtoRiwayaEnum;
          result.riwaya = valueDes;
          break;
        case r'smallDivision':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(QuranStructureDtoSmallDivisionEnum),
          ) as QuranStructureDtoSmallDivisionEnum;
          result.smallDivision = valueDes;
          break;
        case r'surahs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(SurahDto)]),
          ) as BuiltList<SurahDto>;
          result.surahs.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  QuranStructureDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = QuranStructureDtoBuilder();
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

class QuranStructureDtoRiwayaEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'WARSH')
  static const QuranStructureDtoRiwayaEnum WARSH = _$quranStructureDtoRiwayaEnum_WARSH;
  @BuiltValueEnumConst(wireName: r'HAFS')
  static const QuranStructureDtoRiwayaEnum HAFS = _$quranStructureDtoRiwayaEnum_HAFS;

  static Serializer<QuranStructureDtoRiwayaEnum> get serializer => _$quranStructureDtoRiwayaEnumSerializer;

  const QuranStructureDtoRiwayaEnum._(String name): super(name);

  static BuiltSet<QuranStructureDtoRiwayaEnum> get values => _$quranStructureDtoRiwayaEnumValues;
  static QuranStructureDtoRiwayaEnum valueOf(String name) => _$quranStructureDtoRiwayaEnumValueOf(name);
}

class QuranStructureDtoSmallDivisionEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'JUZ')
  static const QuranStructureDtoSmallDivisionEnum JUZ = _$quranStructureDtoSmallDivisionEnum_JUZ;
  @BuiltValueEnumConst(wireName: r'HIZB')
  static const QuranStructureDtoSmallDivisionEnum HIZB = _$quranStructureDtoSmallDivisionEnum_HIZB;
  @BuiltValueEnumConst(wireName: r'THUMN')
  static const QuranStructureDtoSmallDivisionEnum THUMN = _$quranStructureDtoSmallDivisionEnum_THUMN;
  @BuiltValueEnumConst(wireName: r'RUB')
  static const QuranStructureDtoSmallDivisionEnum RUB = _$quranStructureDtoSmallDivisionEnum_RUB;

  static Serializer<QuranStructureDtoSmallDivisionEnum> get serializer => _$quranStructureDtoSmallDivisionEnumSerializer;

  const QuranStructureDtoSmallDivisionEnum._(String name): super(name);

  static BuiltSet<QuranStructureDtoSmallDivisionEnum> get values => _$quranStructureDtoSmallDivisionEnumValues;
  static QuranStructureDtoSmallDivisionEnum valueOf(String name) => _$quranStructureDtoSmallDivisionEnumValueOf(name);
}

