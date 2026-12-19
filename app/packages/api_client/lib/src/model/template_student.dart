//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/labeled_range.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'template_student.g.dart';

/// TemplateStudent
///
/// Properties:
/// * [firstName] 
/// * [lastName] 
/// * [riwaya] 
/// * [studentId] 
/// * [suggestedNew] 
/// * [suggestedRevision] 
@BuiltValue()
abstract class TemplateStudent implements Built<TemplateStudent, TemplateStudentBuilder> {
  @BuiltValueField(wireName: r'firstName')
  String get firstName;

  @BuiltValueField(wireName: r'lastName')
  String get lastName;

  @BuiltValueField(wireName: r'riwaya')
  TemplateStudentRiwayaEnum get riwaya;
  // enum riwayaEnum {  WARSH,  HAFS,  };

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'suggestedNew')
  LabeledRange? get suggestedNew;

  @BuiltValueField(wireName: r'suggestedRevision')
  LabeledRange? get suggestedRevision;

  TemplateStudent._();

  factory TemplateStudent([void updates(TemplateStudentBuilder b)]) = _$TemplateStudent;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TemplateStudentBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TemplateStudent> get serializer => _$TemplateStudentSerializer();
}

class _$TemplateStudentSerializer implements PrimitiveSerializer<TemplateStudent> {
  @override
  final Iterable<Type> types = const [TemplateStudent, _$TemplateStudent];

  @override
  final String wireName = r'TemplateStudent';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TemplateStudent object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'firstName';
    yield serializers.serialize(
      object.firstName,
      specifiedType: const FullType(String),
    );
    yield r'lastName';
    yield serializers.serialize(
      object.lastName,
      specifiedType: const FullType(String),
    );
    yield r'riwaya';
    yield serializers.serialize(
      object.riwaya,
      specifiedType: const FullType(TemplateStudentRiwayaEnum),
    );
    yield r'studentId';
    yield serializers.serialize(
      object.studentId,
      specifiedType: const FullType(String),
    );
    if (object.suggestedNew != null) {
      yield r'suggestedNew';
      yield serializers.serialize(
        object.suggestedNew,
        specifiedType: const FullType(LabeledRange),
      );
    }
    if (object.suggestedRevision != null) {
      yield r'suggestedRevision';
      yield serializers.serialize(
        object.suggestedRevision,
        specifiedType: const FullType(LabeledRange),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    TemplateStudent object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TemplateStudentBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'firstName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.firstName = valueDes;
          break;
        case r'lastName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.lastName = valueDes;
          break;
        case r'riwaya':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(TemplateStudentRiwayaEnum),
          ) as TemplateStudentRiwayaEnum;
          result.riwaya = valueDes;
          break;
        case r'studentId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.studentId = valueDes;
          break;
        case r'suggestedNew':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LabeledRange),
          ) as LabeledRange;
          result.suggestedNew.replace(valueDes);
          break;
        case r'suggestedRevision':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LabeledRange),
          ) as LabeledRange;
          result.suggestedRevision.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TemplateStudent deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TemplateStudentBuilder();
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

class TemplateStudentRiwayaEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'WARSH')
  static const TemplateStudentRiwayaEnum WARSH = _$templateStudentRiwayaEnum_WARSH;
  @BuiltValueEnumConst(wireName: r'HAFS')
  static const TemplateStudentRiwayaEnum HAFS = _$templateStudentRiwayaEnum_HAFS;

  static Serializer<TemplateStudentRiwayaEnum> get serializer => _$templateStudentRiwayaEnumSerializer;

  const TemplateStudentRiwayaEnum._(String name): super(name);

  static BuiltSet<TemplateStudentRiwayaEnum> get values => _$templateStudentRiwayaEnumValues;
  static TemplateStudentRiwayaEnum valueOf(String name) => _$templateStudentRiwayaEnumValueOf(name);
}

