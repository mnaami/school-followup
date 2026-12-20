import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/features/home/presentation/admin_home.dart';

import '../../core/fake_backend.dart';
import 'home_fixtures.dart';

FakeBackend _admin({int pending = 2}) => staffBackend(
  roles: ['ADMIN'],
  home: homeJson(admin: adminSectionJson(pendingInvitations: pending)),
);

void main() {
  testWidgets('adminKpis', (tester) async {
    await startHome(tester, _admin());
    expect(find.byType(AdminHomeView), findsOneWidget);
    expect(find.text('مدير · مسجد الإمام مالك'), findsOneWidget);
    expect(find.text('نظرة عامة'), findsOneWidget);
    expect(find.text('الطلاب'), findsOneWidget);
    expect(find.text('128'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('31'), findsOneWidget);
    expect(find.text('88٪'), findsOneWidget);
  });

  testWidgets('staleClassOpensClass', (tester) async {
    final h = await startHome(tester, _admin());
    expect(
      find.descendant(of: find.byKey(const Key('staleClass-c9')), matching: find.text('لا حصص منذ 8 أيام')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('staleClass-c9')));
    await tester.pumpAndSettle();
    expect(h.topLocation, '/i/i1/classes/c9');
  });

  testWidgets('a class that never had a session says so', (tester) async {
    await startHome(
      tester,
      staffBackend(
        roles: ['ADMIN'],
        home: homeJson(
          admin: adminSectionJson(
            staleClasses: [
              {'classId': 'c8', 'name': 'حلقة جديدة', 'lastSessionDate': null},
            ],
          ),
        ),
      ),
    );
    expect(
      find.descendant(of: find.byKey(const Key('staleClass-c8')), matching: find.text('لا حصص بعد')),
      findsOneWidget,
    );
  });

  testWidgets('pendingRowOpensMembers', (tester) async {
    final h = await startHome(tester, _admin());
    await tester.scrollUntilVisible(find.byKey(const Key('pendingInvitationsRow')), 200);
    expect(find.text('2 دعوة لم تُقبل بعد'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pendingInvitationsRow')));
    await tester.pumpAndSettle();
    expect(h.topLocation, '/i/i1/members');

    await tester.pumpWidget(const SizedBox());
    await startHome(tester, _admin(pending: 0));
    expect(find.byKey(const Key('pendingInvitationsRow')), findsNothing);
  });

  testWidgets('noRecordFabForAdminWhoTeachesNothing', (tester) async {
    await startHome(tester, _admin());
    expect(find.byType(AdminHomeView), findsOneWidget);
    expect(find.byKey(const Key('recordFab')), findsNothing);
  });

  testWidgets('adminHomeFitsAt360WithLongNames', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const long = 'عبدالرحمنبنعبداللهالمصطفىالأمي';
    final backend = staffBackend(
      roles: ['ADMIN'],
      home: homeJson(
        institutionName: long,
        admin: adminSectionJson(
          studentCount: 12800,
          classCount: 999,
          sessionsLast7Days: 12345,
          rate: 1.0,
          pendingInvitations: 999,
          staleClasses: [
            for (var i = 0; i < 8; i++) {'classId': 'c$i', 'name': long, 'lastSessionDate': '2025-01-01'},
          ],
        ),
      ),
    );
    await startHome(tester, backend);
    expect(find.byType(AdminHomeView), findsOneWidget);
    expect(tester.takeException(), isNull);
    for (var i = 0; i < 12; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
