// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parent_history_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ParentHistoryResponse extends ParentHistoryResponse {
  @override
  final BuiltList<ParentEntryDto> entries;

  factory _$ParentHistoryResponse(
          [void Function(ParentHistoryResponseBuilder)? updates]) =>
      (ParentHistoryResponseBuilder()..update(updates))._build();

  _$ParentHistoryResponse._({required this.entries}) : super._();
  @override
  ParentHistoryResponse rebuild(
          void Function(ParentHistoryResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ParentHistoryResponseBuilder toBuilder() =>
      ParentHistoryResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ParentHistoryResponse && entries == other.entries;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, entries.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ParentHistoryResponse')
          ..add('entries', entries))
        .toString();
  }
}

class ParentHistoryResponseBuilder
    implements Builder<ParentHistoryResponse, ParentHistoryResponseBuilder> {
  _$ParentHistoryResponse? _$v;

  ListBuilder<ParentEntryDto>? _entries;
  ListBuilder<ParentEntryDto> get entries =>
      _$this._entries ??= ListBuilder<ParentEntryDto>();
  set entries(ListBuilder<ParentEntryDto>? entries) =>
      _$this._entries = entries;

  ParentHistoryResponseBuilder() {
    ParentHistoryResponse._defaults(this);
  }

  ParentHistoryResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _entries = $v.entries.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ParentHistoryResponse other) {
    _$v = other as _$ParentHistoryResponse;
  }

  @override
  void update(void Function(ParentHistoryResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ParentHistoryResponse build() => _build();

  _$ParentHistoryResponse _build() {
    _$ParentHistoryResponse _$result;
    try {
      _$result = _$v ??
          _$ParentHistoryResponse._(
            entries: entries.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'entries';
        entries.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ParentHistoryResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
