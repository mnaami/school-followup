// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_parents_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StudentParentsResponse extends StudentParentsResponse {
  @override
  final BuiltList<LinkedParentDto> linked;
  @override
  final BuiltList<PendingParentDto> pending;

  factory _$StudentParentsResponse(
          [void Function(StudentParentsResponseBuilder)? updates]) =>
      (StudentParentsResponseBuilder()..update(updates))._build();

  _$StudentParentsResponse._({required this.linked, required this.pending})
      : super._();
  @override
  StudentParentsResponse rebuild(
          void Function(StudentParentsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StudentParentsResponseBuilder toBuilder() =>
      StudentParentsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StudentParentsResponse &&
        linked == other.linked &&
        pending == other.pending;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, linked.hashCode);
    _$hash = $jc(_$hash, pending.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StudentParentsResponse')
          ..add('linked', linked)
          ..add('pending', pending))
        .toString();
  }
}

class StudentParentsResponseBuilder
    implements Builder<StudentParentsResponse, StudentParentsResponseBuilder> {
  _$StudentParentsResponse? _$v;

  ListBuilder<LinkedParentDto>? _linked;
  ListBuilder<LinkedParentDto> get linked =>
      _$this._linked ??= ListBuilder<LinkedParentDto>();
  set linked(ListBuilder<LinkedParentDto>? linked) => _$this._linked = linked;

  ListBuilder<PendingParentDto>? _pending;
  ListBuilder<PendingParentDto> get pending =>
      _$this._pending ??= ListBuilder<PendingParentDto>();
  set pending(ListBuilder<PendingParentDto>? pending) =>
      _$this._pending = pending;

  StudentParentsResponseBuilder() {
    StudentParentsResponse._defaults(this);
  }

  StudentParentsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _linked = $v.linked.toBuilder();
      _pending = $v.pending.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StudentParentsResponse other) {
    _$v = other as _$StudentParentsResponse;
  }

  @override
  void update(void Function(StudentParentsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StudentParentsResponse build() => _build();

  _$StudentParentsResponse _build() {
    _$StudentParentsResponse _$result;
    try {
      _$result = _$v ??
          _$StudentParentsResponse._(
            linked: linked.build(),
            pending: pending.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'linked';
        linked.build();
        _$failedField = 'pending';
        pending.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'StudentParentsResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
