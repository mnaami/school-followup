// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_dto.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const NotificationDtoTypeEnum _$notificationDtoTypeEnum_SESSION_RECORDED =
    const NotificationDtoTypeEnum._('SESSION_RECORDED');
const NotificationDtoTypeEnum _$notificationDtoTypeEnum_ABSENT =
    const NotificationDtoTypeEnum._('ABSENT');

NotificationDtoTypeEnum _$notificationDtoTypeEnumValueOf(String name) {
  switch (name) {
    case 'SESSION_RECORDED':
      return _$notificationDtoTypeEnum_SESSION_RECORDED;
    case 'ABSENT':
      return _$notificationDtoTypeEnum_ABSENT;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<NotificationDtoTypeEnum> _$notificationDtoTypeEnumValues =
    BuiltSet<NotificationDtoTypeEnum>(const <NotificationDtoTypeEnum>[
  _$notificationDtoTypeEnum_SESSION_RECORDED,
  _$notificationDtoTypeEnum_ABSENT,
]);

Serializer<NotificationDtoTypeEnum> _$notificationDtoTypeEnumSerializer =
    _$NotificationDtoTypeEnumSerializer();

class _$NotificationDtoTypeEnumSerializer
    implements PrimitiveSerializer<NotificationDtoTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'SESSION_RECORDED': 'SESSION_RECORDED',
    'ABSENT': 'ABSENT',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'SESSION_RECORDED': 'SESSION_RECORDED',
    'ABSENT': 'ABSENT',
  };

  @override
  final Iterable<Type> types = const <Type>[NotificationDtoTypeEnum];
  @override
  final String wireName = 'NotificationDtoTypeEnum';

  @override
  Object serialize(Serializers serializers, NotificationDtoTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  NotificationDtoTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      NotificationDtoTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$NotificationDto extends NotificationDto {
  @override
  final String body;
  @override
  final DateTime createdAt;
  @override
  final String id;
  @override
  final DateTime? readAt;
  @override
  final String sessionId;
  @override
  final String studentId;
  @override
  final String title;
  @override
  final NotificationDtoTypeEnum type;

  factory _$NotificationDto([void Function(NotificationDtoBuilder)? updates]) =>
      (NotificationDtoBuilder()..update(updates))._build();

  _$NotificationDto._(
      {required this.body,
      required this.createdAt,
      required this.id,
      this.readAt,
      required this.sessionId,
      required this.studentId,
      required this.title,
      required this.type})
      : super._();
  @override
  NotificationDto rebuild(void Function(NotificationDtoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NotificationDtoBuilder toBuilder() => NotificationDtoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NotificationDto &&
        body == other.body &&
        createdAt == other.createdAt &&
        id == other.id &&
        readAt == other.readAt &&
        sessionId == other.sessionId &&
        studentId == other.studentId &&
        title == other.title &&
        type == other.type;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, body.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, readAt.hashCode);
    _$hash = $jc(_$hash, sessionId.hashCode);
    _$hash = $jc(_$hash, studentId.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NotificationDto')
          ..add('body', body)
          ..add('createdAt', createdAt)
          ..add('id', id)
          ..add('readAt', readAt)
          ..add('sessionId', sessionId)
          ..add('studentId', studentId)
          ..add('title', title)
          ..add('type', type))
        .toString();
  }
}

class NotificationDtoBuilder
    implements Builder<NotificationDto, NotificationDtoBuilder> {
  _$NotificationDto? _$v;

  String? _body;
  String? get body => _$this._body;
  set body(String? body) => _$this._body = body;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  DateTime? _readAt;
  DateTime? get readAt => _$this._readAt;
  set readAt(DateTime? readAt) => _$this._readAt = readAt;

  String? _sessionId;
  String? get sessionId => _$this._sessionId;
  set sessionId(String? sessionId) => _$this._sessionId = sessionId;

  String? _studentId;
  String? get studentId => _$this._studentId;
  set studentId(String? studentId) => _$this._studentId = studentId;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  NotificationDtoTypeEnum? _type;
  NotificationDtoTypeEnum? get type => _$this._type;
  set type(NotificationDtoTypeEnum? type) => _$this._type = type;

  NotificationDtoBuilder() {
    NotificationDto._defaults(this);
  }

  NotificationDtoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _body = $v.body;
      _createdAt = $v.createdAt;
      _id = $v.id;
      _readAt = $v.readAt;
      _sessionId = $v.sessionId;
      _studentId = $v.studentId;
      _title = $v.title;
      _type = $v.type;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NotificationDto other) {
    _$v = other as _$NotificationDto;
  }

  @override
  void update(void Function(NotificationDtoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NotificationDto build() => _build();

  _$NotificationDto _build() {
    final _$result = _$v ??
        _$NotificationDto._(
          body: BuiltValueNullFieldError.checkNotNull(
              body, r'NotificationDto', 'body'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'NotificationDto', 'createdAt'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'NotificationDto', 'id'),
          readAt: readAt,
          sessionId: BuiltValueNullFieldError.checkNotNull(
              sessionId, r'NotificationDto', 'sessionId'),
          studentId: BuiltValueNullFieldError.checkNotNull(
              studentId, r'NotificationDto', 'studentId'),
          title: BuiltValueNullFieldError.checkNotNull(
              title, r'NotificationDto', 'title'),
          type: BuiltValueNullFieldError.checkNotNull(
              type, r'NotificationDto', 'type'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
