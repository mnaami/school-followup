import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/outbox/outbox_store.dart';
import 'package:school_followup/features/children/presentation/children_page.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/features/institutions/presentation/institutions_page.dart';
import 'package:school_followup/features/institutions/presentation/members_page.dart';
import 'package:school_followup/features/institutions/presentation/settings_page.dart';
import 'package:sembast/sembast_memory.dart' show databaseFactoryMemory;

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';
import '../children/children_fixtures.dart';

Map<String, Object> _chosen(String iid) => {'current_institution_id': iid, 'current_institution_user': 'u1'};

Future<Harness> _more(WidgetTester tester, {FakeBackend? backend, Map<String, Object> prefs = const {}}) async {
  final h = await startApp(tester, '/more', backend: backend, refreshToken: 'r1', prefs: prefs);
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await tester.pumpAndSettle();
  return h;
}

void main() {
  testWidgets('moreHasSwitcherSettingsLogout', (tester) async {
    // An admin of i1 «مسجد النور».
    final h = await _more(tester, prefs: _chosen('i1'));
    expect(h.location, '/more');
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('moreInstitutions')), matching: find.text('مسجد النور')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('moreSettings')), findsOneWidget);
    expect(find.byKey(const Key('moreLogout')), findsOneWidget);

    await tester.tap(find.byKey(const Key('moreSettings')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing, reason: 'a detail screen hides the bar');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(h.location, '/more');

    await tester.tap(find.byKey(const Key('moreInstitutions')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.byType(InstitutionsPage), findsOneWidget);

    // A teacher of i2 «مدرسة الأمل»: no settings.
    await tester.pumpWidget(const SizedBox());
    await _more(tester, prefs: _chosen('i2'));
    expect(
      find.descendant(of: find.byKey(const Key('moreInstitutions')), matching: find.text('مدرسة الأمل')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('moreSettings')), findsNothing);
    expect(find.byKey(const Key('moreLogout')), findsOneWidget);
  });

  testWidgets('childrenRowOnlyForParentsWithInstitution', (tester) async {
    // Staff who are also parents get the way to their children.
    final staffParent = FakeBackend()..me = {...FakeBackend.meJson, 'childrenCount': 1};
    await _more(tester, backend: staffParent, prefs: _chosen('i2'));
    expect(find.byKey(const Key('moreChildren')), findsOneWidget);
    await tester.tap(find.byKey(const Key('moreChildren')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.byType(ChildrenPage), findsOneWidget);

    // Staff without children: no row.
    await tester.pumpWidget(const SizedBox());
    await _more(tester, prefs: _chosen('i2'));
    expect(find.byKey(const Key('moreChildren')), findsNothing);

    // A pure parent: their home already is the children.
    await tester.pumpWidget(const SizedBox());
    await _more(tester, backend: parentBackend([childJson('s1', 'يوسف', 'بن علي')]));
    expect(find.byKey(const Key('moreChildren')), findsNothing);
    expect(find.byKey(const Key('moreInstitutions')), findsOneWidget);
    expect(find.byKey(const Key('moreSettings')), findsNothing);
  });

  testWidgets('logoutAsksFirst', (tester) async {
    final db = await tester.runAsync(() async {
      final db = await databaseFactoryMemory.openDatabase('more-logout-unsent');
      final now = DateTime.now();
      await OutboxStore(Future.value(db)).put(
        OutboxItem(
          sessionId: 's1',
          institutionId: 'i1',
          userId: 'u1',
          body: const {'classId': 'c1'},
          status: OutboxStatus.pending,
          attempts: 2,
          nextAttemptAt: now.add(const Duration(minutes: 5)),
          updatedAt: now,
          revision: 1,
        ),
      );
      return db;
    });
    final h = await startApp(tester, '/more', refreshToken: 'r1', prefs: _chosen('i1'), db: Future.value(db!));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    // The page is longer than the test screen: bring the last row into view.
    await tester.ensureVisible(find.byKey(const Key('moreLogout')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('moreLogout')));
    expect(find.text('حصص لم تُرسل بعد'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('logoutStay')));
    expect(h.location, '/more', reason: 'still signed in');

    await tester.ensureVisible(find.byKey(const Key('moreLogout')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('moreLogout')));
    await tapAndWait(tester, find.byKey(const Key('logoutAnyway')));
    expect(h.location, startsWith('/login'));
  });

  testWidgets('membersFromMoreInstitutionsOpensInShell', (tester) async {
    final h = await _more(tester, prefs: _chosen('i1'));
    await tapAndWait(tester, find.byKey(const Key('moreInstitutions')));
    expect(find.byType(InstitutionsPage), findsOneWidget);

    await tapAndWait(tester, find.byKey(const Key('members-i1')));
    expect(tester.takeException(), isNull);
    expect(h.location, '/i/i1/members');
    expect(find.byType(MembersPage), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(h.container.read(currentInstitutionProvider), 'i1');
  });

  testWidgets('only the navigation rows have a chevron, not the logout action', (tester) async {
    await _more(tester, prefs: _chosen('i1'));
    Finder chevronIn(String key) =>
        find.descendant(of: find.byKey(Key(key)), matching: find.byIcon(Icons.chevron_right));
    expect(chevronIn('moreInstitutions'), findsOneWidget);
    expect(chevronIn('moreSettings'), findsOneWidget);
    expect(chevronIn('moreLogout'), findsNothing);
  });
}
