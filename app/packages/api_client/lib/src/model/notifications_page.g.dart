// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NotificationsPage extends NotificationsPage {
  @override
  final BuiltList<NotificationDto> items;
  @override
  final int unreadCount;

  factory _$NotificationsPage(
          [void Function(NotificationsPageBuilder)? updates]) =>
      (NotificationsPageBuilder()..update(updates))._build();

  _$NotificationsPage._({required this.items, required this.unreadCount})
      : super._();
  @override
  NotificationsPage rebuild(void Function(NotificationsPageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NotificationsPageBuilder toBuilder() =>
      NotificationsPageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NotificationsPage &&
        items == other.items &&
        unreadCount == other.unreadCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, unreadCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NotificationsPage')
          ..add('items', items)
          ..add('unreadCount', unreadCount))
        .toString();
  }
}

class NotificationsPageBuilder
    implements Builder<NotificationsPage, NotificationsPageBuilder> {
  _$NotificationsPage? _$v;

  ListBuilder<NotificationDto>? _items;
  ListBuilder<NotificationDto> get items =>
      _$this._items ??= ListBuilder<NotificationDto>();
  set items(ListBuilder<NotificationDto>? items) => _$this._items = items;

  int? _unreadCount;
  int? get unreadCount => _$this._unreadCount;
  set unreadCount(int? unreadCount) => _$this._unreadCount = unreadCount;

  NotificationsPageBuilder() {
    NotificationsPage._defaults(this);
  }

  NotificationsPageBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _unreadCount = $v.unreadCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NotificationsPage other) {
    _$v = other as _$NotificationsPage;
  }

  @override
  void update(void Function(NotificationsPageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NotificationsPage build() => _build();

  _$NotificationsPage _build() {
    _$NotificationsPage _$result;
    try {
      _$result = _$v ??
          _$NotificationsPage._(
            items: items.build(),
            unreadCount: BuiltValueNullFieldError.checkNotNull(
                unreadCount, r'NotificationsPage', 'unreadCount'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'NotificationsPage', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
