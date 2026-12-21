//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/occurrence_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/last_new_dto.dart';
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'child_card_dto.g.dart';

/// ChildCardDto
///
/// Properties:
/// * [attendanceRate30d] 
/// * [className] 
/// * [firstName] 
/// * [hizbMemorized] 
/// * [hizbTotal] 
/// * [institutionId] 
/// * [institutionName] 
/// * [lastName] 
/// * [lastNew] 
/// * [lastSessionDate] 
/// * [nextClass] 
/// * [percent] 
/// * [riwaya] 
/// * [studentId] 
@BuiltValue()
abstract class ChildCardDto implements Built<ChildCardDto, ChildCardDtoBuilder> {
  @BuiltValueField(wireName: r'attendanceRate30d')
  num? get attendanceRate30d;

  @BuiltValueField(wireName: r'className')
  String? get className;

  @BuiltValueField(wireName: r'firstName')
  String get firstName;

  @BuiltValueField(wireName: r'hizbMemorized')
  num get hizbMemorized;

  @BuiltValueField(wireName: r'hizbTotal')
  int get hizbTotal;

  @BuiltValueField(wireName: r'institutionId')
  String get institutionId;

  @BuiltValueField(wireName: r'institutionName')
  String get institutionName;

  @BuiltValueField(wireName: r'lastName')
  String get lastName;

  @BuiltValueField(wireName: r'lastNew')
  LastNewDto? get lastNew;

  @BuiltValueField(wireName: r'lastSessionDate')
  Date? get lastSessionDate;

  @BuiltValueField(wireName: r'nextClass')
  OccurrenceDto? get nextClass;

  @BuiltValueField(wireName: r'percent')
  num get percent;

  @BuiltValueField(wireName: r'riwaya')
  ChildCardDtoRiwayaEnum get riwaya;
  // enum riwayaEnum {  WARSH,  HAFS,  };

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  ChildCardDto._();

  factory ChildCardDto([void updates(ChildCardDtoBuilder b)]) = _$ChildCardDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ChildCardDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ChildCardDto> get serializer => _$ChildCardDtoSerializer();
}

class _$ChildCardDtoSerializer implements PrimitiveSerializer<ChildCardDto> {
  @override
  final Iterable<Type> types = const [ChildCardDto, _$ChildCardDto];

  @override
  final String wireName = r'ChildCardDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ChildCardDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.attendanceRate30d != null) {
      yield r'attendanceRate30d';
      yield serializers.serialize(
        object.attendanceRate30d,
        specifiedType: const FullType.nullable(num),
      );
    }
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
    yield r'hizbMemorized';
    yield serializers.serialize(
      object.hizbMemorized,
      specifiedType: const FullType(num),
    );
    yield r'hizbTotal';
    yield serializers.serialize(
      object.hizbTotal,
      specifiedType: const FullType(int),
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
    if (object.lastNew != null) {
      yield r'lastNew';
      yield serializers.serialize(
        object.lastNew,
        specifiedType: const FullType(LastNewDto),
      );
    }
    if (object.lastSessionDate != null) {
      yield r'lastSessionDate';
      yield serializers.serialize(
        object.lastSessionDate,
        specifiedType: const FullType.nullable(Date),
      );
    }
    if (object.nextClass != null) {
      yield r'nextClass';
      yield serializers.serialize(
        object.nextClass,
        specifiedType: const FullType(OccurrenceDto),
      );
    }
    yield r'percent';
    yield serializers.serialize(
      object.percent,
      specifiedType: const FullType(num),
    );
    yield r'riwaya';
    yield serializers.serialize(
      object.riwaya,
      specifiedType: const FullType(ChildCardDtoRiwayaEnum),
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
    ChildCardDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ChildCardDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'attendanceRate30d':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.attendanceRate30d = valueDes;
          break;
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
        case r'hizbMemorized':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.hizbMemorized = valueDes;
          break;
        case r'hizbTotal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.hizbTotal = valueDes;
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
        case r'lastNew':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LastNewDto),
          ) as LastNewDto;
          result.lastNew.replace(valueDes);
          break;
        case r'lastSessionDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.lastSessionDate = valueDes;
          break;
        case r'nextClass':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(OccurrenceDto),
          ) as OccurrenceDto;
          result.nextClass.replace(valueDes);
          break;
        case r'percent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.percent = valueDes;
          break;
        case r'riwaya':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ChildCardDtoRiwayaEnum),
          ) as ChildCardDtoRiwayaEnum;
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
  ChildCardDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ChildCardDtoBuilder();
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

class ChildCardDtoRiwayaEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'WARSH')
  static const ChildCardDtoRiwayaEnum WARSH = _$childCardDtoRiwayaEnum_WARSH;
  @BuiltValueEnumConst(wireName: r'HAFS')
  static const ChildCardDtoRiwayaEnum HAFS = _$childCardDtoRiwayaEnum_HAFS;

  static Serializer<ChildCardDtoRiwayaEnum> get serializer => _$childCardDtoRiwayaEnumSerializer;

  const ChildCardDtoRiwayaEnum._(String name): super(name);

  static BuiltSet<ChildCardDtoRiwayaEnum> get values => _$childCardDtoRiwayaEnumValues;
  static ChildCardDtoRiwayaEnum valueOf(String name) => _$childCardDtoRiwayaEnumValueOf(name);
}

