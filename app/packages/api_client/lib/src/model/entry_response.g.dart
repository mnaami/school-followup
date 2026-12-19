// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entry_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const EntryResponseKindEnum _$entryResponseKindEnum_NEW =
    const EntryResponseKindEnum._('NEW');
const EntryResponseKindEnum _$entryResponseKindEnum_REVISION =
    const EntryResponseKindEnum._('REVISION');
const EntryResponseKindEnum _$entryResponseKindEnum_BASELINE =
    const EntryResponseKindEnum._('BASELINE');

EntryResponseKindEnum _$entryResponseKindEnumValueOf(String name) {
  switch (name) {
    case 'NEW':
      return _$entryResponseKindEnum_NEW;
    case 'REVISION':
      return _$entryResponseKindEnum_REVISION;
    case 'BASELINE':
      return _$entryResponseKindEnum_BASELINE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<EntryResponseKindEnum> _$entryResponseKindEnumValues =
    BuiltSet<EntryResponseKindEnum>(const <EntryResponseKindEnum>[
  _$entryResponseKindEnum_NEW,
  _$entryResponseKindEnum_REVISION,
  _$entryResponseKindEnum_BASELINE,
]);

Serializer<EntryResponseKindEnum> _$entryResponseKindEnumSerializer =
    _$EntryResponseKindEnumSerializer();

class _$EntryResponseKindEnumSerializer
    implements PrimitiveSerializer<EntryResponseKindEnum> {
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
  final Iterable<Type> types = const <Type>[EntryResponseKindEnum];
  @override
  final String wireName = 'EntryResponseKindEnum';

  @override
  Object serialize(Serializers serializers, EntryResponseKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  EntryResponseKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      EntryResponseKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$EntryResponse extends EntryResponse {
  @override
  final int fromIdx;
  @override
  final String id;
  @override
  final EntryResponseKindEnum kind;
  @override
  final String? mistakesNote;
  @override
  final String? privateNote;
  @override
  final String? ratingLevelId;
  @override
  final DateTime recordedAt;
  @override
  final String recordedBy;
  @override
  final int toIdx;

  factory _$EntryResponse([void Function(EntryResponseBuilder)? updates]) =>
      (EntryResponseBuilder()..update(updates))._build();

  _$EntryResponse._(
      {required this.fromIdx,
      required this.id,
      required this.kind,
      this.mistakesNote,
      this.privateNote,
      this.ratingLevelId,
      required this.recordedAt,
      required this.recordedBy,
      required this.toIdx})
      : super._();
  @override
  EntryResponse rebuild(void Function(EntryResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EntryResponseBuilder toBuilder() => EntryResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EntryResponse &&
        fromIdx == other.fromIdx &&
        id == other.id &&
        kind == other.kind &&
        mistakesNote == other.mistakesNote &&
        privateNote == other.privateNote &&
        ratingLevelId == other.ratingLevelId &&
        recordedAt == other.recordedAt &&
        recordedBy == other.recordedBy &&
        toIdx == other.toIdx;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, fromIdx.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, mistakesNote.hashCode);
    _$hash = $jc(_$hash, privateNote.hashCode);
    _$hash = $jc(_$hash, ratingLevelId.hashCode);
    _$hash = $jc(_$hash, recordedAt.hashCode);
    _$hash = $jc(_$hash, recordedBy.hashCode);
    _$hash = $jc(_$hash, toIdx.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EntryResponse')
          ..add('fromIdx', fromIdx)
          ..add('id', id)
          ..add('kind', kind)
          ..add('mistakesNote', mistakesNote)
          ..add('privateNote', privateNote)
          ..add('ratingLevelId', ratingLevelId)
          ..add('recordedAt', recordedAt)
          ..add('recordedBy', recordedBy)
          ..add('toIdx', toIdx))
        .toString();
  }
}

class EntryResponseBuilder
    implements Builder<EntryResponse, EntryResponseBuilder> {
  _$EntryResponse? _$v;

  int? _fromIdx;
  int? get fromIdx => _$this._fromIdx;
  set fromIdx(int? fromIdx) => _$this._fromIdx = fromIdx;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  EntryResponseKindEnum? _kind;
  EntryResponseKindEnum? get kind => _$this._kind;
  set kind(EntryResponseKindEnum? kind) => _$this._kind = kind;

  String? _mistakesNote;
  String? get mistakesNote => _$this._mistakesNote;
  set mistakesNote(String? mistakesNote) => _$this._mistakesNote = mistakesNote;

  String? _privateNote;
  String? get privateNote => _$this._privateNote;
  set privateNote(String? privateNote) => _$this._privateNote = privateNote;

  String? _ratingLevelId;
  String? get ratingLevelId => _$this._ratingLevelId;
  set ratingLevelId(String? ratingLevelId) =>
      _$this._ratingLevelId = ratingLevelId;

  DateTime? _recordedAt;
  DateTime? get recordedAt => _$this._recordedAt;
  set recordedAt(DateTime? recordedAt) => _$this._recordedAt = recordedAt;

  String? _recordedBy;
  String? get recordedBy => _$this._recordedBy;
  set recordedBy(String? recordedBy) => _$this._recordedBy = recordedBy;

  int? _toIdx;
  int? get toIdx => _$this._toIdx;
  set toIdx(int? toIdx) => _$this._toIdx = toIdx;

  EntryResponseBuilder() {
    EntryResponse._defaults(this);
  }

  EntryResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fromIdx = $v.fromIdx;
      _id = $v.id;
      _kind = $v.kind;
      _mistakesNote = $v.mistakesNote;
      _privateNote = $v.privateNote;
      _ratingLevelId = $v.ratingLevelId;
      _recordedAt = $v.recordedAt;
      _recordedBy = $v.recordedBy;
      _toIdx = $v.toIdx;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EntryResponse other) {
    _$v = other as _$EntryResponse;
  }

  @override
  void update(void Function(EntryResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EntryResponse build() => _build();

  _$EntryResponse _build() {
    final _$result = _$v ??
        _$EntryResponse._(
          fromIdx: BuiltValueNullFieldError.checkNotNull(
              fromIdx, r'EntryResponse', 'fromIdx'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'EntryResponse', 'id'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'EntryResponse', 'kind'),
          mistakesNote: mistakesNote,
          privateNote: privateNote,
          ratingLevelId: ratingLevelId,
          recordedAt: BuiltValueNullFieldError.checkNotNull(
              recordedAt, r'EntryResponse', 'recordedAt'),
          recordedBy: BuiltValueNullFieldError.checkNotNull(
              recordedBy, r'EntryResponse', 'recordedBy'),
          toIdx: BuiltValueNullFieldError.checkNotNull(
              toIdx, r'EntryResponse', 'toIdx'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
