//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/reached.dart';
import 'package:built_collection/built_collection.dart';
import 'package:api_client/src/model/last_result_dto.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'overview_entry.g.dart';

/// OverviewEntry
///
/// Properties:
/// * [absentLast30] 
/// * [absentStreak] 
/// * [attendanceStreak] 
/// * [firstName] 
/// * [followUp] 
/// * [lastName] 
/// * [lastResult] 
/// * [needsRevisionCount] 
/// * [percent] 
/// * [presentLast30] 
/// * [reached] 
/// * [riwaya] 
/// * [studentId] 
@BuiltValue()
abstract class OverviewEntry implements Built<OverviewEntry, OverviewEntryBuilder> {
  @BuiltValueField(wireName: r'absentLast30')
  int get absentLast30;

  @BuiltValueField(wireName: r'absentStreak')
  int get absentStreak;

  @BuiltValueField(wireName: r'attendanceStreak')
  int get attendanceStreak;

  @BuiltValueField(wireName: r'firstName')
  String get firstName;

  @BuiltValueField(wireName: r'followUp')
  OverviewEntryFollowUpEnum? get followUp;
  // enum followUpEnum {  ABSENT_TWICE,  WEAK_REVISION,  NO_NEW_MEMORIZATION,  };

  @BuiltValueField(wireName: r'lastName')
  String get lastName;

  @BuiltValueField(wireName: r'lastResult')
  LastResultDto? get lastResult;

  @BuiltValueField(wireName: r'needsRevisionCount')
  int get needsRevisionCount;

  @BuiltValueField(wireName: r'percent')
  num get percent;

  @BuiltValueField(wireName: r'presentLast30')
  int get presentLast30;

  @BuiltValueField(wireName: r'reached')
  Reached? get reached;

  @BuiltValueField(wireName: r'riwaya')
  OverviewEntryRiwayaEnum get riwaya;
  // enum riwayaEnum {  WARSH,  HAFS,  };

  @BuiltValueField(wireName: r'studentId')
  String get studentId;

  OverviewEntry._();

  factory OverviewEntry([void updates(OverviewEntryBuilder b)]) = _$OverviewEntry;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OverviewEntryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OverviewEntry> get serializer => _$OverviewEntrySerializer();
}

class _$OverviewEntrySerializer implements PrimitiveSerializer<OverviewEntry> {
  @override
  final Iterable<Type> types = const [OverviewEntry, _$OverviewEntry];

  @override
  final String wireName = r'OverviewEntry';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OverviewEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'absentLast30';
    yield serializers.serialize(
      object.absentLast30,
      specifiedType: const FullType(int),
    );
    yield r'absentStreak';
    yield serializers.serialize(
      object.absentStreak,
      specifiedType: const FullType(int),
    );
    yield r'attendanceStreak';
    yield serializers.serialize(
      object.attendanceStreak,
      specifiedType: const FullType(int),
    );
    yield r'firstName';
    yield serializers.serialize(
      object.firstName,
      specifiedType: const FullType(String),
    );
    if (object.followUp != null) {
      yield r'followUp';
      yield serializers.serialize(
        object.followUp,
        specifiedType: const FullType.nullable(OverviewEntryFollowUpEnum),
      );
    }
    yield r'lastName';
    yield serializers.serialize(
      object.lastName,
      specifiedType: const FullType(String),
    );
    if (object.lastResult != null) {
      yield r'lastResult';
      yield serializers.serialize(
        object.lastResult,
        specifiedType: const FullType(LastResultDto),
      );
    }
    yield r'needsRevisionCount';
    yield serializers.serialize(
      object.needsRevisionCount,
      specifiedType: const FullType(int),
    );
    yield r'percent';
    yield serializers.serialize(
      object.percent,
      specifiedType: const FullType(num),
    );
    yield r'presentLast30';
    yield serializers.serialize(
      object.presentLast30,
      specifiedType: const FullType(int),
    );
    if (object.reached != null) {
      yield r'reached';
      yield serializers.serialize(
        object.reached,
        specifiedType: const FullType(Reached),
      );
    }
    yield r'riwaya';
    yield serializers.serialize(
      object.riwaya,
      specifiedType: const FullType(OverviewEntryRiwayaEnum),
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
    OverviewEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OverviewEntryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'absentLast30':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.absentLast30 = valueDes;
          break;
        case r'absentStreak':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.absentStreak = valueDes;
          break;
        case r'attendanceStreak':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.attendanceStreak = valueDes;
          break;
        case r'firstName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.firstName = valueDes;
          break;
        case r'followUp':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(OverviewEntryFollowUpEnum),
          ) as OverviewEntryFollowUpEnum?;
          if (valueDes == null) continue;
          result.followUp = valueDes;
          break;
        case r'lastName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.lastName = valueDes;
          break;
        case r'lastResult':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LastResultDto),
          ) as LastResultDto;
          result.lastResult.replace(valueDes);
          break;
        case r'needsRevisionCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.needsRevisionCount = valueDes;
          break;
        case r'percent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.percent = valueDes;
          break;
        case r'presentLast30':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.presentLast30 = valueDes;
          break;
        case r'reached':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Reached),
          ) as Reached;
          result.reached.replace(valueDes);
          break;
        case r'riwaya':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(OverviewEntryRiwayaEnum),
          ) as OverviewEntryRiwayaEnum;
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
  OverviewEntry deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OverviewEntryBuilder();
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

class OverviewEntryFollowUpEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ABSENT_TWICE')
  static const OverviewEntryFollowUpEnum ABSENT_TWICE = _$overviewEntryFollowUpEnum_ABSENT_TWICE;
  @BuiltValueEnumConst(wireName: r'WEAK_REVISION')
  static const OverviewEntryFollowUpEnum WEAK_REVISION = _$overviewEntryFollowUpEnum_WEAK_REVISION;
  @BuiltValueEnumConst(wireName: r'NO_NEW_MEMORIZATION')
  static const OverviewEntryFollowUpEnum NO_NEW_MEMORIZATION = _$overviewEntryFollowUpEnum_NO_NEW_MEMORIZATION;

  static Serializer<OverviewEntryFollowUpEnum> get serializer => _$overviewEntryFollowUpEnumSerializer;

  const OverviewEntryFollowUpEnum._(String name): super(name);

  static BuiltSet<OverviewEntryFollowUpEnum> get values => _$overviewEntryFollowUpEnumValues;
  static OverviewEntryFollowUpEnum valueOf(String name) => _$overviewEntryFollowUpEnumValueOf(name);
}

class OverviewEntryRiwayaEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'WARSH')
  static const OverviewEntryRiwayaEnum WARSH = _$overviewEntryRiwayaEnum_WARSH;
  @BuiltValueEnumConst(wireName: r'HAFS')
  static const OverviewEntryRiwayaEnum HAFS = _$overviewEntryRiwayaEnum_HAFS;

  static Serializer<OverviewEntryRiwayaEnum> get serializer => _$overviewEntryRiwayaEnumSerializer;

  const OverviewEntryRiwayaEnum._(String name): super(name);

  static BuiltSet<OverviewEntryRiwayaEnum> get values => _$overviewEntryRiwayaEnumValues;
  static OverviewEntryRiwayaEnum valueOf(String name) => _$overviewEntryRiwayaEnumValueOf(name);
}

