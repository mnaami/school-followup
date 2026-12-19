//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/hizb_dto.dart';
import 'package:api_client/src/model/range_dto.dart';
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/labeled_range.dart';
import 'package:api_client/src/model/revision_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'progress_response.g.dart';

/// ProgressResponse
///
/// Properties:
/// * [direction] 
/// * [hizbs] 
/// * [memorized] 
/// * [needsRevision] 
/// * [nextNew] 
/// * [percent] 
/// * [reached] 
/// * [riwaya] 
/// * [studentId] 
/// * [targetPercent] 
/// * [trackingUnit] 
@BuiltValue()
abstract class ProgressResponse implements Built<ProgressResponse, ProgressResponseBuilder> {
  @BuiltValueField(wireName: r'direction')
  ProgressResponseDirectionEnum get direction;
  // enum directionEnum {  BACKWARD,  FORWARD,  };

  @BuiltValueField(wireName: r'hizbs')
  BuiltList<HizbDto> get hizbs;

  @BuiltValueField(wireName: r'memorized')
  BuiltList<RangeDto> get memorized;

  @BuiltValueField(wireName: r'needsRevision')
  BuiltList<RevisionDto> get needsRevision;

  @BuiltValueField(wireName: r'nextNew')
  LabeledRange? get nextNew;

  @BuiltValueField(wireName: r'percent')
  num get percent;

  @BuiltValueField(wireName: r'reached')
  LabeledRange? get reached;

  @BuiltValueField(wireName: r'riwaya')
  ProgressResponseRiwayaEnum get riwaya;
  // enum riwayaEnum {  WARSH,  HAFS,  };

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  @BuiltValueField(wireName: r'targetPercent')
  num? get targetPercent;

  @BuiltValueField(wireName: r'trackingUnit')
  ProgressResponseTrackingUnitEnum get trackingUnit;
  // enum trackingUnitEnum {  SURAH,  JUZ,  HIZB,  SMALL,  CUSTOM,  };

  ProgressResponse._();

  factory ProgressResponse([void updates(ProgressResponseBuilder b)]) = _$ProgressResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProgressResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProgressResponse> get serializer => _$ProgressResponseSerializer();
}

class _$ProgressResponseSerializer implements PrimitiveSerializer<ProgressResponse> {
  @override
  final Iterable<Type> types = const [ProgressResponse, _$ProgressResponse];

  @override
  final String wireName = r'ProgressResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProgressResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'direction';
    yield serializers.serialize(
      object.direction,
      specifiedType: const FullType(ProgressResponseDirectionEnum),
    );
    yield r'hizbs';
    yield serializers.serialize(
      object.hizbs,
      specifiedType: const FullType(BuiltList, [FullType(HizbDto)]),
    );
    yield r'memorized';
    yield serializers.serialize(
      object.memorized,
      specifiedType: const FullType(BuiltList, [FullType(RangeDto)]),
    );
    yield r'needsRevision';
    yield serializers.serialize(
      object.needsRevision,
      specifiedType: const FullType(BuiltList, [FullType(RevisionDto)]),
    );
    if (object.nextNew != null) {
      yield r'nextNew';
      yield serializers.serialize(
        object.nextNew,
        specifiedType: const FullType(LabeledRange),
      );
    }
    yield r'percent';
    yield serializers.serialize(
      object.percent,
      specifiedType: const FullType(num),
    );
    if (object.reached != null) {
      yield r'reached';
      yield serializers.serialize(
        object.reached,
        specifiedType: const FullType(LabeledRange),
      );
    }
    yield r'riwaya';
    yield serializers.serialize(
      object.riwaya,
      specifiedType: const FullType(ProgressResponseRiwayaEnum),
    );
    yield r'studentId';
    yield serializers.serialize(
      object.studentId,
      specifiedType: const FullType(String),
    );
    if (object.targetPercent != null) {
      yield r'targetPercent';
      yield serializers.serialize(
        object.targetPercent,
        specifiedType: const FullType.nullable(num),
      );
    }
    yield r'trackingUnit';
    yield serializers.serialize(
      object.trackingUnit,
      specifiedType: const FullType(ProgressResponseTrackingUnitEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProgressResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProgressResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'direction':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ProgressResponseDirectionEnum),
          ) as ProgressResponseDirectionEnum;
          result.direction = valueDes;
          break;
        case r'hizbs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(HizbDto)]),
          ) as BuiltList<HizbDto>;
          result.hizbs.replace(valueDes);
          break;
        case r'memorized':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RangeDto)]),
          ) as BuiltList<RangeDto>;
          result.memorized.replace(valueDes);
          break;
        case r'needsRevision':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RevisionDto)]),
          ) as BuiltList<RevisionDto>;
          result.needsRevision.replace(valueDes);
          break;
        case r'nextNew':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LabeledRange),
          ) as LabeledRange;
          result.nextNew.replace(valueDes);
          break;
        case r'percent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.percent = valueDes;
          break;
        case r'reached':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LabeledRange),
          ) as LabeledRange;
          result.reached.replace(valueDes);
          break;
        case r'riwaya':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ProgressResponseRiwayaEnum),
          ) as ProgressResponseRiwayaEnum;
          result.riwaya = valueDes;
          break;
        case r'studentId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.studentId = valueDes;
          break;
        case r'targetPercent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.targetPercent = valueDes;
          break;
        case r'trackingUnit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ProgressResponseTrackingUnitEnum),
          ) as ProgressResponseTrackingUnitEnum;
          result.trackingUnit = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProgressResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProgressResponseBuilder();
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

class ProgressResponseDirectionEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'BACKWARD')
  static const ProgressResponseDirectionEnum BACKWARD = _$progressResponseDirectionEnum_BACKWARD;
  @BuiltValueEnumConst(wireName: r'FORWARD')
  static const ProgressResponseDirectionEnum FORWARD = _$progressResponseDirectionEnum_FORWARD;

  static Serializer<ProgressResponseDirectionEnum> get serializer => _$progressResponseDirectionEnumSerializer;

  const ProgressResponseDirectionEnum._(String name): super(name);

  static BuiltSet<ProgressResponseDirectionEnum> get values => _$progressResponseDirectionEnumValues;
  static ProgressResponseDirectionEnum valueOf(String name) => _$progressResponseDirectionEnumValueOf(name);
}

class ProgressResponseRiwayaEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'WARSH')
  static const ProgressResponseRiwayaEnum WARSH = _$progressResponseRiwayaEnum_WARSH;
  @BuiltValueEnumConst(wireName: r'HAFS')
  static const ProgressResponseRiwayaEnum HAFS = _$progressResponseRiwayaEnum_HAFS;

  static Serializer<ProgressResponseRiwayaEnum> get serializer => _$progressResponseRiwayaEnumSerializer;

  const ProgressResponseRiwayaEnum._(String name): super(name);

  static BuiltSet<ProgressResponseRiwayaEnum> get values => _$progressResponseRiwayaEnumValues;
  static ProgressResponseRiwayaEnum valueOf(String name) => _$progressResponseRiwayaEnumValueOf(name);
}

class ProgressResponseTrackingUnitEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'SURAH')
  static const ProgressResponseTrackingUnitEnum SURAH = _$progressResponseTrackingUnitEnum_SURAH;
  @BuiltValueEnumConst(wireName: r'JUZ')
  static const ProgressResponseTrackingUnitEnum JUZ = _$progressResponseTrackingUnitEnum_JUZ;
  @BuiltValueEnumConst(wireName: r'HIZB')
  static const ProgressResponseTrackingUnitEnum HIZB = _$progressResponseTrackingUnitEnum_HIZB;
  @BuiltValueEnumConst(wireName: r'SMALL')
  static const ProgressResponseTrackingUnitEnum SMALL = _$progressResponseTrackingUnitEnum_SMALL;
  @BuiltValueEnumConst(wireName: r'CUSTOM')
  static const ProgressResponseTrackingUnitEnum CUSTOM = _$progressResponseTrackingUnitEnum_CUSTOM;

  static Serializer<ProgressResponseTrackingUnitEnum> get serializer => _$progressResponseTrackingUnitEnumSerializer;

  const ProgressResponseTrackingUnitEnum._(String name): super(name);

  static BuiltSet<ProgressResponseTrackingUnitEnum> get values => _$progressResponseTrackingUnitEnumValues;
  static ProgressResponseTrackingUnitEnum valueOf(String name) => _$progressResponseTrackingUnitEnumValueOf(name);
}

