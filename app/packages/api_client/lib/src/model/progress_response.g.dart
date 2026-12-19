// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ProgressResponseDirectionEnum _$progressResponseDirectionEnum_BACKWARD =
    const ProgressResponseDirectionEnum._('BACKWARD');
const ProgressResponseDirectionEnum _$progressResponseDirectionEnum_FORWARD =
    const ProgressResponseDirectionEnum._('FORWARD');

ProgressResponseDirectionEnum _$progressResponseDirectionEnumValueOf(
    String name) {
  switch (name) {
    case 'BACKWARD':
      return _$progressResponseDirectionEnum_BACKWARD;
    case 'FORWARD':
      return _$progressResponseDirectionEnum_FORWARD;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ProgressResponseDirectionEnum>
    _$progressResponseDirectionEnumValues = BuiltSet<
        ProgressResponseDirectionEnum>(const <ProgressResponseDirectionEnum>[
  _$progressResponseDirectionEnum_BACKWARD,
  _$progressResponseDirectionEnum_FORWARD,
]);

const ProgressResponseRiwayaEnum _$progressResponseRiwayaEnum_WARSH =
    const ProgressResponseRiwayaEnum._('WARSH');
const ProgressResponseRiwayaEnum _$progressResponseRiwayaEnum_HAFS =
    const ProgressResponseRiwayaEnum._('HAFS');

ProgressResponseRiwayaEnum _$progressResponseRiwayaEnumValueOf(String name) {
  switch (name) {
    case 'WARSH':
      return _$progressResponseRiwayaEnum_WARSH;
    case 'HAFS':
      return _$progressResponseRiwayaEnum_HAFS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ProgressResponseRiwayaEnum> _$progressResponseRiwayaEnumValues =
    BuiltSet<ProgressResponseRiwayaEnum>(const <ProgressResponseRiwayaEnum>[
  _$progressResponseRiwayaEnum_WARSH,
  _$progressResponseRiwayaEnum_HAFS,
]);

const ProgressResponseTrackingUnitEnum
    _$progressResponseTrackingUnitEnum_SURAH =
    const ProgressResponseTrackingUnitEnum._('SURAH');
const ProgressResponseTrackingUnitEnum _$progressResponseTrackingUnitEnum_JUZ =
    const ProgressResponseTrackingUnitEnum._('JUZ');
const ProgressResponseTrackingUnitEnum _$progressResponseTrackingUnitEnum_HIZB =
    const ProgressResponseTrackingUnitEnum._('HIZB');
const ProgressResponseTrackingUnitEnum
    _$progressResponseTrackingUnitEnum_SMALL =
    const ProgressResponseTrackingUnitEnum._('SMALL');
const ProgressResponseTrackingUnitEnum
    _$progressResponseTrackingUnitEnum_CUSTOM =
    const ProgressResponseTrackingUnitEnum._('CUSTOM');

ProgressResponseTrackingUnitEnum _$progressResponseTrackingUnitEnumValueOf(
    String name) {
  switch (name) {
    case 'SURAH':
      return _$progressResponseTrackingUnitEnum_SURAH;
    case 'JUZ':
      return _$progressResponseTrackingUnitEnum_JUZ;
    case 'HIZB':
      return _$progressResponseTrackingUnitEnum_HIZB;
    case 'SMALL':
      return _$progressResponseTrackingUnitEnum_SMALL;
    case 'CUSTOM':
      return _$progressResponseTrackingUnitEnum_CUSTOM;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ProgressResponseTrackingUnitEnum>
    _$progressResponseTrackingUnitEnumValues = BuiltSet<
        ProgressResponseTrackingUnitEnum>(const <ProgressResponseTrackingUnitEnum>[
  _$progressResponseTrackingUnitEnum_SURAH,
  _$progressResponseTrackingUnitEnum_JUZ,
  _$progressResponseTrackingUnitEnum_HIZB,
  _$progressResponseTrackingUnitEnum_SMALL,
  _$progressResponseTrackingUnitEnum_CUSTOM,
]);

Serializer<ProgressResponseDirectionEnum>
    _$progressResponseDirectionEnumSerializer =
    _$ProgressResponseDirectionEnumSerializer();
Serializer<ProgressResponseRiwayaEnum> _$progressResponseRiwayaEnumSerializer =
    _$ProgressResponseRiwayaEnumSerializer();
Serializer<ProgressResponseTrackingUnitEnum>
    _$progressResponseTrackingUnitEnumSerializer =
    _$ProgressResponseTrackingUnitEnumSerializer();

class _$ProgressResponseDirectionEnumSerializer
    implements PrimitiveSerializer<ProgressResponseDirectionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'BACKWARD': 'BACKWARD',
    'FORWARD': 'FORWARD',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'BACKWARD': 'BACKWARD',
    'FORWARD': 'FORWARD',
  };

  @override
  final Iterable<Type> types = const <Type>[ProgressResponseDirectionEnum];
  @override
  final String wireName = 'ProgressResponseDirectionEnum';

  @override
  Object serialize(
          Serializers serializers, ProgressResponseDirectionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ProgressResponseDirectionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ProgressResponseDirectionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ProgressResponseRiwayaEnumSerializer
    implements PrimitiveSerializer<ProgressResponseRiwayaEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };

  @override
  final Iterable<Type> types = const <Type>[ProgressResponseRiwayaEnum];
  @override
  final String wireName = 'ProgressResponseRiwayaEnum';

  @override
  Object serialize(Serializers serializers, ProgressResponseRiwayaEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ProgressResponseRiwayaEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ProgressResponseRiwayaEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ProgressResponseTrackingUnitEnumSerializer
    implements PrimitiveSerializer<ProgressResponseTrackingUnitEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'SURAH': 'SURAH',
    'JUZ': 'JUZ',
    'HIZB': 'HIZB',
    'SMALL': 'SMALL',
    'CUSTOM': 'CUSTOM',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'SURAH': 'SURAH',
    'JUZ': 'JUZ',
    'HIZB': 'HIZB',
    'SMALL': 'SMALL',
    'CUSTOM': 'CUSTOM',
  };

  @override
  final Iterable<Type> types = const <Type>[ProgressResponseTrackingUnitEnum];
  @override
  final String wireName = 'ProgressResponseTrackingUnitEnum';

  @override
  Object serialize(
          Serializers serializers, ProgressResponseTrackingUnitEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ProgressResponseTrackingUnitEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ProgressResponseTrackingUnitEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ProgressResponse extends ProgressResponse {
  @override
  final ProgressResponseDirectionEnum direction;
  @override
  final BuiltList<HizbDto> hizbs;
  @override
  final BuiltList<RangeDto> memorized;
  @override
  final BuiltList<RevisionDto> needsRevision;
  @override
  final LabeledRange? nextNew;
  @override
  final num percent;
  @override
  final LabeledRange? reached;
  @override
  final ProgressResponseRiwayaEnum riwaya;
  @override
  final String studentId;
  @override
  final num? targetPercent;
  @override
  final ProgressResponseTrackingUnitEnum trackingUnit;

  factory _$ProgressResponse(
          [void Function(ProgressResponseBuilder)? updates]) =>
      (ProgressResponseBuilder()..update(updates))._build();

  _$ProgressResponse._(
      {required this.direction,
      required this.hizbs,
      required this.memorized,
      required this.needsRevision,
      this.nextNew,
      required this.percent,
      this.reached,
      required this.riwaya,
      required this.studentId,
      this.targetPercent,
      required this.trackingUnit})
      : super._();
  @override
  ProgressResponse rebuild(void Function(ProgressResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProgressResponseBuilder toBuilder() =>
      ProgressResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProgressResponse &&
        direction == other.direction &&
        hizbs == other.hizbs &&
        memorized == other.memorized &&
        needsRevision == other.needsRevision &&
        nextNew == other.nextNew &&
        percent == other.percent &&
        reached == other.reached &&
        riwaya == other.riwaya &&
        studentId == other.studentId &&
        targetPercent == other.targetPercent &&
        trackingUnit == other.trackingUnit;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, direction.hashCode);
    _$hash = $jc(_$hash, hizbs.hashCode);
    _$hash = $jc(_$hash, memorized.hashCode);
    _$hash = $jc(_$hash, needsRevision.hashCode);
    _$hash = $jc(_$hash, nextNew.hashCode);
    _$hash = $jc(_$hash, percent.hashCode);
    _$hash = $jc(_$hash, reached.hashCode);
    _$hash = $jc(_$hash, riwaya.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, targetPercent.hashCode);
    _$hash = $jc(_$hash, trackingUnit.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProgressResponse')
          ..add('direction', direction)
          ..add('hizbs', hizbs)
          ..add('memorized', memorized)
          ..add('needsRevision', needsRevision)
          ..add('nextNew', nextNew)
          ..add('percent', percent)
          ..add('reached', reached)
          ..add('riwaya', riwaya)
          ..add('studentId', studentId)
          ..add('targetPercent', targetPercent)
          ..add('trackingUnit', trackingUnit))
        .toString();
  }
}

class ProgressResponseBuilder
    implements Builder<ProgressResponse, ProgressResponseBuilder> {
  _$ProgressResponse? _$v;

  ProgressResponseDirectionEnum? _direction;
  ProgressResponseDirectionEnum? get direction => _$this._direction;
  set direction(ProgressResponseDirectionEnum? direction) =>
      _$this._direction = direction;

  ListBuilder<HizbDto>? _hizbs;
  ListBuilder<HizbDto> get hizbs => _$this._hizbs ??= ListBuilder<HizbDto>();
  set hizbs(ListBuilder<HizbDto>? hizbs) => _$this._hizbs = hizbs;

  ListBuilder<RangeDto>? _memorized;
  ListBuilder<RangeDto> get memorized =>
      _$this._memorized ??= ListBuilder<RangeDto>();
  set memorized(ListBuilder<RangeDto>? memorized) =>
      _$this._memorized = memorized;

  ListBuilder<RevisionDto>? _needsRevision;
  ListBuilder<RevisionDto> get needsRevision =>
      _$this._needsRevision ??= ListBuilder<RevisionDto>();
  set needsRevision(ListBuilder<RevisionDto>? needsRevision) =>
      _$this._needsRevision = needsRevision;

  LabeledRangeBuilder? _nextNew;
  LabeledRangeBuilder get nextNew => _$this._nextNew ??= LabeledRangeBuilder();
  set nextNew(LabeledRangeBuilder? nextNew) => _$this._nextNew = nextNew;

  num? _percent;
  num? get percent => _$this._percent;
  set percent(num? percent) => _$this._percent = percent;

  LabeledRangeBuilder? _reached;
  LabeledRangeBuilder get reached => _$this._reached ??= LabeledRangeBuilder();
  set reached(LabeledRangeBuilder? reached) => _$this._reached = reached;

  ProgressResponseRiwayaEnum? _riwaya;
  ProgressResponseRiwayaEnum? get riwaya => _$this._riwaya;
  set riwaya(ProgressResponseRiwayaEnum? riwaya) => _$this._riwaya = riwaya;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  num? _targetPercent;
  num? get targetPercent => _$this._targetPercent;
  set targetPercent(num? targetPercent) =>
      _$this._targetPercent = targetPercent;

  ProgressResponseTrackingUnitEnum? _trackingUnit;
  ProgressResponseTrackingUnitEnum? get trackingUnit => _$this._trackingUnit;
  set trackingUnit(ProgressResponseTrackingUnitEnum? trackingUnit) =>
      _$this._trackingUnit = trackingUnit;

  ProgressResponseBuilder() {
    ProgressResponse._defaults(this);
  }

  ProgressResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _direction = $v.direction;
      _hizbs = $v.hizbs.toBuilder();
      _memorized = $v.memorized.toBuilder();
      _needsRevision = $v.needsRevision.toBuilder();
      _nextNew = $v.nextNew?.toBuilder();
      _percent = $v.percent;
      _reached = $v.reached?.toBuilder();
      _riwaya = $v.riwaya;
      _studentId = $v.studentId;
      _targetPercent = $v.targetPercent;
      _trackingUnit = $v.trackingUnit;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProgressResponse other) {
    _$v = other as _$ProgressResponse;
  }

  @override
  void update(void Function(ProgressResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProgressResponse build() => _build();

  _$ProgressResponse _build() {
    _$ProgressResponse _$result;
    try {
      _$result = _$v ??
          _$ProgressResponse._(
            direction: BuiltValueNullFieldError.checkNotNull(
                direction, r'ProgressResponse', 'direction'),
            hizbs: hizbs.build(),
            memorized: memorized.build(),
            needsRevision: needsRevision.build(),
            nextNew: _nextNew?.build(),
            percent: BuiltValueNullFieldError.checkNotNull(
                percent, r'ProgressResponse', 'percent'),
            reached: _reached?.build(),
            riwaya: BuiltValueNullFieldError.checkNotNull(
                riwaya, r'ProgressResponse', 'riwaya'),
            studentId: BuiltValueNullFieldError.checkNotNull(
                studentId, r'ProgressResponse', 'studentId'),
            targetPercent: targetPercent,
            trackingUnit: BuiltValueNullFieldError.checkNotNull(
                trackingUnit, r'ProgressResponse', 'trackingUnit'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'hizbs';
        hizbs.build();
        _$failedField = 'memorized';
        memorized.build();
        _$failedField = 'needsRevision';
        needsRevision.build();
        _$failedField = 'nextNew';
        _nextNew?.build();

        _$failedField = 'reached';
        _reached?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ProgressResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
