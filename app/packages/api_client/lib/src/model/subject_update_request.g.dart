// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subject_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SubjectUpdateRequest extends SubjectUpdateRequest {
  @override
  final String nameAr;

  factory _$SubjectUpdateRequest(
          [void Function(SubjectUpdateRequestBuilder)? updates]) =>
      (SubjectUpdateRequestBuilder()..update(updates))._build();

  _$SubjectUpdateRequest._({required this.nameAr}) : super._();
  @override
  SubjectUpdateRequest rebuild(
          void Function(SubjectUpdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SubjectUpdateRequestBuilder toBuilder() =>
      SubjectUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SubjectUpdateRequest && nameAr == other.nameAr;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, nameAr.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SubjectUpdateRequest')
          ..add('nameAr', nameAr))
        .toString();
  }
}

class SubjectUpdateRequestBuilder
    implements Builder<SubjectUpdateRequest, SubjectUpdateRequestBuilder> {
  _$SubjectUpdateRequest? _$v;

  String? _nameAr;
  String? get nameAr => _$this._nameAr;
  set nameAr(String? nameAr) => _$this._nameAr = nameAr;

  SubjectUpdateRequestBuilder() {
    SubjectUpdateRequest._defaults(this);
  }

  SubjectUpdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _nameAr = $v.nameAr;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SubjectUpdateRequest other) {
    _$v = other as _$SubjectUpdateRequest;
  }

  @override
  void update(void Function(SubjectUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SubjectUpdateRequest build() => _build();

  _$SubjectUpdateRequest _build() {
    final _$result = _$v ??
        _$SubjectUpdateRequest._(
          nameAr: BuiltValueNullFieldError.checkNotNull(
              nameAr, r'SubjectUpdateRequest', 'nameAr'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
