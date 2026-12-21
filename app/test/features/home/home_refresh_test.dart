import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/outbox/outbox_providers.dart';
import 'package:school_followup/core/outbox/sync_engine.dart';
import 'package:school_followup/core/time/institution_today.dart';

import '../../core/outbox/outbox_fakes.dart';
import '../auth/auth_harness.dart';
import 'home_fixtures.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pumpAndSettle();
  }
}

Finder _inClassRow(String text) =>
    find.descendant(of: find.byKey(const Key('homeClass-c1')), matching: find.text(text));

void main() {
  testWidgets('the teacher home shows a session recorded from it once back', (tester) async {
    final backend = staffBackend(
      home: homeJson(
        teacher: teacherSectionJson(
          recordedTodayCount: 0,
          classes: [homeClassJson('c1', 'حلقة عمر بن الخطاب')],
          followUp: const [],
        ),
      ),
    );
    backend.templateStudents.add({
      'studentId': 's1',
      'firstName': 'يوسف',
      'lastName': 'بن علي',
      'riwaya': 'WARSH',
      'suggestedNew': null,
      'suggestedRevision': null,
    });
    final api = FakeSessionsApi(); // every PUT is accepted
    final time = FakeTime(DateTime.utc(2026, 12, 22, 9));
    await startApp(
      tester,
      '/',
      backend: backend,
      refreshToken: 'r1',
      prefs: {'current_institution_id': 'i1', 'current_institution_user': 'u1'},
      overrides: [
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 22, 9)),
        syncEngineProvider.overrideWith((ref) {
          final engine = SyncEngine(
            store: ref.watch(outboxStoreProvider),
            dio: fakeDio(api),
            currentUserId: () => 'u1',
            now: time.call,
            createTimer: time.create,
          );
          ref.onDispose(engine.dispose);
          return engine;
        }),
      ],
    );
    await _settle(tester);
    expect(_inClassRow('لم تُسجَّل اليوم'), findsOneWidget);
    expect(find.text('0 من 1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('recordFab')));
    await _settle(tester);
    // The server now counts the session the teacher is about to save.
    backend.homeJson['i1'] = homeJson(
      teacher: teacherSectionJson(
        recordedTodayCount: 1,
        classes: [homeClassJson('c1', 'حلقة عمر بن الخطاب', recordedToday: true, lastSessionDate: '2026-12-22')],
        followUp: const [],
      ),
    );
    await tester.tap(find.byKey(const Key('recordSave')));
    await _settle(tester);
    expect(api.puts, hasLength(1), reason: 'the save reached the server');

    await tester.tap(find.byType(BackButton));
    await _settle(tester);
    expect(_inClassRow('تمّ اليوم'), findsOneWidget);
    expect(find.text('1 من 1'), findsOneWidget);
  });

  testWidgets('the teacher home stays stale until the outbox send completes, then refreshes', (tester) async {
    final backend = staffBackend(
      home: homeJson(
        teacher: teacherSectionJson(
          recordedTodayCount: 0,
          classes: [homeClassJson('c1', 'حلقة عمر بن الخطاب')],
          followUp: const [],
        ),
      ),
    );
    backend.templateStudents.add({
      'studentId': 's1',
      'firstName': 'يوسف',
      'lastName': 'بن علي',
      'riwaya': 'WARSH',
      'suggestedNew': null,
      'suggestedRevision': null,
    });
    final gate = Completer<void>();
    final api = FakeSessionsApi()..script.add(Answer.held(gate)); // the PUT stays in flight
    final time = FakeTime(DateTime.utc(2026, 12, 22, 9));
    await startApp(
      tester,
      '/',
      backend: backend,
      refreshToken: 'r1',
      prefs: {'current_institution_id': 'i1', 'current_institution_user': 'u1'},
      overrides: [
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 22, 9)),
        syncEngineProvider.overrideWith((ref) {
          final engine = SyncEngine(
            store: ref.watch(outboxStoreProvider),
            dio: fakeDio(api),
            currentUserId: () => 'u1',
            now: time.call,
            createTimer: time.create,
          );
          ref.onDispose(engine.dispose);
          return engine;
        }),
      ],
    );
    await _settle(tester);
    expect(_inClassRow('لم تُسجَّل اليوم'), findsOneWidget);

    await tester.tap(find.byKey(const Key('recordFab')));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('recordSave')));
    await _settle(tester);
    expect(api.puts, hasLength(1), reason: 'the save is being sent');
    if (find.byType(BackButton).evaluate().isNotEmpty) {
      await tester.tap(find.byType(BackButton));
      await _settle(tester);
    }
    expect(_inClassRow('لم تُسجَّل اليوم'), findsOneWidget, reason: 'not sent yet');

    // The server commits the session as it answers: only now does its home
    // count it. Nothing refetches the home before the send completes.
    backend.homeJson['i1'] = homeJson(
      teacher: teacherSectionJson(
        recordedTodayCount: 1,
        classes: [homeClassJson('c1', 'حلقة عمر بن الخطاب', recordedToday: true, lastSessionDate: '2026-12-22')],
        followUp: const [],
      ),
    );
    await _settle(tester);
    expect(_inClassRow('لم تُسجَّل اليوم'), findsOneWidget, reason: 'still in flight: no refetch');
    expect(find.text('0 من 1'), findsOneWidget);

    gate.complete();
    await _settle(tester);
    expect(_inClassRow('تمّ اليوم'), findsOneWidget, reason: 'the sent event refreshed the home');
    expect(find.text('1 من 1'), findsOneWidget);
  });
}
