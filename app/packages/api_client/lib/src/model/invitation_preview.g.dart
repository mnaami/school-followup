// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_preview.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const InvitationPreviewKindEnum _$invitationPreviewKindEnum_STAFF =
    const InvitationPreviewKindEnum._('STAFF');
const InvitationPreviewKindEnum _$invitationPreviewKindEnum_PARENT =
    const InvitationPreviewKindEnum._('PARENT');

InvitationPreviewKindEnum _$invitationPreviewKindEnumValueOf(String name) {
  switch (name) {
    case 'STAFF':
      return _$invitationPreviewKindEnum_STAFF;
    case 'PARENT':
      return _$invitationPreviewKindEnum_PARENT;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<InvitationPreviewKindEnum> _$invitationPreviewKindEnumValues =
    BuiltSet<InvitationPreviewKindEnum>(const <InvitationPreviewKindEnum>[
  _$invitationPreviewKindEnum_STAFF,
  _$invitationPreviewKindEnum_PARENT,
]);

const InvitationPreviewRoleEnum _$invitationPreviewRoleEnum_ADMIN =
    const InvitationPreviewRoleEnum._('ADMIN');
const InvitationPreviewRoleEnum _$invitationPreviewRoleEnum_TEACHER =
    const InvitationPreviewRoleEnum._('TEACHER');

InvitationPreviewRoleEnum _$invitationPreviewRoleEnumValueOf(String name) {
  switch (name) {
    case 'ADMIN':
      return _$invitationPreviewRoleEnum_ADMIN;
    case 'TEACHER':
      return _$invitationPreviewRoleEnum_TEACHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<InvitationPreviewRoleEnum> _$invitationPreviewRoleEnumValues =
    BuiltSet<InvitationPreviewRoleEnum>(const <InvitationPreviewRoleEnum>[
  _$invitationPreviewRoleEnum_ADMIN,
  _$invitationPreviewRoleEnum_TEACHER,
]);

Serializer<InvitationPreviewKindEnum> _$invitationPreviewKindEnumSerializer =
    _$InvitationPreviewKindEnumSerializer();
Serializer<InvitationPreviewRoleEnum> _$invitationPreviewRoleEnumSerializer =
    _$InvitationPreviewRoleEnumSerializer();

class _$InvitationPreviewKindEnumSerializer
    implements PrimitiveSerializer<InvitationPreviewKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'STAFF': 'STAFF',
    'PARENT': 'PARENT',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'STAFF': 'STAFF',
    'PARENT': 'PARENT',
  };

  @override
  final Iterable<Type> types = const <Type>[InvitationPreviewKindEnum];
  @override
  final String wireName = 'InvitationPreviewKindEnum';

  @override
  Object serialize(Serializers serializers, InvitationPreviewKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  InvitationPreviewKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      InvitationPreviewKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$InvitationPreviewRoleEnumSerializer
    implements PrimitiveSerializer<InvitationPreviewRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ADMIN': 'ADMIN',
    'TEACHER': 'TEACHER',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ADMIN': 'ADMIN',
    'TEACHER': 'TEACHER',
  };

  @override
  final Iterable<Type> types = const <Type>[InvitationPreviewRoleEnum];
  @override
  final String wireName = 'InvitationPreviewRoleEnum';

  @override
  Object serialize(Serializers serializers, InvitationPreviewRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  InvitationPreviewRoleEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      InvitationPreviewRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$InvitationPreview extends InvitationPreview {
  @override
  final String email;
  @override
  final String institutionName;
  @override
  final InvitationPreviewKindEnum kind;
  @override
  final InvitationPreviewRoleEnum? role;

  factory _$InvitationPreview(
          [void Function(InvitationPreviewBuilder)? updates]) =>
      (InvitationPreviewBuilder()..update(updates))._build();

  _$InvitationPreview._(
      {required this.email,
      required this.institutionName,
      required this.kind,
      this.role})
      : super._();
  @override
  InvitationPreview rebuild(void Function(InvitationPreviewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InvitationPreviewBuilder toBuilder() =>
      InvitationPreviewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InvitationPreview &&
        email == other.email &&
        institutionName == other.institutionName &&
        kind == other.kind &&
        role == other.role;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, institutionName.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InvitationPreview')
          ..add('email', email)
          ..add('institutionName', institutionName)
          ..add('kind', kind)
          ..add('role', role))
        .toString();
  }
}

class InvitationPreviewBuilder
    implements Builder<InvitationPreview, InvitationPreviewBuilder> {
  _$InvitationPreview? _$v;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _institutionName;
  String? get institutionName => _$this._institutionName;
  set institutionName(String? institutionName) =>
      _$this._institutionName = institutionName;

  InvitationPreviewKindEnum? _kind;
  InvitationPreviewKindEnum? get kind => _$this._kind;
  set kind(InvitationPreviewKindEnum? kind) => _$this._kind = kind;

  InvitationPreviewRoleEnum? _role;
  InvitationPreviewRoleEnum? get role => _$this._role;
  set role(InvitationPreviewRoleEnum? role) => _$this._role = role;

  InvitationPreviewBuilder() {
    InvitationPreview._defaults(this);
  }

  InvitationPreviewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _email = $v.email;
      _institutionName = $v.institutionName;
      _kind = $v.kind;
      _role = $v.role;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InvitationPreview other) {
    _$v = other as _$InvitationPreview;
  }

  @override
  void update(void Function(InvitationPreviewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InvitationPreview build() => _build();

  _$InvitationPreview _build() {
    final _$result = _$v ??
        _$InvitationPreview._(
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'InvitationPreview', 'email'),
          institutionName: BuiltValueNullFieldError.checkNotNull(
              institutionName, r'InvitationPreview', 'institutionName'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'InvitationPreview', 'kind'),
          role: role,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
