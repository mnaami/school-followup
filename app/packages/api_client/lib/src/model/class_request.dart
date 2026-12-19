//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'class_request.g.dart';

/// ClassRequest
///
/// Properties:
/// * [name] 
/// * [subjectHint] 
@BuiltValue()
abstract class ClassRequest implements Built<ClassRequest, ClassRequestBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'subjectHint')
  String? get subjectHint;

  ClassRequest._();

  factory ClassRequest([void updates(ClassRequestBuilder b)]) = _$ClassRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ClassRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ClassRequest> get serializer => _$ClassRequestSerializer();
}

class _$ClassRequestSerializer implements PrimitiveSerializer<ClassRequest> {
  @override
  final Iterable<Type> types = const [ClassRequest, _$ClassRequest];

  @override
  final String wireName = r'ClassRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ClassRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.subjectHint != null) {
      yield r'subjectHint';
      yield serializers.serialize(
        object.subjectHint,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ClassRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ClassRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'subjectHint':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.subjectHint = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ClassRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ClassRequestBuilder();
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

