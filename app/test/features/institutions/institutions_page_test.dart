import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/states.dart';
import 'package:school_followup/core/ui/status_pill.dart';
import 'package:school_followup/features/institutions/data/institutions_repository.dart';
import 'package:api_client/api_client.dart';
import 'dart:async';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/outbox/outbox_providers.dart';
import 'package:school_followup/core/outbox/outbox_store.dart';
import 'package:sembast/sembast_memory.dart' show databaseFactoryMemory;
import 'package:school_followup/core/auth/auth_controller.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';

class _UnreadableStore extends OutboxStore {
  _UnreadableStore(super.db);

  @override
  Future<OutboxSnapshot> read({String? userId}) async => throw StateError('unreadable');
}

void main() {
  testWidgets('institutionsLoadingShowsSkeleton', (tester) async {
    final never = Completer<List<InstitutionSummary>>();
    await startApp(
      tester,
      '/institutions',
      refreshToken: 'r1',
      settle: false,
      overrides: [institutionsProvider.overrideWith((ref) => never.future)],
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(SkeletonList), findsOneWidget);
  });

  testWidgets('listsInstitutionsWithRoles', (tester) async {
    await startApp(tester, '/institutions', refreshToken: 'r1');

    expect(find.text('مسجد النور'), findsOneWidget);
    expect(find.text('مدرسة الأمل'), findsOneWidget);
    expect(find.widgetWithText(StatusPill, 'مشرف'), findsOneWidget);
    expect(find.widgetWithText(StatusPill, 'معلّم'), findsOneWidget);
    expect(find.byKey(const Key('create')), findsOneWidget);
  });

  testWidgets('an empty list shows the empty state', (tester) async {
    final backend = FakeBackend()..institutions.clear();
    await startApp(
      tester,
      '/institutions',
      backend: backend,
      refreshToken: 'r1',
    );

    expect(find.byKey(const Key('institutionsEmpty')), findsOneWidget);
  });

  testWidgets('a network failure offers a retry', (tester) async {
    final backend = FakeBackend()
      ..forcedProblems['GET /api/v1/institutions'] = (
        status: 500,
        detail: 'boom',
      );
    await startApp(
      tester,
      '/institutions',
      backend: backend,
      refreshToken: 'r1',
    );
    await waitForLoad(tester);
    expect(find.byKey(const Key('loadError')), findsOneWidget);

    backend.forcedProblems.clear();
    await tapAndWait(tester, find.byKey(const Key('retry')));
    expect(find.text('مسجد النور'), findsOneWidget);
  });

  testWidgets('selectingOpensHome', (tester) async {
    final h = await startApp(tester, '/institutions', refreshToken: 'r1');

    await tester.tap(find.text('مدرسة الأمل'));
    await tester.pumpAndSettle();

    expect(h.container.read(currentInstitutionProvider), 'i2');
    expect(h.location, '/');
  });

  testWidgets('teacherDoesNotSeeAdminActions', (tester) async {
    final h = await startApp(tester, '/institutions', refreshToken: 'r1');

    // Admin institution has the shortcuts, the teacher one does not.
    expect(find.byKey(const Key('settings-i1')), findsOneWidget);
    expect(find.byKey(const Key('members-i1')), findsOneWidget);
    expect(find.byKey(const Key('settings-i2')), findsNothing);
    expect(find.byKey(const Key('members-i2')), findsNothing);

    // Deep links to the admin pages show "not allowed".
    h.router.go('/i/i2/members');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('notAllowed')), findsOneWidget);
    expect(find.byKey(const Key('inviteSend')), findsNothing);
    h.router.go('/i/i2/settings');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('notAllowed')), findsOneWidget);
  });

  testWidgets('logout is in the app-bar menu', (tester) async {
    final h = await startApp(tester, '/institutions', refreshToken: 'r1');

    await tester.tap(find.byKey(const Key('menu')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('logout')));

    expect(h.location, startsWith('/login'));
  });

  testWidgets('logout warns about unsent sessions first', (tester) async {
    final db = await tester.runAsync(() async {
      final db = await databaseFactoryMemory.openDatabase('logout-unsent');
      final now = DateTime.now();
      await OutboxStore(Future.value(db)).put(OutboxItem(
        sessionId: 's1',
        institutionId: 'i1',
        userId: 'u1',
        body: const {'classId': 'c1'},
        status: OutboxStatus.pending,
        attempts: 2,
        nextAttemptAt: now.add(const Duration(minutes: 5)),
        updatedAt: now,
        revision: 1,
      ));
      return db;
    });
    final h = await startApp(tester, '/institutions', refreshToken: 'r1', db: Future.value(db!));

    Future<void> chooseLogout() async {
      await tester.tap(find.byKey(const Key('menu')));
      await tester.pumpAndSettle();
      await tapAndWait(tester, find.byKey(const Key('logout')));
    }

    await chooseLogout();
    expect(find.text('حصص لم تُرسل بعد'), findsOneWidget);
    expect(find.textContaining('عددها 1'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('logoutStay')));
    expect(h.location, '/institutions', reason: 'still signed in');

    await chooseLogout();
    await tapAndWait(tester, find.byKey(const Key('logoutAnyway')));
    expect(h.location, startsWith('/login'));
    final left = await tester.runAsync(() => OutboxStore(Future.value(db)).all());
    expect(left!.single.sessionId, 's1', reason: 'kept on the device for the next sign-in');
  });

  testWidgets('logout warns when the unsent sessions cannot be counted', (tester) async {
    final db = await tester.runAsync(() => databaseFactoryMemory.openDatabase('logout-unreadable'));
    final h = await startApp(
      tester,
      '/institutions',
      refreshToken: 'r1',
      db: Future.value(db!),
      overrides: [outboxStoreProvider.overrideWith((ref) => _UnreadableStore(Future.value(db)))],
    );

    await tester.tap(find.byKey(const Key('menu')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('logout')));
    expect(find.text('تعذّر التحقق من الحصص غير المرسلة'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('logoutStay')));
    expect(h.location, '/institutions', reason: 'still signed in');

    await tester.tap(find.byKey(const Key('menu')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('logout')));
    await tapAndWait(tester, find.byKey(const Key('logoutAnyway')));
    expect(h.location, startsWith('/login'));
  });

  testWidgets(
    'creating an institution posts the form, selects it and opens classes',
    (tester) async {
      final h = await startApp(tester, '/institutions', refreshToken: 'r1');

      await tester.tap(find.byKey(const Key('create')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('name')),
        findsOneWidget,
        reason: 'the create form is open',
      );

      await tapAndWait(tester, find.byKey(const Key('submit')));
      expect(
        find.text('هذا الحقل مطلوب'),
        findsOneWidget,
        reason: 'name is required',
      );

      await tester.enterText(find.byKey(const Key('name')), 'مسجد الهدى');
      await tester.enterText(find.byKey(const Key('city')), 'وهران');
      await tapAndWait(tester, find.byKey(const Key('submit')));

      final post = h.backend.calls.singleWhere(
        (c) => c.method == 'POST' && c.path == '/api/v1/institutions',
      );
      final body = post.body as Map;
      expect(body['name'], 'مسجد الهدى');
      expect(body['city'], 'وهران');
      expect(body['kind'], 'MOSQUE');
      expect(body['defaultRiwaya'], 'WARSH');
      expect(body['revisionIntervalDays'], 14);
      expect(h.container.read(currentInstitutionProvider), 'i3');
      expect(h.location, '/i/i3/classes');
    },
  );

  testWidgets('creating an institution counts it in me.membershipCount', (tester) async {
    final h = await startApp(tester, '/institutions/new', refreshToken: 'r1');
    int count() => (h.container.read(authControllerProvider).value! as SignedIn).me.membershipCount;
    expect(count(), 2);
    await tester.enterText(find.byKey(const Key('name')), 'مسجد الهدى');
    await tapAndWait(tester, find.byKey(const Key('submit')));
    expect(count(), 3);
  });

  testWidgets('settings are prefilled and saved as a full replacement', (
    tester,
  ) async {
    final h = await startApp(tester, '/i/i1/settings', refreshToken: 'r1');
    await waitForLoad(tester);

    expect(find.widgetWithText(TextFormField, 'مسجد النور'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('name')), 'مسجد الفرقان');
    await tapAndWait(tester, find.byKey(const Key('submit')));

    final put = h.backend.calls.singleWhere(
      (c) => c.method == 'PUT' && c.path == '/api/v1/institutions/i1',
    );
    final body = put.body as Map;
    expect(body['name'], 'مسجد الفرقان');
    expect(body['city'], 'الجزائر');
    expect(body['defaultRiwaya'], 'WARSH');
    expect(body['revisionIntervalDays'], 14);
    expect(find.text('تم حفظ الإعدادات'), findsOneWidget);
  });

  testWidgets('the riwaya lock 400 is shown in Arabic', (tester) async {
    final backend = FakeBackend()
      ..forcedProblems['PUT /api/v1/institutions/i1'] = (
        status: 400,
        detail:
            'Default riwaya cannot change while students using it have Quran entries',
      );
    await startApp(
      tester,
      '/i/i1/settings',
      backend: backend,
      refreshToken: 'r1',
    );
    await waitForLoad(tester);

    await tapAndWait(tester, find.byKey(const Key('submit')));

    expect(
      find.textContaining('لا يمكن تغيير الرواية الافتراضية'),
      findsOneWidget,
    );
    expect(find.textContaining('cannot change'), findsNothing);
  });

  testWidgets('staffWithChildrenSeesChildrenCard', (tester) async {
    final backend = FakeBackend()..me = {...FakeBackend.meJson, 'childrenCount': 2};
    final h = await startApp(tester, '/institutions', backend: backend, refreshToken: 'r1');

    final card = find.byKey(const Key('myChildren'));
    expect(card, findsOneWidget);
    expect(find.text('مسجد النور'), findsOneWidget);
    expect(
      tester.getTopLeft(card).dy,
      lessThan(tester.getTopLeft(find.text('مسجد النور')).dy),
      reason: 'the children card comes first',
    );
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(h.location, '/children');
  });

  testWidgets('no children card for staff without children', (tester) async {
    await startApp(tester, '/institutions', refreshToken: 'r1');
    expect(find.byKey(const Key('myChildren')), findsNothing);
  });

  testWidgets('the empty state offers my children to a parent', (tester) async {
    final backend = FakeBackend()
      ..institutions.clear()
      ..me = {...FakeBackend.meJson, 'childrenCount': 1};
    final h = await startApp(tester, '/institutions', backend: backend, refreshToken: 'r1');

    expect(find.byKey(const Key('institutionsEmpty')), findsOneWidget);
    await tester.tap(find.byKey(const Key('emptyMyChildren')));
    await tester.pumpAndSettle();
    expect(h.location, '/children');
  });
}
