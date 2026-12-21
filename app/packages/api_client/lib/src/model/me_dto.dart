//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'me_dto.g.dart';

/// MeDto
///
/// Properties:
/// * [childrenCount] 
/// * [displayName] 
/// * [email] 
/// * [emailVerified] 
/// * [id] 
/// * [locale] 
/// * [membershipCount] 
/// * [platformAdmin] 
@BuiltValue()
abstract class MeDto implements Built<MeDto, MeDtoBuilder> {
  @BuiltValueField(wireName: r'childrenCount')
  int get childrenCount;

  @BuiltValueField(wireName: r'displayName')
  String get displayName;

  @BuiltValueField(wireName: r'email')
  String get email;

  @BuiltValueField(wireName: r'emailVerified')
  bool get emailVerified;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'locale')
  String get locale;

  @BuiltValueField(wireName: r'membershipCount')
  int get membershipCount;

  @BuiltValueField(wireName: r'platformAdmin')
  bool get platformAdmin;

  MeDto._();

  factory MeDto([void updates(MeDtoBuilder b)]) = _$MeDto;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MeDtoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MeDto> get serializer => _$MeDtoSerializer();
}

class _$MeDtoSerializer implements PrimitiveSerializer<MeDto> {
  @override
  final Iterable<Type> types = const [MeDto, _$MeDto];

  @override
  final String wireName = r'MeDto';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MeDto object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'childrenCount';
    yield serializers.serialize(
      object.childrenCount,
      specifiedType: const FullType(int),
    );
    yield r'displayName';
    yield serializers.serialize(
      object.displayName,
      specifiedType: const FullType(String),
    );
    yield r'email';
    yield serializers.serialize(
      object.email,
      specifiedType: const FullType(String),
    );
    yield r'emailVerified';
    yield serializers.serialize(
      object.emailVerified,
      specifiedType: const FullType(bool),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'locale';
    yield serializers.serialize(
      object.locale,
      specifiedType: const FullType(String),
    );
    yield r'membershipCount';
    yield serializers.serialize(
      object.membershipCount,
      specifiedType: const FullType(int),
    );
    yield r'platformAdmin';
    yield serializers.serialize(
      object.platformAdmin,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MeDto object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MeDtoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'childrenCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.childrenCount = valueDes;
          break;
        case r'displayName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.displayName = valueDes;
          break;
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.email = valueDes;
          break;
        case r'emailVerified':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.emailVerified = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'locale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.locale = valueDes;
          break;
        case r'membershipCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.membershipCount = valueDes;
          break;
        case r'platformAdmin':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.platformAdmin = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MeDto deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MeDtoBuilder();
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

