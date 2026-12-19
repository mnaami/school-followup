// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entry_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const EntryDtoKindEnum _$entryDtoKindEnum_NEW = const EntryDtoKindEnum._('NEW');
const EntryDtoKindEnum _$entryDtoKindEnum_REVISION =
    const EntryDtoKindEnum._('REVISION');
const EntryDtoKindEnum _$entryDtoKindEnum_BASELINE =
    const EntryDtoKindEnum._('BASELINE');

EntryDtoKindEnum _$entryDtoKindEnumValueOf(String name) {
  switch (name) {
    case 'NEW':
      return _$entryDtoKindEnum_NEW;
    case 'REVISION':
      return _$entryDtoKindEnum_REVISION;
    case 'BASELINE':
      return _$entryDtoKindEnum_BASELINE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<EntryDtoKindEnum> _$entryDtoKindEnumValues =
    BuiltSet<EntryDtoKindEnum>(const <EntryDtoKindEnum>[
  _$entryDtoKindEnum_NEW,
  _$entryDtoKindEnum_REVISION,
  _$entryDtoKindEnum_BASELINE,
]);

Serializer<EntryDtoKindEnum> _$entryDtoKindEnumSerializer =
    _$EntryDtoKindEnumSerializer();

class _$EntryDtoKindEnumSerializer
    implements PrimitiveSerializer<EntryDtoKindEnum> {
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
  final Iterable<Type> types = const <Type>[EntryDtoKindEnum];
  @override
  final String wireName = 'EntryDtoKindEnum';

  @override
  Object serialize(Serializers serializers, EntryDtoKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  EntryDtoKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      EntryDtoKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$EntryDto extends EntryDto {
  @override
  final Date date;
  @override
  final int fromIdx;
  @override
  final String id;
  @override
  final EntryDtoKindEnum kind;
  @override
  final String label;
  @override
  final String? mistakesNote;
  @override
  final String? privateNote;
  @override
  final String? ratingLabel;
  @override
  final String? ratingLevelId;
  @override
  final String? sessionId;
  @override
  final int toIdx;

  factory _$EntryDto([void Function(EntryDtoBuilder)? updates]) =>
      (EntryDtoBuilder()..update(updates))._build();

  _$EntryDto._(
      {required this.date,
      required this.fromIdx,
      required this.id,
      required this.kind,
      required this.label,
      this.mistakesNote,
      this.privateNote,
      this.ratingLabel,
      this.ratingLevelId,
      this.sessionId,
      required this.toIdx})
      : super._();
  @override
  EntryDto rebuild(void Function(EntryDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EntryDtoBuilder toBuilder() => EntryDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EntryDto &&
        date == other.date &&
        fromIdx == other.fromIdx &&
        id == other.id &&
        kind == other.kind &&
        label == other.label &&
        mistakesNote == other.mistakesNote &&
        privateNote == other.privateNote &&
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
    _$hash = $jc(_$hash, privateNote.hashCode);
    _$hash = $jc(_$hash, ratingLabel.hashCode);
    _$hash = $jc(_$hash, ratingLevelId.hashCode);
    _$hash = $jc(_$hash, sessionId.hashCode);
    _$hash = $jc(_$hash, toIdx.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EntryDto')
          ..add('date', date)
          ..add('fromIdx', fromIdx)
          ..add('id', id)
          ..add('kind', kind)
          ..add('label', label)
          ..add('mistakesNote', mistakesNote)
          ..add('privateNote', privateNote)
          ..add('ratingLabel', ratingLabel)
          ..add('ratingLevelId', ratingLevelId)
          ..add('sessionId', sessionId)
          ..add('toIdx', toIdx))
        .toString();
  }
}

class EntryDtoBuilder implements Builder<EntryDto, EntryDtoBuilder> {
  _$EntryDto? _$v;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  int? _fromIdx;
  int? get fromIdx => _$this._fromIdx;
  set fromIdx(int? fromIdx) => _$this._fromIdx = fromIdx;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  EntryDtoKindEnum? _kind;
  EntryDtoKindEnum? get kind => _$this._kind;
  set kind(EntryDtoKindEnum? kind) => _$this._kind = kind;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  String? _mistakesNote;
  String? get mistakesNote => _$this._mistakesNote;
  set mistakesNote(String? mistakesNote) => _$this._mistakesNote = mistakesNote;

  String? _privateNote;
  String? get privateNote => _$this._privateNote;
  set privateNote(String? privateNote) => _$this._privateNote = privateNote;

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

  EntryDtoBuilder() {
    EntryDto._defaults(this);
  }

  EntryDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _date = $v.date;
      _fromIdx = $v.fromIdx;
      _id = $v.id;
      _kind = $v.kind;
      _label = $v.label;
      _mistakesNote = $v.mistakesNote;
      _privateNote = $v.privateNote;
      _ratingLabel = $v.ratingLabel;
      _ratingLevelId = $v.ratingLevelId;
      _sessionId = $v.sessionId;
      _toIdx = $v.toIdx;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EntryDto other) {
    _$v = other as _$EntryDto;
  }

  @override
  void update(void Function(EntryDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EntryDto build() => _build();

  _$EntryDto _build() {
    final _$result = _$v ??
        _$EntryDto._(
          date:
              BuiltValueNullFieldError.checkNotNull(date, r'EntryDto', 'date'),
          fromIdx: BuiltValueNullFieldError.checkNotNull(
              fromIdx, r'EntryDto', 'fromIdx'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'EntryDto', 'id'),
          kind:
              BuiltValueNullFieldError.checkNotNull(kind, r'EntryDto', 'kind'),
          label: BuiltValueNullFieldError.checkNotNull(
              label, r'EntryDto', 'label'),
          mistakesNote: mistakesNote,
          privateNote: privateNote,
          ratingLabel: ratingLabel,
          ratingLevelId: ratingLevelId,
          sessionId: sessionId,
          toIdx: BuiltValueNullFieldError.checkNotNull(
              toIdx, r'EntryDto', 'toIdx'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
