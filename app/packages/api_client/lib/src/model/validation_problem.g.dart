// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'validation_problem.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ValidationProblem extends ValidationProblem {
  @override
  final String detail;
  @override
  final BuiltMap<String, String> errors;
  @override
  final String? instance;
  @override
  final int status;
  @override
  final String title;
  @override
  final String? type;

  factory _$ValidationProblem(
          [void Function(ValidationProblemBuilder)? updates]) =>
      (ValidationProblemBuilder()..update(updates))._build();

  _$ValidationProblem._(
      {required this.detail,
      required this.errors,
      this.instance,
      required this.status,
      required this.title,
      this.type})
      : super._();
  @override
  ValidationProblem rebuild(void Function(ValidationProblemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ValidationProblemBuilder toBuilder() =>
      ValidationProblemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ValidationProblem &&
        detail == other.detail &&
        errors == other.errors &&
        instance == other.instance &&
        status == other.status &&
        title == other.title &&
        type == other.type;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, detail.hashCode);
    _$hash = $jc(_$hash, errors.hashCode);
    _$hash = $jc(_$hash, instance.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ValidationProblem')
          ..add('detail', detail)
          ..add('errors', errors)
          ..add('instance', instance)
          ..add('status', status)
          ..add('title', title)
          ..add('type', type))
        .toString();
  }
}

class ValidationProblemBuilder
    implements Builder<ValidationProblem, ValidationProblemBuilder> {
  _$ValidationProblem? _$v;

  String? _detail;
  String? get detail => _$this._detail;
  set detail(String? detail) => _$this._detail = detail;

  MapBuilder<String, String>? _errors;
  MapBuilder<String, String> get errors =>
      _$this._errors ??= MapBuilder<String, String>();
  set errors(MapBuilder<String, String>? errors) => _$this._errors = errors;

  String? _instance;
  String? get instance => _$this._instance;
  set instance(String? instance) => _$this._instance = instance;

  int? _status;
  int? get status => _$this._status;
  set status(int? status) => _$this._status = status;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  String? _type;
  String? get type => _$this._type;
  set type(String? type) => _$this._type = type;

  ValidationProblemBuilder() {
    ValidationProblem._defaults(this);
  }

  ValidationProblemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _detail = $v.detail;
      _errors = $v.errors.toBuilder();
      _instance = $v.instance;
      _status = $v.status;
      _title = $v.title;
      _type = $v.type;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ValidationProblem other) {
    _$v = other as _$ValidationProblem;
  }

  @override
  void update(void Function(ValidationProblemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ValidationProblem build() => _build();

  _$ValidationProblem _build() {
    _$ValidationProblem _$result;
    try {
      _$result = _$v ??
          _$ValidationProblem._(
            detail: BuiltValueNullFieldError.checkNotNull(
                detail, r'ValidationProblem', 'detail'),
            errors: errors.build(),
            instance: instance,
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'ValidationProblem', 'status'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'ValidationProblem', 'title'),
            type: type,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'errors';
        errors.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ValidationProblem', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
