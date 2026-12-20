//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'accept_invitation_result.g.dart';

/// AcceptInvitationResult
///
/// Properties:
/// * [institutionId] 
/// * [kind] 
@BuiltValue()
abstract class AcceptInvitationResult implements Built<AcceptInvitationResult, AcceptInvitationResultBuilder> {
  @BuiltValueField(wireName: r'institutionId')
  String get institutionId;

  @BuiltValueField(wireName: r'kind')
  AcceptInvitationResultKindEnum get kind;
  // enum kindEnum {  STAFF,  PARENT,  };

  AcceptInvitationResult._();

  factory AcceptInvitationResult([void updates(AcceptInvitationResultBuilder b)]) = _$AcceptInvitationResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AcceptInvitationResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AcceptInvitationResult> get serializer => _$AcceptInvitationResultSerializer();
}

class _$AcceptInvitationResultSerializer implements PrimitiveSerializer<AcceptInvitationResult> {
  @override
  final Iterable<Type> types = const [AcceptInvitationResult, _$AcceptInvitationResult];

  @override
  final String wireName = r'AcceptInvitationResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AcceptInvitationResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'institutionId';
    yield serializers.serialize(
      object.institutionId,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(AcceptInvitationResultKindEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AcceptInvitationResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AcceptInvitationResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'institutionId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.institutionId = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AcceptInvitationResultKindEnum),
          ) as AcceptInvitationResultKindEnum;
          result.kind = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AcceptInvitationResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AcceptInvitationResultBuilder();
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

class AcceptInvitationResultKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'STAFF')
  static const AcceptInvitationResultKindEnum STAFF = _$acceptInvitationResultKindEnum_STAFF;
  @BuiltValueEnumConst(wireName: r'PARENT')
  static const AcceptInvitationResultKindEnum PARENT = _$acceptInvitationResultKindEnum_PARENT;

  static Serializer<AcceptInvitationResultKindEnum> get serializer => _$acceptInvitationResultKindEnumSerializer;

  const AcceptInvitationResultKindEnum._(String name): super(name);

  static BuiltSet<AcceptInvitationResultKindEnum> get values => _$acceptInvitationResultKindEnumValues;
  static AcceptInvitationResultKindEnum valueOf(String name) => _$acceptInvitationResultKindEnumValueOf(name);
}

