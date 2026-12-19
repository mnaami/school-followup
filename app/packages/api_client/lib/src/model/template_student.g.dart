// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_student.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TemplateStudentRiwayaEnum _$templateStudentRiwayaEnum_WARSH =
    const TemplateStudentRiwayaEnum._('WARSH');
const TemplateStudentRiwayaEnum _$templateStudentRiwayaEnum_HAFS =
    const TemplateStudentRiwayaEnum._('HAFS');

TemplateStudentRiwayaEnum _$templateStudentRiwayaEnumValueOf(String name) {
  switch (name) {
    case 'WARSH':
      return _$templateStudentRiwayaEnum_WARSH;
    case 'HAFS':
      return _$templateStudentRiwayaEnum_HAFS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TemplateStudentRiwayaEnum> _$templateStudentRiwayaEnumValues =
    BuiltSet<TemplateStudentRiwayaEnum>(const <TemplateStudentRiwayaEnum>[
  _$templateStudentRiwayaEnum_WARSH,
  _$templateStudentRiwayaEnum_HAFS,
]);

Serializer<TemplateStudentRiwayaEnum> _$templateStudentRiwayaEnumSerializer =
    _$TemplateStudentRiwayaEnumSerializer();

class _$TemplateStudentRiwayaEnumSerializer
    implements PrimitiveSerializer<TemplateStudentRiwayaEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'WARSH': 'WARSH',
    'HAFS': 'HAFS',
  };

  @override
  final Iterable<Type> types = const <Type>[TemplateStudentRiwayaEnum];
  @override
  final String wireName = 'TemplateStudentRiwayaEnum';

  @override
  Object serialize(Serializers serializers, TemplateStudentRiwayaEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TemplateStudentRiwayaEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TemplateStudentRiwayaEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TemplateStudent extends TemplateStudent {
  @override
  final String firstName;
  @override
  final String lastName;
  @override
  final TemplateStudentRiwayaEnum riwaya;
  @override
  final String studentId;
  @override
  final LabeledRange? suggestedNew;
  @override
  final LabeledRange? suggestedRevision;

  factory _$TemplateStudent([void Function(TemplateStudentBuilder)? updates]) =>
      (TemplateStudentBuilder()..update(updates))._build();

  _$TemplateStudent._(
      {required this.firstName,
      required this.lastName,
      required this.riwaya,
      required this.studentId,
      this.suggestedNew,
      this.suggestedRevision})
      : super._();
  @override
  TemplateStudent rebuild(void Function(TemplateStudentBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TemplateStudentBuilder toBuilder() => TemplateStudentBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TemplateStudent &&
        firstName == other.firstName &&
        lastName == other.lastName &&
        riwaya == other.riwaya &&
        studentId == other.studentId &&
        suggestedNew == other.suggestedNew &&
        suggestedRevision == other.suggestedRevision;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, lastName.hashCode);
    _$hash = $jc(_$hash, riwaya.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, suggestedNew.hashCode);
    _$hash = $jc(_$hash, suggestedRevision.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TemplateStudent')
          ..add('firstName', firstName)
          ..add('lastName', lastName)
          ..add('riwaya', riwaya)
          ..add('studentId', studentId)
          ..add('suggestedNew', suggestedNew)
          ..add('suggestedRevision', suggestedRevision))
        .toString();
  }
}

class TemplateStudentBuilder
    implements Builder<TemplateStudent, TemplateStudentBuilder> {
  _$TemplateStudent? _$v;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  String? _lastName;
  String? get lastName => _$this._lastName;
  set lastName(String? lastName) => _$this._lastName = lastName;

  TemplateStudentRiwayaEnum? _riwaya;
  TemplateStudentRiwayaEnum? get riwaya => _$this._riwaya;
  set riwaya(TemplateStudentRiwayaEnum? riwaya) => _$this._riwaya = riwaya;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  LabeledRangeBuilder? _suggestedNew;
  LabeledRangeBuilder get suggestedNew =>
      _$this._suggestedNew ??= LabeledRangeBuilder();
  set suggestedNew(LabeledRangeBuilder? suggestedNew) =>
      _$this._suggestedNew = suggestedNew;

  LabeledRangeBuilder? _suggestedRevision;
  LabeledRangeBuilder get suggestedRevision =>
      _$this._suggestedRevision ??= LabeledRangeBuilder();
  set suggestedRevision(LabeledRangeBuilder? suggestedRevision) =>
      _$this._suggestedRevision = suggestedRevision;

  TemplateStudentBuilder() {
    TemplateStudent._defaults(this);
  }

  TemplateStudentBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _firstName = $v.firstName;
      _lastName = $v.lastName;
      _riwaya = $v.riwaya;
      _studentId = $v.studentId;
      _suggestedNew = $v.suggestedNew?.toBuilder();
      _suggestedRevision = $v.suggestedRevision?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TemplateStudent other) {
    _$v = other as _$TemplateStudent;
  }

  @override
  void update(void Function(TemplateStudentBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TemplateStudent build() => _build();

  _$TemplateStudent _build() {
    _$TemplateStudent _$result;
    try {
      _$result = _$v ??
          _$TemplateStudent._(
            firstName: BuiltValueNullFieldError.checkNotNull(
                firstName, r'TemplateStudent', 'firstName'),
            lastName: BuiltValueNullFieldError.checkNotNull(
                lastName, r'TemplateStudent', 'lastName'),
            riwaya: BuiltValueNullFieldError.checkNotNull(
                riwaya, r'TemplateStudent', 'riwaya'),
            studentId: BuiltValueNullFieldError.checkNotNull(
                studentId, r'TemplateStudent', 'studentId'),
            suggestedNew: _suggestedNew?.build(),
            suggestedRevision: _suggestedRevision?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'suggestedNew';
        _suggestedNew?.build();
        _$failedField = 'suggestedRevision';
        _suggestedRevision?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TemplateStudent', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
