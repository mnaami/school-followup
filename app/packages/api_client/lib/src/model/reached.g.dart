// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reached.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Reached extends Reached {
  @override
  final String label;

  factory _$Reached([void Function(ReachedBuilder)? updates]) =>
      (ReachedBuilder()..update(updates))._build();

  _$Reached._({required this.label}) : super._();
  @override
  Reached rebuild(void Function(ReachedBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReachedBuilder toBuilder() => ReachedBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Reached && label == other.label;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Reached')..add('label', label))
        .toString();
  }
}

class ReachedBuilder implements Builder<Reached, ReachedBuilder> {
  _$Reached? _$v;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  ReachedBuilder() {
    Reached._defaults(this);
  }

  ReachedBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _label = $v.label;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Reached other) {
    _$v = other as _$Reached;
  }

  @override
  void update(void Function(ReachedBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Reached build() => _build();

  _$Reached _build() {
    final _$result = _$v ??
        _$Reached._(
          label:
              BuiltValueNullFieldError.checkNotNull(label, r'Reached', 'label'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
