import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/retry_policy.dart';
import 'package:school_followup/features/children/data/children_repository.dart';

import '../features/auth/auth_harness.dart';
import '../features/children/children_fixtures.dart';
import 'fake_backend.dart';

/// Lets the (real-async) fake HTTP work finish and rebuilds, advancing fake
/// time by 10 ms in all: far less than any retry delay, so a scheduled
/// provider retry would not have fired yet (unlike with `pumpAndSettle`).
Future<void> _settleIo(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 1));
  }
}

DioException _status(int status) {
  final o = RequestOptions(path: '/x');
  return DioException.badResponse(statusCode: status, requestOptions: o, response: Response(requestOptions: o, statusCode: status));
}

void main() {
  test('appRetry retries transient failures twice, quickly, and nothing else', () {
    final offline = DioException.connectionError(requestOptions: RequestOptions(path: '/x'), reason: 'offline');
    final timeout = DioException.receiveTimeout(timeout: const Duration(seconds: 1), requestOptions: RequestOptions(path: '/x'));
    for (final e in [offline, timeout, _status(500), _status(503)]) {
      expect(appRetry(0, e), isNotNull, reason: '$e');
      expect(appRetry(1, e)! <= const Duration(seconds: 1), isTrue);
      expect(appRetry(2, e), isNull, reason: 'at most 2 retries');
    }
    for (final e in [_status(400), _status(401), _status(403), _status(404), _status(409), _status(429)]) {
      expect(appRetry(0, e), isNull, reason: '${e.response?.statusCode}');
    }
    expect(appRetry(0, const NotSignedIn()), isNull);
    expect(appRetry(0, StateError('bug')), isNull);
    expect(appRetry(0, const FormatException('bad')), isNull);
  });

  testWidgets('an unlinked child (404) shows its message at once, after one request', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 3200);
    addTearDown(tester.view.reset);
    final backend = parentBackend([childJson('s1', 'يوسف', 'بن علي')]);
    await startApp(tester, '/children/s9', backend: backend, refreshToken: 'r1', settle: false);

    await _settleIo(tester);

    expect(find.text('لم يعد بإمكانك عرض هذا الطالب'), findsOneWidget);

    // No retry later either.
    await tester.pump(const Duration(seconds: 5));
    await _settleIo(tester);
    expect(backend.calls.where((c) => c.path == '/api/v1/me/children/s9/progress'), hasLength(1));
  });

  testWidgets('a 403 on the classes page shows the load error after one request', (tester) async {
    final backend = FakeBackend()
      ..forcedProblems['GET /api/v1/institutions/i1/classes'] = (status: 403, detail: 'Forbidden');
    await startApp(tester, '/i/i1/classes', backend: backend, refreshToken: 'r1', settle: false);

    await _settleIo(tester);
    expect(find.byKey(const Key('loadError')), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await _settleIo(tester);
    expect(backend.callsTo('/api/v1/institutions/i1/classes'), hasLength(1));
  });
}
