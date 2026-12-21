// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MeDto extends MeDto {
  @override
  final int childrenCount;
  @override
  final String displayName;
  @override
  final String email;
  @override
  final bool emailVerified;
  @override
  final String id;
  @override
  final String locale;
  @override
  final int membershipCount;
  @override
  final bool platformAdmin;

  factory _$MeDto([void Function(MeDtoBuilder)? updates]) =>
      (MeDtoBuilder()..update(updates))._build();

  _$MeDto._(
      {required this.childrenCount,
      required this.displayName,
      required this.email,
      required this.emailVerified,
      required this.id,
      required this.locale,
      required this.membershipCount,
      required this.platformAdmin})
      : super._();
  @override
  MeDto rebuild(void Function(MeDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MeDtoBuilder toBuilder() => MeDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MeDto &&
        childrenCount == other.childrenCount &&
        displayName == other.displayName &&
        email == other.email &&
        emailVerified == other.emailVerified &&
        id == other.id &&
        locale == other.locale &&
        membershipCount == other.membershipCount &&
        platformAdmin == other.platformAdmin;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, childrenCount.hashCode);
    _$hash = $jc(_$hash, displayName.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, emailVerified.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, locale.hashCode);
    _$hash = $jc(_$hash, membershipCount.hashCode);
    _$hash = $jc(_$hash, platformAdmin.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MeDto')
          ..add('childrenCount', childrenCount)
          ..add('displayName', displayName)
          ..add('email', email)
          ..add('emailVerified', emailVerified)
          ..add('id', id)
          ..add('locale', locale)
          ..add('membershipCount', membershipCount)
          ..add('platformAdmin', platformAdmin))
        .toString();
  }
}

class MeDtoBuilder implements Builder<MeDto, MeDtoBuilder> {
  _$MeDto? _$v;

  int? _childrenCount;
  int? get childrenCount => _$this._childrenCount;
  set childrenCount(int? childrenCount) =>
      _$this._childrenCount = childrenCount;

  String? _displayName;
  String? get displayName => _$this._displayName;
  set displayName(String? displayName) => _$this._displayName = displayName;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  bool? _emailVerified;
  bool? get emailVerified => _$this._emailVerified;
  set emailVerified(bool? emailVerified) =>
      _$this._emailVerified = emailVerified;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _locale;
  String? get locale => _$this._locale;
  set locale(String? locale) => _$this._locale = locale;

  int? _membershipCount;
  int? get membershipCount => _$this._membershipCount;
  set membershipCount(int? membershipCount) =>
      _$this._membershipCount = membershipCount;

  bool? _platformAdmin;
  bool? get platformAdmin => _$this._platformAdmin;
  set platformAdmin(bool? platformAdmin) =>
      _$this._platformAdmin = platformAdmin;

  MeDtoBuilder() {
    MeDto._defaults(this);
  }

  MeDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _childrenCount = $v.childrenCount;
      _displayName = $v.displayName;
      _email = $v.email;
      _emailVerified = $v.emailVerified;
      _id = $v.id;
      _locale = $v.locale;
      _membershipCount = $v.membershipCount;
      _platformAdmin = $v.platformAdmin;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MeDto other) {
    _$v = other as _$MeDto;
  }

  @override
  void update(void Function(MeDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MeDto build() => _build();

  _$MeDto _build() {
    final _$result = _$v ??
        _$MeDto._(
          childrenCount: BuiltValueNullFieldError.checkNotNull(
              childrenCount, r'MeDto', 'childrenCount'),
          displayName: BuiltValueNullFieldError.checkNotNull(
              displayName, r'MeDto', 'displayName'),
          email:
              BuiltValueNullFieldError.checkNotNull(email, r'MeDto', 'email'),
          emailVerified: BuiltValueNullFieldError.checkNotNull(
              emailVerified, r'MeDto', 'emailVerified'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'MeDto', 'id'),
          locale:
              BuiltValueNullFieldError.checkNotNull(locale, r'MeDto', 'locale'),
          membershipCount: BuiltValueNullFieldError.checkNotNull(
              membershipCount, r'MeDto', 'membershipCount'),
          platformAdmin: BuiltValueNullFieldError.checkNotNull(
              platformAdmin, r'MeDto', 'platformAdmin'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
