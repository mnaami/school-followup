// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parent_home_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ParentHomeResponse extends ParentHomeResponse {
  @override
  final BuiltList<ChildCardDto> children;
  @override
  final BuiltList<NotificationDto> latestNotifications;
  @override
  final int unreadNotifications;

  factory _$ParentHomeResponse(
          [void Function(ParentHomeResponseBuilder)? updates]) =>
      (ParentHomeResponseBuilder()..update(updates))._build();

  _$ParentHomeResponse._(
      {required this.children,
      required this.latestNotifications,
      required this.unreadNotifications})
      : super._();
  @override
  ParentHomeResponse rebuild(
          void Function(ParentHomeResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ParentHomeResponseBuilder toBuilder() =>
      ParentHomeResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ParentHomeResponse &&
        children == other.children &&
        latestNotifications == other.latestNotifications &&
        unreadNotifications == other.unreadNotifications;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, children.hashCode);
    _$hash = $jc(_$hash, latestNotifications.hashCode);
    _$hash = $jc(_$hash, unreadNotifications.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ParentHomeResponse')
          ..add('children', children)
          ..add('latestNotifications', latestNotifications)
          ..add('unreadNotifications', unreadNotifications))
        .toString();
  }
}

class ParentHomeResponseBuilder
    implements Builder<ParentHomeResponse, ParentHomeResponseBuilder> {
  _$ParentHomeResponse? _$v;

  ListBuilder<ChildCardDto>? _children;
  ListBuilder<ChildCardDto> get children =>
      _$this._children ??= ListBuilder<ChildCardDto>();
  set children(ListBuilder<ChildCardDto>? children) =>
      _$this._children = children;

  ListBuilder<NotificationDto>? _latestNotifications;
  ListBuilder<NotificationDto> get latestNotifications =>
      _$this._latestNotifications ??= ListBuilder<NotificationDto>();
  set latestNotifications(ListBuilder<NotificationDto>? latestNotifications) =>
      _$this._latestNotifications = latestNotifications;

  int? _unreadNotifications;
  int? get unreadNotifications => _$this._unreadNotifications;
  set unreadNotifications(int? unreadNotifications) =>
      _$this._unreadNotifications = unreadNotifications;

  ParentHomeResponseBuilder() {
    ParentHomeResponse._defaults(this);
  }

  ParentHomeResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _children = $v.children.toBuilder();
      _latestNotifications = $v.latestNotifications.toBuilder();
      _unreadNotifications = $v.unreadNotifications;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ParentHomeResponse other) {
    _$v = other as _$ParentHomeResponse;
  }

  @override
  void update(void Function(ParentHomeResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ParentHomeResponse build() => _build();

  _$ParentHomeResponse _build() {
    _$ParentHomeResponse _$result;
    try {
      _$result = _$v ??
          _$ParentHomeResponse._(
            children: children.build(),
            latestNotifications: latestNotifications.build(),
            unreadNotifications: BuiltValueNullFieldError.checkNotNull(
                unreadNotifications,
                r'ParentHomeResponse',
                'unreadNotifications'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'children';
        children.build();
        _$failedField = 'latestNotifications';
        latestNotifications.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ParentHomeResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
