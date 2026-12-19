// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'class_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ClassRequest extends ClassRequest {
  @override
  final String name;
  @override
  final String? subjectHint;

  factory _$ClassRequest([void Function(ClassRequestBuilder)? updates]) =>
      (ClassRequestBuilder()..update(updates))._build();

  _$ClassRequest._({required this.name, this.subjectHint}) : super._();
  @override
  ClassRequest rebuild(void Function(ClassRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ClassRequestBuilder toBuilder() => ClassRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ClassRequest &&
        name == other.name &&
        subjectHint == other.subjectHint;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, subjectHint.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ClassRequest')
          ..add('name', name)
          ..add('subjectHint', subjectHint))
        .toString();
  }
}

class ClassRequestBuilder
    implements Builder<ClassRequest, ClassRequestBuilder> {
  _$ClassRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _subjectHint;
  String? get subjectHint => _$this._subjectHint;
  set subjectHint(String? subjectHint) => _$this._subjectHint = subjectHint;

  ClassRequestBuilder() {
    ClassRequest._defaults(this);
  }

  ClassRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _subjectHint = $v.subjectHint;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ClassRequest other) {
    _$v = other as _$ClassRequest;
  }

  @override
  void update(void Function(ClassRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ClassRequest build() => _build();

  _$ClassRequest _build() {
    final _$result = _$v ??
        _$ClassRequest._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'ClassRequest', 'name'),
          subjectHint: subjectHint,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
