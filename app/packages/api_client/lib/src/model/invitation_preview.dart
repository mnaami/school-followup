//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'invitation_preview.g.dart';

/// InvitationPreview
///
/// Properties:
/// * [email] 
/// * [institutionName] 
/// * [kind] 
/// * [role] 
@BuiltValue()
abstract class InvitationPreview implements Built<InvitationPreview, InvitationPreviewBuilder> {
  @BuiltValueField(wireName: r'email')
  String get email;

  @BuiltValueField(wireName: r'institutionName')
  String get institutionName;

  @BuiltValueField(wireName: r'kind')
  InvitationPreviewKindEnum get kind;
  // enum kindEnum {  STAFF,  PARENT,  };

  @BuiltValueField(wireName: r'role')
  InvitationPreviewRoleEnum? get role;
  // enum roleEnum {  ADMIN,  TEACHER,  };

  InvitationPreview._();

  factory InvitationPreview([void updates(InvitationPreviewBuilder b)]) = _$InvitationPreview;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InvitationPreviewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InvitationPreview> get serializer => _$InvitationPreviewSerializer();
}

class _$InvitationPreviewSerializer implements PrimitiveSerializer<InvitationPreview> {
  @override
  final Iterable<Type> types = const [InvitationPreview, _$InvitationPreview];

  @override
  final String wireName = r'InvitationPreview';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InvitationPreview object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'email';
    yield serializers.serialize(
      object.email,
      specifiedType: const FullType(String),
    );
    yield r'institutionName';
    yield serializers.serialize(
      object.institutionName,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(InvitationPreviewKindEnum),
    );
    if (object.role != null) {
      yield r'role';
      yield serializers.serialize(
        object.role,
        specifiedType: const FullType.nullable(InvitationPreviewRoleEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    InvitationPreview object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InvitationPreviewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.email = valueDes;
          break;
        case r'institutionName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.institutionName = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(InvitationPreviewKindEnum),
          ) as InvitationPreviewKindEnum;
          result.kind = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(InvitationPreviewRoleEnum),
          ) as InvitationPreviewRoleEnum?;
          if (valueDes == null) continue;
          result.role = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  InvitationPreview deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InvitationPreviewBuilder();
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

class InvitationPreviewKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'STAFF')
  static const InvitationPreviewKindEnum STAFF = _$invitationPreviewKindEnum_STAFF;
  @BuiltValueEnumConst(wireName: r'PARENT')
  static const InvitationPreviewKindEnum PARENT = _$invitationPreviewKindEnum_PARENT;

  static Serializer<InvitationPreviewKindEnum> get serializer => _$invitationPreviewKindEnumSerializer;

  const InvitationPreviewKindEnum._(String name): super(name);

  static BuiltSet<InvitationPreviewKindEnum> get values => _$invitationPreviewKindEnumValues;
  static InvitationPreviewKindEnum valueOf(String name) => _$invitationPreviewKindEnumValueOf(name);
}

class InvitationPreviewRoleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ADMIN')
  static const InvitationPreviewRoleEnum ADMIN = _$invitationPreviewRoleEnum_ADMIN;
  @BuiltValueEnumConst(wireName: r'TEACHER')
  static const InvitationPreviewRoleEnum TEACHER = _$invitationPreviewRoleEnum_TEACHER;

  static Serializer<InvitationPreviewRoleEnum> get serializer => _$invitationPreviewRoleEnumSerializer;

  const InvitationPreviewRoleEnum._(String name): super(name);

  static BuiltSet<InvitationPreviewRoleEnum> get values => _$invitationPreviewRoleEnumValues;
  static InvitationPreviewRoleEnum valueOf(String name) => _$invitationPreviewRoleEnumValueOf(name);
}

