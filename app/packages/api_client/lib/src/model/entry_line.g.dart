// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entry_line.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const EntryLineKindEnum _$entryLineKindEnum_NEW =
    const EntryLineKindEnum._('NEW');
const EntryLineKindEnum _$entryLineKindEnum_REVISION =
    const EntryLineKindEnum._('REVISION');

EntryLineKindEnum _$entryLineKindEnumValueOf(String name) {
  switch (name) {
    case 'NEW':
      return _$entryLineKindEnum_NEW;
    case 'REVISION':
      return _$entryLineKindEnum_REVISION;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<EntryLineKindEnum> _$entryLineKindEnumValues =
    BuiltSet<EntryLineKindEnum>(const <EntryLineKindEnum>[
  _$entryLineKindEnum_NEW,
  _$entryLineKindEnum_REVISION,
]);

Serializer<EntryLineKindEnum> _$entryLineKindEnumSerializer =
    _$EntryLineKindEnumSerializer();

class _$EntryLineKindEnumSerializer
    implements PrimitiveSerializer<EntryLineKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'NEW': 'NEW',
    'REVISION': 'REVISION',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'NEW': 'NEW',
    'REVISION': 'REVISION',
  };

  @override
  final Iterable<Type> types = const <Type>[EntryLineKindEnum];
  @override
  final String wireName = 'EntryLineKindEnum';

  @override
  Object serialize(Serializers serializers, EntryLineKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  EntryLineKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      EntryLineKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$EntryLine extends EntryLine {
  @override
  final int fromIdx;
  @override
  final String id;
  @override
  final EntryLineKindEnum kind;
  @override
  final String? mistakesNote;
  @override
  final String? privateNote;
  @override
  final String ratingLevelId;
  @override
  final int toIdx;

  factory _$EntryLine([void Function(EntryLineBuilder)? updates]) =>
      (EntryLineBuilder()..update(updates))._build();

  _$EntryLine._(
      {required this.fromIdx,
      required this.id,
      required this.kind,
      this.mistakesNote,
      this.privateNote,
      required this.ratingLevelId,
      required this.toIdx})
      : super._();
  @override
  EntryLine rebuild(void Function(EntryLineBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EntryLineBuilder toBuilder() => EntryLineBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EntryLine &&
        fromIdx == other.fromIdx &&
        id == other.id &&
        kind == other.kind &&
        mistakesNote == other.mistakesNote &&
        privateNote == other.privateNote &&
        ratingLevelId == other.ratingLevelId &&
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
    _$hash = $jc(_$hash, toIdx.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EntryLine')
          ..add('fromIdx', fromIdx)
          ..add('id', id)
          ..add('kind', kind)
          ..add('mistakesNote', mistakesNote)
          ..add('privateNote', privateNote)
          ..add('ratingLevelId', ratingLevelId)
          ..add('toIdx', toIdx))
        .toString();
  }
}

class EntryLineBuilder implements Builder<EntryLine, EntryLineBuilder> {
  _$EntryLine? _$v;

  int? _fromIdx;
  int? get fromIdx => _$this._fromIdx;
  set fromIdx(int? fromIdx) => _$this._fromIdx = fromIdx;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  EntryLineKindEnum? _kind;
  EntryLineKindEnum? get kind => _$this._kind;
  set kind(EntryLineKindEnum? kind) => _$this._kind = kind;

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

  int? _toIdx;
  int? get toIdx => _$this._toIdx;
  set toIdx(int? toIdx) => _$this._toIdx = toIdx;

  EntryLineBuilder() {
    EntryLine._defaults(this);
  }

  EntryLineBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fromIdx = $v.fromIdx;
      _id = $v.id;
      _kind = $v.kind;
      _mistakesNote = $v.mistakesNote;
      _privateNote = $v.privateNote;
      _ratingLevelId = $v.ratingLevelId;
      _toIdx = $v.toIdx;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EntryLine other) {
    _$v = other as _$EntryLine;
  }

  @override
  void update(void Function(EntryLineBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EntryLine build() => _build();

  _$EntryLine _build() {
    final _$result = _$v ??
        _$EntryLine._(
          fromIdx: BuiltValueNullFieldError.checkNotNull(
              fromIdx, r'EntryLine', 'fromIdx'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'EntryLine', 'id'),
          kind:
              BuiltValueNullFieldError.checkNotNull(kind, r'EntryLine', 'kind'),
          mistakesNote: mistakesNote,
          privateNote: privateNote,
          ratingLevelId: BuiltValueNullFieldError.checkNotNull(
              ratingLevelId, r'EntryLine', 'ratingLevelId'),
          toIdx: BuiltValueNullFieldError.checkNotNull(
              toIdx, r'EntryLine', 'toIdx'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
