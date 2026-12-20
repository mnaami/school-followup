// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'follow_up_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const FollowUpDtoReasonEnum _$followUpDtoReasonEnum_ABSENT_TWICE =
    const FollowUpDtoReasonEnum._('ABSENT_TWICE');
const FollowUpDtoReasonEnum _$followUpDtoReasonEnum_WEAK_REVISION =
    const FollowUpDtoReasonEnum._('WEAK_REVISION');
const FollowUpDtoReasonEnum _$followUpDtoReasonEnum_NO_NEW_MEMORIZATION =
    const FollowUpDtoReasonEnum._('NO_NEW_MEMORIZATION');

FollowUpDtoReasonEnum _$followUpDtoReasonEnumValueOf(String name) {
  switch (name) {
    case 'ABSENT_TWICE':
      return _$followUpDtoReasonEnum_ABSENT_TWICE;
    case 'WEAK_REVISION':
      return _$followUpDtoReasonEnum_WEAK_REVISION;
    case 'NO_NEW_MEMORIZATION':
      return _$followUpDtoReasonEnum_NO_NEW_MEMORIZATION;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FollowUpDtoReasonEnum> _$followUpDtoReasonEnumValues =
    BuiltSet<FollowUpDtoReasonEnum>(const <FollowUpDtoReasonEnum>[
  _$followUpDtoReasonEnum_ABSENT_TWICE,
  _$followUpDtoReasonEnum_WEAK_REVISION,
  _$followUpDtoReasonEnum_NO_NEW_MEMORIZATION,
]);

Serializer<FollowUpDtoReasonEnum> _$followUpDtoReasonEnumSerializer =
    _$FollowUpDtoReasonEnumSerializer();

class _$FollowUpDtoReasonEnumSerializer
    implements PrimitiveSerializer<FollowUpDtoReasonEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ABSENT_TWICE': 'ABSENT_TWICE',
    'WEAK_REVISION': 'WEAK_REVISION',
    'NO_NEW_MEMORIZATION': 'NO_NEW_MEMORIZATION',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ABSENT_TWICE': 'ABSENT_TWICE',
    'WEAK_REVISION': 'WEAK_REVISION',
    'NO_NEW_MEMORIZATION': 'NO_NEW_MEMORIZATION',
  };

  @override
  final Iterable<Type> types = const <Type>[FollowUpDtoReasonEnum];
  @override
  final String wireName = 'FollowUpDtoReasonEnum';

  @override
  Object serialize(Serializers serializers, FollowUpDtoReasonEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FollowUpDtoReasonEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FollowUpDtoReasonEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FollowUpDto extends FollowUpDto {
  @override
  final String classId;
  @override
  final String className;
  @override
  final String firstName;
  @override
  final String lastName;
  @override
  final FollowUpDtoReasonEnum reason;
  @override
  final String studentId;

  factory _$FollowUpDto([void Function(FollowUpDtoBuilder)? updates]) =>
      (FollowUpDtoBuilder()..update(updates))._build();

  _$FollowUpDto._(
      {required this.classId,
      required this.className,
      required this.firstName,
      required this.lastName,
      required this.reason,
      required this.studentId})
      : super._();
  @override
  FollowUpDto rebuild(void Function(FollowUpDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FollowUpDtoBuilder toBuilder() => FollowUpDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FollowUpDto &&
        classId == other.classId &&
        className == other.className &&
        firstName == other.firstName &&
        lastName == other.lastName &&
        reason == other.reason &&
        studentId == other.studentId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, classId.hashCode);
    _$hash = $jc(_$hash, className.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, lastName.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FollowUpDto')
          ..add('classId', classId)
          ..add('className', className)
          ..add('firstName', firstName)
          ..add('lastName', lastName)
          ..add('reason', reason)
          ..add('studentId', studentId))
        .toString();
  }
}

class FollowUpDtoBuilder implements Builder<FollowUpDto, FollowUpDtoBuilder> {
  _$FollowUpDto? _$v;

  String? _classId;
  String? get classId => _$this._classId;
  set classId(String? classId) => _$this._classId = classId;

  String? _className;
  String? get className => _$this._className;
  set className(String? className) => _$this._className = className;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  String? _lastName;
  String? get lastName => _$this._lastName;
  set lastName(String? lastName) => _$this._lastName = lastName;

  FollowUpDtoReasonEnum? _reason;
  FollowUpDtoReasonEnum? get reason => _$this._reason;
  set reason(FollowUpDtoReasonEnum? reason) => _$this._reason = reason;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  FollowUpDtoBuilder() {
    FollowUpDto._defaults(this);
  }

  FollowUpDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _classId = $v.classId;
      _className = $v.className;
      _firstName = $v.firstName;
      _lastName = $v.lastName;
      _reason = $v.reason;
      _studentId = $v.studentId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FollowUpDto other) {
    _$v = other as _$FollowUpDto;
  }

  @override
  void update(void Function(FollowUpDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FollowUpDto build() => _build();

  _$FollowUpDto _build() {
    final _$result = _$v ??
        _$FollowUpDto._(
          classId: BuiltValueNullFieldError.checkNotNull(
              classId, r'FollowUpDto', 'classId'),
          className: BuiltValueNullFieldError.checkNotNull(
              className, r'FollowUpDto', 'className'),
          firstName: BuiltValueNullFieldError.checkNotNull(
              firstName, r'FollowUpDto', 'firstName'),
          lastName: BuiltValueNullFieldError.checkNotNull(
              lastName, r'FollowUpDto', 'lastName'),
          reason: BuiltValueNullFieldError.checkNotNull(
              reason, r'FollowUpDto', 'reason'),
          studentId: BuiltValueNullFieldError.checkNotNull(
              studentId, r'FollowUpDto', 'studentId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
