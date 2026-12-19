//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'last_result_dto.g.dart';

/// LastResultDto
///
/// Properties:
/// * [date] 
/// * [kind] 
/// * [ratingLabel] 
@BuiltValue()
abstract class LastResultDto implements Built<LastResultDto, LastResultDtoBuilder> {
  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'kind')
  LastResultDtoKindEnum get kind;
  // enum kindEnum {  NEW,  REVISION,  BASELINE,  };

  @BuiltValueField(wireName: r'ratingLabel')
  String? get ratingLabel;

  LastResultDto._();

  factory LastResultDto([void updates(LastResultDtoBuilder b)]) = _$LastResultDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LastResultDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LastResultDto> get serializer => _$LastResultDtoSerializer();
}

class _$LastResultDtoSerializer implements PrimitiveSerializer<LastResultDto> {
  @override
  final Iterable<Type> types = const [LastResultDto, _$LastResultDto];

  @override
  final String wireName = r'LastResultDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LastResultDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(Date),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(LastResultDtoKindEnum),
    );
    if (object.ratingLabel != null) {
      yield r'ratingLabel';
      yield serializers.serialize(
        object.ratingLabel,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    LastResultDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LastResultDtoBuilder result,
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
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LastResultDtoKindEnum),
          ) as LastResultDtoKindEnum;
          result.kind = valueDes;
          break;
        case r'ratingLabel':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.ratingLabel = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  LastResultDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LastResultDtoBuilder();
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

class LastResultDtoKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NEW')
  static const LastResultDtoKindEnum NEW = _$lastResultDtoKindEnum_NEW;
  @BuiltValueEnumConst(wireName: r'REVISION')
  static const LastResultDtoKindEnum REVISION = _$lastResultDtoKindEnum_REVISION;
  @BuiltValueEnumConst(wireName: r'BASELINE')
  static const LastResultDtoKindEnum BASELINE = _$lastResultDtoKindEnum_BASELINE;

  static Serializer<LastResultDtoKindEnum> get serializer => _$lastResultDtoKindEnumSerializer;

  const LastResultDtoKindEnum._(String name): super(name);

  static BuiltSet<LastResultDtoKindEnum> get values => _$lastResultDtoKindEnumValues;
  static LastResultDtoKindEnum valueOf(String name) => _$lastResultDtoKindEnumValueOf(name);
}

