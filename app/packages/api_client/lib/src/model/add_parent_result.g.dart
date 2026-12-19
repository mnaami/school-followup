// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_parent_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AddParentResultStatusEnum _$addParentResultStatusEnum_LINKED =
    const AddParentResultStatusEnum._('LINKED');
const AddParentResultStatusEnum _$addParentResultStatusEnum_INVITED =
    const AddParentResultStatusEnum._('INVITED');

AddParentResultStatusEnum _$addParentResultStatusEnumValueOf(String name) {
  switch (name) {
    case 'LINKED':
      return _$addParentResultStatusEnum_LINKED;
    case 'INVITED':
      return _$addParentResultStatusEnum_INVITED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AddParentResultStatusEnum> _$addParentResultStatusEnumValues =
    BuiltSet<AddParentResultStatusEnum>(const <AddParentResultStatusEnum>[
  _$addParentResultStatusEnum_LINKED,
  _$addParentResultStatusEnum_INVITED,
]);

Serializer<AddParentResultStatusEnum> _$addParentResultStatusEnumSerializer =
    _$AddParentResultStatusEnumSerializer();

class _$AddParentResultStatusEnumSerializer
    implements PrimitiveSerializer<AddParentResultStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'LINKED': 'LINKED',
    'INVITED': 'INVITED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'LINKED': 'LINKED',
    'INVITED': 'INVITED',
  };

  @override
  final Iterable<Type> types = const <Type>[AddParentResultStatusEnum];
  @override
  final String wireName = 'AddParentResultStatusEnum';

  @override
  Object serialize(Serializers serializers, AddParentResultStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AddParentResultStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AddParentResultStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AddParentResult extends AddParentResult {
  @override
  final AddParentResultStatusEnum status;

  factory _$AddParentResult([void Function(AddParentResultBuilder)? updates]) =>
      (AddParentResultBuilder()..update(updates))._build();

  _$AddParentResult._({required this.status}) : super._();
  @override
  AddParentResult rebuild(void Function(AddParentResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AddParentResultBuilder toBuilder() => AddParentResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AddParentResult && status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AddParentResult')
          ..add('status', status))
        .toString();
  }
}

class AddParentResultBuilder
    implements Builder<AddParentResult, AddParentResultBuilder> {
  _$AddParentResult? _$v;

  AddParentResultStatusEnum? _status;
  AddParentResultStatusEnum? get status => _$this._status;
  set status(AddParentResultStatusEnum? status) => _$this._status = status;

  AddParentResultBuilder() {
    AddParentResult._defaults(this);
  }

  AddParentResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AddParentResult other) {
    _$v = other as _$AddParentResult;
  }

  @override
  void update(void Function(AddParentResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AddParentResult build() => _build();

  _$AddParentResult _build() {
    final _$result = _$v ??
        _$AddParentResult._(
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'AddParentResult', 'status'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
