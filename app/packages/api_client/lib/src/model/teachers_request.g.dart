// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'teachers_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TeachersRequest extends TeachersRequest {
  @override
  final BuiltList<String> userIds;

  factory _$TeachersRequest([void Function(TeachersRequestBuilder)? updates]) =>
      (TeachersRequestBuilder()..update(updates))._build();

  _$TeachersRequest._({required this.userIds}) : super._();
  @override
  TeachersRequest rebuild(void Function(TeachersRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TeachersRequestBuilder toBuilder() => TeachersRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TeachersRequest && userIds == other.userIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, userIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TeachersRequest')
          ..add('userIds', userIds))
        .toString();
  }
}

class TeachersRequestBuilder
    implements Builder<TeachersRequest, TeachersRequestBuilder> {
  _$TeachersRequest? _$v;

  ListBuilder<String>? _userIds;
  ListBuilder<String> get userIds => _$this._userIds ??= ListBuilder<String>();
  set userIds(ListBuilder<String>? userIds) => _$this._userIds = userIds;

  TeachersRequestBuilder() {
    TeachersRequest._defaults(this);
  }

  TeachersRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _userIds = $v.userIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TeachersRequest other) {
    _$v = other as _$TeachersRequest;
  }

  @override
  void update(void Function(TeachersRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TeachersRequest build() => _build();

  _$TeachersRequest _build() {
    _$TeachersRequest _$result;
    try {
      _$result = _$v ??
          _$TeachersRequest._(
            userIds: userIds.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'userIds';
        userIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TeachersRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
