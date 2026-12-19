//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'revision_dto.g.dart';

/// RevisionDto
///
/// Properties:
/// * [fromIdx] 
/// * [label] 
/// * [since] 
/// * [toIdx] 
/// * [weak] 
@BuiltValue()
abstract class RevisionDto implements Built<RevisionDto, RevisionDtoBuilder> {
  @BuiltValueField(wireName: r'fromIdx')
  int get fromIdx;

  @BuiltValueField(wireName: r'label')
  String get label;

  @BuiltValueField(wireName: r'since')
  Date get since;

  @BuiltValueField(wireName: r'toIdx')
  int get toIdx;

  @BuiltValueField(wireName: r'weak')
  bool get weak;

  RevisionDto._();

  factory RevisionDto([void updates(RevisionDtoBuilder b)]) = _$RevisionDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RevisionDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RevisionDto> get serializer => _$RevisionDtoSerializer();
}

class _$RevisionDtoSerializer implements PrimitiveSerializer<RevisionDto> {
  @override
  final Iterable<Type> types = const [RevisionDto, _$RevisionDto];

  @override
  final String wireName = r'RevisionDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RevisionDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'fromIdx';
    yield serializers.serialize(
      object.fromIdx,
      specifiedType: const FullType(int),
    );
    yield r'label';
    yield serializers.serialize(
      object.label,
      specifiedType: const FullType(String),
    );
    yield r'since';
    yield serializers.serialize(
      object.since,
      specifiedType: const FullType(Date),
    );
    yield r'toIdx';
    yield serializers.serialize(
      object.toIdx,
      specifiedType: const FullType(int),
    );
    yield r'weak';
    yield serializers.serialize(
      object.weak,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RevisionDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RevisionDtoBuilder result,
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
        case r'label':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.label = valueDes;
          break;
        case r'since':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.since = valueDes;
          break;
        case r'toIdx':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.toIdx = valueDes;
          break;
        case r'weak':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.weak = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RevisionDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RevisionDtoBuilder();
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

