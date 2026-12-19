// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$HistoryResponse extends HistoryResponse {
  @override
  final BuiltList<AttendanceDto> attendance;
  @override
  final BuiltList<EntryDto> entries;

  factory _$HistoryResponse([void Function(HistoryResponseBuilder)? updates]) =>
      (HistoryResponseBuilder()..update(updates))._build();

  _$HistoryResponse._({required this.attendance, required this.entries})
      : super._();
  @override
  HistoryResponse rebuild(void Function(HistoryResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  HistoryResponseBuilder toBuilder() => HistoryResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is HistoryResponse &&
        attendance == other.attendance &&
        entries == other.entries;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, attendance.hashCode);
    _$hash = $jc(_$hash, entries.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'HistoryResponse')
          ..add('attendance', attendance)
          ..add('entries', entries))
        .toString();
  }
}

class HistoryResponseBuilder
    implements Builder<HistoryResponse, HistoryResponseBuilder> {
  _$HistoryResponse? _$v;

  ListBuilder<AttendanceDto>? _attendance;
  ListBuilder<AttendanceDto> get attendance =>
      _$this._attendance ??= ListBuilder<AttendanceDto>();
  set attendance(ListBuilder<AttendanceDto>? attendance) =>
      _$this._attendance = attendance;

  ListBuilder<EntryDto>? _entries;
  ListBuilder<EntryDto> get entries =>
      _$this._entries ??= ListBuilder<EntryDto>();
  set entries(ListBuilder<EntryDto>? entries) => _$this._entries = entries;

  HistoryResponseBuilder() {
    HistoryResponse._defaults(this);
  }

  HistoryResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _attendance = $v.attendance.toBuilder();
      _entries = $v.entries.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(HistoryResponse other) {
    _$v = other as _$HistoryResponse;
  }

  @override
  void update(void Function(HistoryResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  HistoryResponse build() => _build();

  _$HistoryResponse _build() {
    _$HistoryResponse _$result;
    try {
      _$result = _$v ??
          _$HistoryResponse._(
            attendance: attendance.build(),
            entries: entries.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'attendance';
        attendance.build();
        _$failedField = 'entries';
        entries.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'HistoryResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
