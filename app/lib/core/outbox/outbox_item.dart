/// Where a queued session save is in its life.
///
/// * [pending] — waiting to be sent (now, or at [OutboxItem.nextAttemptAt]).
/// * [sending] — the PUT is in flight. Reverts to [pending] on the next start
///   if the app died mid-send (the PUT is idempotent, so resending is safe).
/// * [failed] — the server refused this body for good (410, or a 4xx other
///   than 401/408/429). Never resent on its own: the teacher retries or
///   discards it from the outbox sheet.
enum OutboxStatus { pending, sending, failed }

/// One session save waiting in the outbox, keyed by [sessionId] (one item per
/// session: a later save replaces the earlier one, so the last edit wins).
class OutboxItem {
  const OutboxItem({
    required this.sessionId,
    required this.institutionId,
    required this.userId,
    required this.body,
    required this.status,
    required this.attempts,
    required this.nextAttemptAt,
    required this.updatedAt,
    required this.revision,
    this.lastStatus,
    this.lastError,
    this.label,
    this.schemaVersion = currentSchemaVersion,
  });

  /// Bump (and migrate in [OutboxItem.fromJson]) when the stored shape changes.
  static const currentSchemaVersion = 1;

  final String sessionId;
  final String institutionId;

  /// The signed-in user who saved it. Only that user's items are sent or shown.
  final String userId;

  /// The exact JSON body of `PUT /institutions/{iid}/sessions/{id}`.
  final Map<String, Object?> body;
  final OutboxStatus status;

  /// Failed attempts since the last edit (drives the backoff).
  final int attempts;
  final DateTime nextAttemptAt;
  final DateTime updatedAt;

  /// Grows with every save of this session; a finished send only removes the
  /// item if the revision it sent is still the stored one.
  final int revision;

  /// HTTP status of the last failed attempt (null: no answer / never failed).
  final int? lastStatus;

  /// The server's Problem `detail` (or a short technical reason) of the last failure.
  final String? lastError;

  /// A human label for the outbox sheet (e.g. the class and date), if given.
  final String? label;
  final int schemaVersion;

  OutboxItem copyWith({
    OutboxStatus? status,
    int? attempts,
    DateTime? nextAttemptAt,
    int? lastStatus,
    String? lastError,
    bool clearError = false,
  }) => OutboxItem(
    sessionId: sessionId,
    institutionId: institutionId,
    userId: userId,
    body: body,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
    updatedAt: updatedAt,
    revision: revision,
    lastStatus: clearError ? null : lastStatus ?? this.lastStatus,
    lastError: clearError ? null : lastError ?? this.lastError,
    label: label,
    schemaVersion: schemaVersion,
  );

  /// The item after an attempt: [lastStatus] and [lastError] are set as
  /// given (null included — e.g. no HTTP status for a dropped connection).
  OutboxItem withResult({
    required OutboxStatus status,
    required int? lastStatus,
    required String? lastError,
    int? attempts,
    DateTime? nextAttemptAt,
  }) => copyWith(
    status: status,
    attempts: attempts,
    nextAttemptAt: nextAttemptAt,
    clearError: true,
  )._withError(lastStatus, lastError);

  OutboxItem _withError(int? status, String? error) => OutboxItem(
    sessionId: sessionId,
    institutionId: institutionId,
    userId: userId,
    body: body,
    status: this.status,
    attempts: attempts,
    nextAttemptAt: nextAttemptAt,
    updatedAt: updatedAt,
    revision: revision,
    lastStatus: status,
    lastError: error,
    label: label,
    schemaVersion: schemaVersion,
  );

  Map<String, Object?> toJson() => {
    'schemaVersion': schemaVersion,
    'sessionId': sessionId,
    'institutionId': institutionId,
    'userId': userId,
    'body': body,
    'status': status.name,
    'attempts': attempts,
    'nextAttemptAt': nextAttemptAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'revision': revision,
    'lastStatus': lastStatus,
    'lastError': lastError,
    'label': label,
  };

  /// Throws on a malformed record or one written by a newer schema (no
  /// migration known): the store keeps such records but does not send them.
  factory OutboxItem.fromJson(Map<String, Object?> json) {
    final version = json['schemaVersion'] as int? ?? 1;
    if (version > currentSchemaVersion) {
      throw FormatException('Outbox record schemaVersion $version is newer than $currentSchemaVersion');
    }
    return OutboxItem(
      schemaVersion: version,
      sessionId: json['sessionId'] as String,
      institutionId: json['institutionId'] as String,
      userId: json['userId'] as String,
      body: _deepCopy(json['body']) as Map<String, Object?>,
      status: OutboxStatus.values.byName(json['status'] as String),
      attempts: json['attempts'] as int,
      nextAttemptAt: DateTime.parse(json['nextAttemptAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      revision: json['revision'] as int,
      lastStatus: json['lastStatus'] as int?,
      lastError: json['lastError'] as String?,
      label: json['label'] as String?,
    );
  }
}

/// sembast hands out read-only maps and lists: copy them into plain ones.
Object? _deepCopy(Object? v) => switch (v) {
  Map() => <String, Object?>{for (final e in v.entries) e.key as String: _deepCopy(e.value)},
  List() => [for (final e in v) _deepCopy(e)],
  _ => v,
};
