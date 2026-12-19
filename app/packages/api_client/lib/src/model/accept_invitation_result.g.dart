// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accept_invitation_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AcceptInvitationResultKindEnum _$acceptInvitationResultKindEnum_STAFF =
    const AcceptInvitationResultKindEnum._('STAFF');
const AcceptInvitationResultKindEnum _$acceptInvitationResultKindEnum_PARENT =
    const AcceptInvitationResultKindEnum._('PARENT');

AcceptInvitationResultKindEnum _$acceptInvitationResultKindEnumValueOf(
    String name) {
  switch (name) {
    case 'STAFF':
      return _$acceptInvitationResultKindEnum_STAFF;
    case 'PARENT':
      return _$acceptInvitationResultKindEnum_PARENT;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AcceptInvitationResultKindEnum>
    _$acceptInvitationResultKindEnumValues = BuiltSet<
        AcceptInvitationResultKindEnum>(const <AcceptInvitationResultKindEnum>[
  _$acceptInvitationResultKindEnum_STAFF,
  _$acceptInvitationResultKindEnum_PARENT,
]);

Serializer<AcceptInvitationResultKindEnum>
    _$acceptInvitationResultKindEnumSerializer =
    _$AcceptInvitationResultKindEnumSerializer();

class _$AcceptInvitationResultKindEnumSerializer
    implements PrimitiveSerializer<AcceptInvitationResultKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'STAFF': 'STAFF',
    'PARENT': 'PARENT',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'STAFF': 'STAFF',
    'PARENT': 'PARENT',
  };

  @override
  final Iterable<Type> types = const <Type>[AcceptInvitationResultKindEnum];
  @override
  final String wireName = 'AcceptInvitationResultKindEnum';

  @override
  Object serialize(
          Serializers serializers, AcceptInvitationResultKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AcceptInvitationResultKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AcceptInvitationResultKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AcceptInvitationResult extends AcceptInvitationResult {
  @override
  final String institutionId;
  @override
  final AcceptInvitationResultKindEnum kind;

  factory _$AcceptInvitationResult(
          [void Function(AcceptInvitationResultBuilder)? updates]) =>
      (AcceptInvitationResultBuilder()..update(updates))._build();

  _$AcceptInvitationResult._({required this.institutionId, required this.kind})
      : super._();
  @override
  AcceptInvitationResult rebuild(
          void Function(AcceptInvitationResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AcceptInvitationResultBuilder toBuilder() =>
      AcceptInvitationResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AcceptInvitationResult &&
        institutionId == other.institutionId &&
        kind == other.kind;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, institutionId.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AcceptInvitationResult')
          ..add('institutionId', institutionId)
          ..add('kind', kind))
        .toString();
  }
}

class AcceptInvitationResultBuilder
    implements Builder<AcceptInvitationResult, AcceptInvitationResultBuilder> {
  _$AcceptInvitationResult? _$v;

  String? _institutionId;
  String? get institutionId => _$this._institutionId;
  set institutionId(String? institutionId) =>
      _$this._institutionId = institutionId;

  AcceptInvitationResultKindEnum? _kind;
  AcceptInvitationResultKindEnum? get kind => _$this._kind;
  set kind(AcceptInvitationResultKindEnum? kind) => _$this._kind = kind;

  AcceptInvitationResultBuilder() {
    AcceptInvitationResult._defaults(this);
  }

  AcceptInvitationResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _institutionId = $v.institutionId;
      _kind = $v.kind;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AcceptInvitationResult other) {
    _$v = other as _$AcceptInvitationResult;
  }

  @override
  void update(void Function(AcceptInvitationResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AcceptInvitationResult build() => _build();

  _$AcceptInvitationResult _build() {
    final _$result = _$v ??
        _$AcceptInvitationResult._(
          institutionId: BuiltValueNullFieldError.checkNotNull(
              institutionId, r'AcceptInvitationResult', 'institutionId'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'AcceptInvitationResult', 'kind'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
