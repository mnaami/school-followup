// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ScheduleRequest extends ScheduleRequest {
  @override
  final BuiltList<SlotDto> slots;

  factory _$ScheduleRequest([void Function(ScheduleRequestBuilder)? updates]) =>
      (ScheduleRequestBuilder()..update(updates))._build();

  _$ScheduleRequest._({required this.slots}) : super._();
  @override
  ScheduleRequest rebuild(void Function(ScheduleRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ScheduleRequestBuilder toBuilder() => ScheduleRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ScheduleRequest && slots == other.slots;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, slots.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ScheduleRequest')
          ..add('slots', slots))
        .toString();
  }
}

class ScheduleRequestBuilder
    implements Builder<ScheduleRequest, ScheduleRequestBuilder> {
  _$ScheduleRequest? _$v;

  ListBuilder<SlotDto>? _slots;
  ListBuilder<SlotDto> get slots => _$this._slots ??= ListBuilder<SlotDto>();
  set slots(ListBuilder<SlotDto>? slots) => _$this._slots = slots;

  ScheduleRequestBuilder() {
    ScheduleRequest._defaults(this);
  }

  ScheduleRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _slots = $v.slots.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ScheduleRequest other) {
    _$v = other as _$ScheduleRequest;
  }

  @override
  void update(void Function(ScheduleRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ScheduleRequest build() => _build();

  _$ScheduleRequest _build() {
    _$ScheduleRequest _$result;
    try {
      _$result = _$v ??
          _$ScheduleRequest._(
            slots: slots.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'slots';
        slots.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ScheduleRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
