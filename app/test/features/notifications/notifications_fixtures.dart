import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:school_followup/core/time/institution_today.dart';

import '../children/children_fixtures.dart';
import '../../core/fake_backend.dart';

/// "Now" for the notification tests: 2026-12-19 11:00 in Algiers (UTC+1).
final fixedNow = DateTime.utc(2026, 12, 19, 10);

final List<Override> fixedClock = [
  clockProvider.overrideWithValue(() => fixedNow),
];

/// A row of `GET /me/notifications`.
Map<String, Object?> notificationJson(
  String id, {
  required DateTime createdAt,
  String studentId = 's1',
  String title = 'تم تسجيل حصة',
  String body = 'حفظ يوسف سورة الملك',
  bool read = false,
}) => {
  'id': id,
  'type': 'SESSION_RECORDED',
  'title': title,
  'body': body,
  'studentId': studentId,
  'sessionId': 'ses-$id',
  'createdAt': createdAt.toUtc().toIso8601String(),
  'readAt': read
      ? createdAt.add(const Duration(minutes: 5)).toUtc().toIso8601String()
      : null,
};

/// A parent of `s1` with [notifications] (newest first).
FakeBackend notifiedParent(
  List<Map<String, Object?>> notifications, {
  String userId = 'u1',
}) =>
    parentBackend([childJson('s1', 'يوسف', 'بن علي')], userId: userId)
      ..notifications = notifications;
