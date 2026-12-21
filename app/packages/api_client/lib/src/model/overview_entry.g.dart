// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overview_entry.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const OverviewEntryFollowUpEnum _$overviewEntryFollowUpEnum_ABSENT_TWICE =
    const OverviewEntryFollowUpEnum._('ABSENT_TWICE');
const OverviewEntryFollowUpEnum _$overviewEntryFollowUpEnum_WEAK_REVISION =
    const OverviewEntryFollowUpEnum._('WEAK_REVISION');
const OverviewEntryFollowUpEnum
    _$overviewEntryFollowUpEnum_NO_NEW_MEMORIZATION =
    const OverviewEntryFollowUpEnum._('NO_NEW_MEMORIZATION');

OverviewEntryFollowUpEnum _$overviewEntryFollowUpEnumValueOf(String name) {
  switch (name) {
    case 'ABSENT_TWICE':
      return _$overviewEntryFollowUpEnum_ABSENT_TWICE;
    case 'WEAK_REVISION':
      return _$overviewEntryFollowUpEnum_WEAK_REVISION;
    case 'NO_NEW_MEMORIZATION':
      return _$overviewEntryFollowUpEnum_NO_NEW_MEMORIZATION;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<OverviewEntryFollowUpEnum> _$overviewEntryFollowUpEnumValues =
    BuiltSet<OverviewEntryFollowUpEnum>(const <OverviewEntryFollowUpEnum>[
  _$overviewEntryFollowUpEnum_ABSENT_TWICE,
  _$overviewEntryFollowUpEnum_WEAK_REVISION,
  _$overviewEntryFollowUpEnum_NO_NEW_MEMORIZATION,
]);

const OverviewEntryRiwayaEnum _$overviewEntryRiwayaEnum_WARSH =
    const OverviewEntryRiwayaEnum._('WARSH');
const OverviewEntryRiwayaEnum _$overviewEntryRiwayaEnum_HAFS =
    const OverviewEntryRiwayaEnum._('HAFS');

OverviewEntryRiwayaEnum _$overviewEntryRiwayaEnumValueOf(String name) {
  switch (name) {
    case 'WARSH':
      return _$overviewEntryRiwayaEnum_WARSH;
    case 'HAFS':
      return _$overviewEntryRiwayaEnum_HAFS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<OverviewEntryRiwayaEnum> _$overviewEntryRiwayaEnumValues =
    BuiltSet<OverviewEntryRiwayaEnum>(const <OverviewEntryRiwayaEnum>[
  _$overviewEntryRiwayaEnum_WARSH,
  _$overviewEntryRiwayaEnum_HAFS,
]);

Serializer<OverviewEntryFollowUpEnum> _$overviewEntryFollowUpEnumSerializer =
    _$OverviewEntryFollowUpEnumSerializer();
Serializer<OverviewEntryRiwayaEnum> _$overviewEntryRiwayaEnumSerializer =
    _$OverviewEntryRiwayaEnumSerializer();

class _$OverviewEntryFollowUpEnumSerializer
    implements PrimitiveSerializer<OverviewEntryFollowUpEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ABSENT_TWICE': 'ABSENT_TWICE',
    'WEAK_REVISION': 'WEAK_REVISION',
    'NO_NEW_MEMORIZATION': 'NO_NEW_MEMORIZATION',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ABSENT_TWICE': 'ABSENT_TWICE',
    'WEAK_REVISION': 'WEAK_REVISION',
    'NO_NEW_MEMORIZATION': 'NO_NEW_MEMORIZATION',
  };

  @override
  final Iterable<Type> types = const <Type>[OverviewEntryFollowUpEnum];
  @override
  final String wireName = 'OverviewEntryFollowUpEnum';

  @override
  Object serialize(Serializers serializers, OverviewEntryFollowUpEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  OverviewEntryFollowUpEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      OverviewEntryFollowUpEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$OverviewEntryRiwayaEnumSerializer
    implements PrimitiveSerializer<OverviewEntryRiwayaEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };

  @override
  final Iterable<Type> types = const <Type>[OverviewEntryRiwayaEnum];
  @override
  final String wireName = 'OverviewEntryRiwayaEnum';

  @override
  Object serialize(Serializers serializers, OverviewEntryRiwayaEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  OverviewEntryRiwayaEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      OverviewEntryRiwayaEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$OverviewEntry extends OverviewEntry {
  @override
  final int absentLast30;
  @override
  final int absentStreak;
  @override
  final int attendanceStreak;
  @override
  final String firstName;
  @override
  final OverviewEntryFollowUpEnum? followUp;
  @override
  final String lastName;
  @override
  final LastResultDto? lastResult;
  @override
  final int needsRevisionCount;
  @override
  final num percent;
  @override
  final int presentLast30;
  @override
  final Reached? reached;
  @override
  final OverviewEntryRiwayaEnum riwaya;
  @override
  final String studentId;

  factory _$OverviewEntry([void Function(OverviewEntryBuilder)? updates]) =>
      (OverviewEntryBuilder()..update(updates))._build();

  _$OverviewEntry._(
      {required this.absentLast30,
      required this.absentStreak,
      required this.attendanceStreak,
      required this.firstName,
      this.followUp,
      required this.lastName,
      this.lastResult,
      required this.needsRevisionCount,
      required this.percent,
      required this.presentLast30,
      this.reached,
      required this.riwaya,
      required this.studentId})
      : super._();
  @override
  OverviewEntry rebuild(void Function(OverviewEntryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OverviewEntryBuilder toBuilder() => OverviewEntryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OverviewEntry &&
        absentLast30 == other.absentLast30 &&
        absentStreak == other.absentStreak &&
        attendanceStreak == other.attendanceStreak &&
        firstName == other.firstName &&
        followUp == other.followUp &&
        lastName == other.lastName &&
        lastResult == other.lastResult &&
        needsRevisionCount == other.needsRevisionCount &&
        percent == other.percent &&
        presentLast30 == other.presentLast30 &&
        reached == other.reached &&
        riwaya == other.riwaya &&
        studentId == other.studentId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, absentLast30.hashCode);
    _$hash = $jc(_$hash, absentStreak.hashCode);
    _$hash = $jc(_$hash, attendanceStreak.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, followUp.hashCode);
    _$hash = $jc(_$hash, lastName.hashCode);
    _$hash = $jc(_$hash, lastResult.hashCode);
    _$hash = $jc(_$hash, needsRevisionCount.hashCode);
    _$hash = $jc(_$hash, percent.hashCode);
    _$hash = $jc(_$hash, presentLast30.hashCode);
    _$hash = $jc(_$hash, reached.hashCode);
    _$hash = $jc(_$hash, riwaya.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OverviewEntry')
          ..add('absentLast30', absentLast30)
          ..add('absentStreak', absentStreak)
          ..add('attendanceStreak', attendanceStreak)
          ..add('firstName', firstName)
          ..add('followUp', followUp)
          ..add('lastName', lastName)
          ..add('lastResult', lastResult)
          ..add('needsRevisionCount', needsRevisionCount)
          ..add('percent', percent)
          ..add('presentLast30', presentLast30)
          ..add('reached', reached)
          ..add('riwaya', riwaya)
          ..add('studentId', studentId))
        .toString();
  }
}

class OverviewEntryBuilder
    implements Builder<OverviewEntry, OverviewEntryBuilder> {
  _$OverviewEntry? _$v;

  int? _absentLast30;
  int? get absentLast30 => _$this._absentLast30;
  set absentLast30(int? absentLast30) => _$this._absentLast30 = absentLast30;

  int? _absentStreak;
  int? get absentStreak => _$this._absentStreak;
  set absentStreak(int? absentStreak) => _$this._absentStreak = absentStreak;

  int? _attendanceStreak;
  int? get attendanceStreak => _$this._attendanceStreak;
  set attendanceStreak(int? attendanceStreak) =>
      _$this._attendanceStreak = attendanceStreak;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  OverviewEntryFollowUpEnum? _followUp;
  OverviewEntryFollowUpEnum? get followUp => _$this._followUp;
  set followUp(OverviewEntryFollowUpEnum? followUp) =>
      _$this._followUp = followUp;

  String? _lastName;
  String? get lastName => _$this._lastName;
  set lastName(String? lastName) => _$this._lastName = lastName;

  LastResultDtoBuilder? _lastResult;
  LastResultDtoBuilder get lastResult =>
      _$this._lastResult ??= LastResultDtoBuilder();
  set lastResult(LastResultDtoBuilder? lastResult) =>
      _$this._lastResult = lastResult;

  int? _needsRevisionCount;
  int? get needsRevisionCount => _$this._needsRevisionCount;
  set needsRevisionCount(int? needsRevisionCount) =>
      _$this._needsRevisionCount = needsRevisionCount;

  num? _percent;
  num? get percent => _$this._percent;
  set percent(num? percent) => _$this._percent = percent;

  int? _presentLast30;
  int? get presentLast30 => _$this._presentLast30;
  set presentLast30(int? presentLast30) =>
      _$this._presentLast30 = presentLast30;

  ReachedBuilder? _reached;
  ReachedBuilder get reached => _$this._reached ??= ReachedBuilder();
  set reached(ReachedBuilder? reached) => _$this._reached = reached;

  OverviewEntryRiwayaEnum? _riwaya;
  OverviewEntryRiwayaEnum? get riwaya => _$this._riwaya;
  set riwaya(OverviewEntryRiwayaEnum? riwaya) => _$this._riwaya = riwaya;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  OverviewEntryBuilder() {
    OverviewEntry._defaults(this);
  }

  OverviewEntryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _absentLast30 = $v.absentLast30;
      _absentStreak = $v.absentStreak;
      _attendanceStreak = $v.attendanceStreak;
      _firstName = $v.firstName;
      _followUp = $v.followUp;
      _lastName = $v.lastName;
      _lastResult = $v.lastResult?.toBuilder();
      _needsRevisionCount = $v.needsRevisionCount;
      _percent = $v.percent;
      _presentLast30 = $v.presentLast30;
      _reached = $v.reached?.toBuilder();
      _riwaya = $v.riwaya;
      _studentId = $v.studentId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OverviewEntry other) {
    _$v = other as _$OverviewEntry;
  }

  @override
  void update(void Function(OverviewEntryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OverviewEntry build() => _build();

  _$OverviewEntry _build() {
    _$OverviewEntry _$result;
    try {
      _$result = _$v ??
          _$OverviewEntry._(
            absentLast30: BuiltValueNullFieldError.checkNotNull(
                absentLast30, r'OverviewEntry', 'absentLast30'),
            absentStreak: BuiltValueNullFieldError.checkNotNull(
                absentStreak, r'OverviewEntry', 'absentStreak'),
            attendanceStreak: BuiltValueNullFieldError.checkNotNull(
                attendanceStreak, r'OverviewEntry', 'attendanceStreak'),
            firstName: BuiltValueNullFieldError.checkNotNull(
                firstName, r'OverviewEntry', 'firstName'),
            followUp: followUp,
            lastName: BuiltValueNullFieldError.checkNotNull(
                lastName, r'OverviewEntry', 'lastName'),
            lastResult: _lastResult?.build(),
            needsRevisionCount: BuiltValueNullFieldError.checkNotNull(
                needsRevisionCount, r'OverviewEntry', 'needsRevisionCount'),
            percent: BuiltValueNullFieldError.checkNotNull(
                percent, r'OverviewEntry', 'percent'),
            presentLast30: BuiltValueNullFieldError.checkNotNull(
                presentLast30, r'OverviewEntry', 'presentLast30'),
            reached: _reached?.build(),
            riwaya: BuiltValueNullFieldError.checkNotNull(
                riwaya, r'OverviewEntry', 'riwaya'),
            studentId: BuiltValueNullFieldError.checkNotNull(
                studentId, r'OverviewEntry', 'studentId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'lastResult';
        _lastResult?.build();

        _$failedField = 'reached';
        _reached?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'OverviewEntry', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
