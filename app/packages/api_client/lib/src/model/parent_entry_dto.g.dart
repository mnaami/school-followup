// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parent_entry_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ParentEntryDtoKindEnum _$parentEntryDtoKindEnum_NEW =
    const ParentEntryDtoKindEnum._('NEW');
const ParentEntryDtoKindEnum _$parentEntryDtoKindEnum_REVISION =
    const ParentEntryDtoKindEnum._('REVISION');
const ParentEntryDtoKindEnum _$parentEntryDtoKindEnum_BASELINE =
    const ParentEntryDtoKindEnum._('BASELINE');

ParentEntryDtoKindEnum _$parentEntryDtoKindEnumValueOf(String name) {
  switch (name) {
    case 'NEW':
      return _$parentEntryDtoKindEnum_NEW;
    case 'REVISION':
      return _$parentEntryDtoKindEnum_REVISION;
    case 'BASELINE':
      return _$parentEntryDtoKindEnum_BASELINE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ParentEntryDtoKindEnum> _$parentEntryDtoKindEnumValues =
    BuiltSet<ParentEntryDtoKindEnum>(const <ParentEntryDtoKindEnum>[
  _$parentEntryDtoKindEnum_NEW,
  _$parentEntryDtoKindEnum_REVISION,
  _$parentEntryDtoKindEnum_BASELINE,
]);

Serializer<ParentEntryDtoKindEnum> _$parentEntryDtoKindEnumSerializer =
    _$ParentEntryDtoKindEnumSerializer();

class _$ParentEntryDtoKindEnumSerializer
    implements PrimitiveSerializer<ParentEntryDtoKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'NEW': 'NEW',
    'REVISION': 'REVISION',
    'BASELINE': 'BASELINE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'NEW': 'NEW',
    'REVISION': 'REVISION',
    'BASELINE': 'BASELINE',
  };

  @override
  final Iterable<Type> types = const <Type>[ParentEntryDtoKindEnum];
  @override
  final String wireName = 'ParentEntryDtoKindEnum';

  @override
  Object serialize(Serializers serializers, ParentEntryDtoKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ParentEntryDtoKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ParentEntryDtoKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ParentEntryDto extends ParentEntryDto {
  @override
  final Date date;
  @override
  final int fromIdx;
  @override
  final String id;
  @override
  final ParentEntryDtoKindEnum kind;
  @override
  final String label;
  @override
  final String? mistakesNote;
  @override
  final String? ratingLabel;
  @override
  final String? ratingLevelId;
  @override
  final String? sessionId;
  @override
  final int toIdx;

  factory _$ParentEntryDto([void Function(ParentEntryDtoBuilder)? updates]) =>
      (ParentEntryDtoBuilder()..update(updates))._build();

  _$ParentEntryDto._(
      {required this.date,
      required this.fromIdx,
      required this.id,
      required this.kind,
      required this.label,
      this.mistakesNote,
      this.ratingLabel,
      this.ratingLevelId,
      this.sessionId,
      required this.toIdx})
      : super._();
  @override
  ParentEntryDto rebuild(void Function(ParentEntryDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ParentEntryDtoBuilder toBuilder() => ParentEntryDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ParentEntryDto &&
        date == other.date &&
        fromIdx == other.fromIdx &&
        id == other.id &&
        kind == other.kind &&
        label == other.label &&
        mistakesNote == other.mistakesNote &&
        ratingLabel == other.ratingLabel &&
        ratingLevelId == other.ratingLevelId &&
        sessionId == other.sessionId &&
        toIdx == other.toIdx;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, fromIdx.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, mistakesNote.hashCode);
    _$hash = $jc(_$hash, ratingLabel.hashCode);
    _$hash = $jc(_$hash, ratingLevelId.hashCode);
    _$hash = $jc(_$hash, sessionId.hashCode);
    _$hash = $jc(_$hash, toIdx.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ParentEntryDto')
          ..add('date', date)
          ..add('fromIdx', fromIdx)
          ..add('id', id)
          ..add('kind', kind)
          ..add('label', label)
          ..add('mistakesNote', mistakesNote)
          ..add('ratingLabel', ratingLabel)
          ..add('ratingLevelId', ratingLevelId)
          ..add('sessionId', sessionId)
          ..add('toIdx', toIdx))
        .toString();
  }
}

class ParentEntryDtoBuilder
    implements Builder<ParentEntryDto, ParentEntryDtoBuilder> {
  _$ParentEntryDto? _$v;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  int? _fromIdx;
  int? get fromIdx => _$this._fromIdx;
  set fromIdx(int? fromIdx) => _$this._fromIdx = fromIdx;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ParentEntryDtoKindEnum? _kind;
  ParentEntryDtoKindEnum? get kind => _$this._kind;
  set kind(ParentEntryDtoKindEnum? kind) => _$this._kind = kind;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  String? _mistakesNote;
  String? get mistakesNote => _$this._mistakesNote;
  set mistakesNote(String? mistakesNote) => _$this._mistakesNote = mistakesNote;

  String? _ratingLabel;
  String? get ratingLabel => _$this._ratingLabel;
  set ratingLabel(String? ratingLabel) => _$this._ratingLabel = ratingLabel;

  String? _ratingLevelId;
  String? get ratingLevelId => _$this._ratingLevelId;
  set ratingLevelId(String? ratingLevelId) =>
      _$this._ratingLevelId = ratingLevelId;

  String? _sessionId;
  String? get sessionId => _$this._sessionId;
  set sessionId(String? sessionId) => _$this._sessionId = sessionId;

  int? _toIdx;
  int? get toIdx => _$this._toIdx;
  set toIdx(int? toIdx) => _$this._toIdx = toIdx;

  ParentEntryDtoBuilder() {
    ParentEntryDto._defaults(this);
  }

  ParentEntryDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _date = $v.date;
      _fromIdx = $v.fromIdx;
      _id = $v.id;
      _kind = $v.kind;
      _label = $v.label;
      _mistakesNote = $v.mistakesNote;
      _ratingLabel = $v.ratingLabel;
      _ratingLevelId = $v.ratingLevelId;
      _sessionId = $v.sessionId;
      _toIdx = $v.toIdx;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ParentEntryDto other) {
    _$v = other as _$ParentEntryDto;
  }

  @override
  void update(void Function(ParentEntryDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ParentEntryDto build() => _build();

  _$ParentEntryDto _build() {
    final _$result = _$v ??
        _$ParentEntryDto._(
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'ParentEntryDto', 'date'),
          fromIdx: BuiltValueNullFieldError.checkNotNull(
              fromIdx, r'ParentEntryDto', 'fromIdx'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'ParentEntryDto', 'id'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'ParentEntryDto', 'kind'),
          label: BuiltValueNullFieldError.checkNotNull(
              label, r'ParentEntryDto', 'label'),
          mistakesNote: mistakesNote,
          ratingLabel: ratingLabel,
          ratingLevelId: ratingLevelId,
          sessionId: sessionId,
          toIdx: BuiltValueNullFieldError.checkNotNull(
              toIdx, r'ParentEntryDto', 'toIdx'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
