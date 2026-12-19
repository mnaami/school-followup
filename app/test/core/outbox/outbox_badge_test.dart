import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/outbox/outbox_badge.dart';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/outbox/outbox_providers.dart';
import 'package:school_followup/core/outbox/outbox_store.dart';
import 'package:school_followup/core/outbox/sync_engine.dart';
import 'package:school_followup/core/storage/local_db.dart';
import 'package:school_followup/l10n/app_localizations.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:school_followup/core/retry_policy.dart';

import 'outbox_fakes.dart';

var _dbCount = 0;
final _t0 = DateTime.utc(2026, 12, 19, 8);

OutboxItem _item(
  String id, {
  String userId = 'u1',
  OutboxStatus status = OutboxStatus.pending,
  int? lastStatus,
  String? lastError,
  String? label,
}) =>
    OutboxItem(
      sessionId: id,
      institutionId: 'i1',
      userId: userId,
      body: {'classId': 'c1', 'entries': <Object?>[]},
      status: status,
      attempts: 0,
      nextAttemptAt: _t0.add(const Duration(hours: 1)),
      updatedAt: _t0,
      revision: 1,
      lastStatus: lastStatus,
      lastError: lastError,
      label: label,
    );

class _Setup {
  _Setup(this.store, this.api);

  final OutboxStore store;
  final FakeSessionsApi api;
}

Future<_Setup> _pump(
  WidgetTester tester,
  List<OutboxItem> items, {
  Map<String, Map<String, Object?>> rawRecords = const {},
  bool dbFails = false,
}) async {
  final db = await tester.runAsync(() async {
    final db = await databaseFactoryMemory.openDatabase('badge-${_dbCount++}');
    final store = OutboxStore(Future.value(db));
    for (final i in items) {
      await store.put(i);
    }
    for (final r in rawRecords.entries) {
      await stringMapStoreFactory.store('outbox').record(r.key).put(db, r.value);
    }
    return db;
  });
  final dbFuture = dbFails ? (Future<Database>.error(StateError('no db'))..ignore()) : Future.value(db!);
  final store = OutboxStore(dbFuture);
  final api = FakeSessionsApi();
  final time = FakeTime(_t0);
  await tester.pumpWidget(
    ProviderScope(
      retry: appRetry,
      overrides: [
        localDbProvider.overrideWithValue(dbFuture),
        currentUserIdProvider.overrideWithValue('u1'),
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
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(appBar: AppBar(title: const Text('x'), actions: const [OutboxBadge()])),
      ),
    ),
  );
  await _settle(tester);
  return _Setup(store, api);
}

/// Lets sembast's (real-async) work finish, then settles the UI.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('showsPendingCount', (tester) async {
    await _pump(tester, [
      _item('s1'),
      _item('s2', status: OutboxStatus.sending),
      _item('s3', userId: 'u2'),
    ]);

    expect(find.byKey(const Key('outboxBadge')), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('outboxBadge')), matching: find.text('2')),
      findsOneWidget,
      reason: 'pending + sending of the current user only',
    );
    final badge = tester.widget<Badge>(find.byType(Badge));
    final scheme = Theme.of(tester.element(find.byType(Badge))).colorScheme;
    expect(badge.backgroundColor, isNot(scheme.error));
  });

  testWidgets('hidden when nothing is pending or failed', (tester) async {
    await _pump(tester, [_item('s3', userId: 'u2')]);
    expect(find.byKey(const Key('outboxBadge')), findsNothing);
  });

  testWidgets('a failed item turns the badge to the warning colour', (tester) async {
    await _pump(tester, [
      _item('s1'),
      _item('s2', status: OutboxStatus.failed, lastStatus: 410, lastError: 'Session was deleted'),
    ]);
    final badge = tester.widget<Badge>(find.byType(Badge));
    final scheme = Theme.of(tester.element(find.byType(Badge))).colorScheme;
    expect(badge.backgroundColor, scheme.error);
    expect(find.descendant(of: find.byKey(const Key('outboxBadge')), matching: find.text('1')), findsOneWidget);
  });

  testWidgets('the sheet lists pending and failed sessions with the reason', (tester) async {
    await _pump(tester, [
      _item('s1', label: 'القسم الأول — 2026-12-19'),
      _item('s2', status: OutboxStatus.failed, lastStatus: 410, lastError: 'Session was deleted', label: 'القسم الثاني'),
    ]);
    await tester.tap(find.byKey(const Key('outboxBadge')));
    await tester.pumpAndSettle();

    expect(find.text('الحصص غير المرسلة'), findsOneWidget);
    expect(find.text('القسم الأول — 2026-12-19'), findsOneWidget);
    expect(find.text('القسم الثاني'), findsOneWidget);
    expect(find.text('حذف المسؤول هذه الحصة من الخادم، فلم تُحفظ التعديلات.'), findsOneWidget);
    expect(find.byKey(const Key('outboxRetry-s2')), findsOneWidget);
    expect(find.byKey(const Key('outboxDiscard-s2')), findsOneWidget);
    expect(find.byKey(const Key('outboxRetry-s1')), findsNothing, reason: 'pending items retry on their own');
  });

  testWidgets('retry sends a failed session again', (tester) async {
    final s = await _pump(tester, [
      _item('s2', status: OutboxStatus.failed, lastStatus: 400, lastError: 'Validation failed'),
    ]);
    await tester.tap(find.byKey(const Key('outboxBadge')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('outboxRetry-s2')));
    await _settle(tester);

    expect(s.api.puts.single.path, 'PUT /api/v1/institutions/i1/sessions/s2');
    expect(await tester.runAsync(() => s.store.all()), isEmpty);
    expect(find.byKey(const Key('outboxBadge')), findsNothing);
  });

  testWidgets('discard asks first, then deletes the unsent session', (tester) async {
    final s = await _pump(tester, [
      _item('s2', status: OutboxStatus.failed, lastStatus: 409, lastError: 'Entry id already used'),
    ]);
    await tester.tap(find.byKey(const Key('outboxBadge')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('outboxDiscard-s2')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('outboxDiscardNo')));
    await _settle(tester);
    expect(await tester.runAsync(() => s.store.all()), hasLength(1));

    await tester.tap(find.byKey(const Key('outboxDiscard-s2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('outboxDiscardYes')));
    await _settle(tester);
    expect(await tester.runAsync(() => s.store.all()), isEmpty);
    expect(s.api.puts, isEmpty);
  });

  testWidgets('an unreadable record keeps the badge visible and is explained', (tester) async {
    await _pump(tester, [], rawRecords: {
      'bad': {'userId': 'u1', 'status': 'pending', 'updatedAt': '2026-01-01'},
    });
    final badge = tester.widget<Badge>(find.byType(Badge));
    expect(badge.backgroundColor, Theme.of(tester.element(find.byType(Badge))).colorScheme.error);
    await tester.tap(find.byKey(const Key('outboxBadge')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('outboxUnreadable')), findsOneWidget);
    expect(find.textContaining('عددها 1'), findsOneWidget);
  });

  testWidgets('an outbox that cannot be read shows a warning, not nothing', (tester) async {
    await _pump(tester, [], dbFails: true);
    expect(find.byKey(const Key('outboxBadge')), findsOneWidget);
    await tester.tap(find.byKey(const Key('outboxBadge')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('outboxReadFailed')), findsOneWidget);
  });
}
