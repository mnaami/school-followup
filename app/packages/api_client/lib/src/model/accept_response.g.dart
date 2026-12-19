// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accept_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AcceptResponse extends AcceptResponse {
  @override
  final String institutionId;

  factory _$AcceptResponse([void Function(AcceptResponseBuilder)? updates]) =>
      (AcceptResponseBuilder()..update(updates))._build();

  _$AcceptResponse._({required this.institutionId}) : super._();
  @override
  AcceptResponse rebuild(void Function(AcceptResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AcceptResponseBuilder toBuilder() => AcceptResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AcceptResponse && institutionId == other.institutionId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, institutionId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AcceptResponse')
          ..add('institutionId', institutionId))
        .toString();
  }
}

class AcceptResponseBuilder
    implements Builder<AcceptResponse, AcceptResponseBuilder> {
  _$AcceptResponse? _$v;

  String? _institutionId;
  String? get institutionId => _$this._institutionId;
  set institutionId(String? institutionId) =>
      _$this._institutionId = institutionId;

  AcceptResponseBuilder() {
    AcceptResponse._defaults(this);
  }

  AcceptResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _institutionId = $v.institutionId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AcceptResponse other) {
    _$v = other as _$AcceptResponse;
  }

  @override
  void update(void Function(AcceptResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AcceptResponse build() => _build();

  _$AcceptResponse _build() {
    final _$result = _$v ??
        _$AcceptResponse._(
          institutionId: BuiltValueNullFieldError.checkNotNull(
              institutionId, r'AcceptResponse', 'institutionId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
