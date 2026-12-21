import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/features/institutions/data/institutions_repository.dart';

import '../../core/fake_backend.dart';
import 'auth_harness.dart';

void main() {
  testWidgets('invitationPreviewShowsInstitutionAndRole', (tester) async {
    final h = await startApp(tester, '/invitations/tok');

    expect(find.textContaining('مسجد النور'), findsWidgets);
    expect(find.textContaining('معلّم'), findsOneWidget);
    // Signed out: sign in / register, no accept button.
    expect(find.byKey(const Key('signIn')), findsOneWidget);
    expect(find.byKey(const Key('register')), findsOneWidget);
    expect(find.byKey(const Key('accept')), findsNothing);

    await tester.tap(find.byKey(const Key('signIn')));
    await tester.pumpAndSettle();
    expect(h.location, '/login?from=${Uri.encodeComponent('/invitations/tok')}');
  });

  testWidgets('acceptAfterSignInJoinsAndOpensInstitution', (tester) async {
    final h = await startApp(tester, '/invitations/tok');
    await tester.tap(find.byKey(const Key('signIn')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('email')), 'new@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'password1');
    await tapAndWait(tester, find.byKey(const Key('submit')));
    expect(h.location, '/invitations/tok', reason: 'returns to the invitation after sign-in');

    await tapAndWait(tester, find.byKey(const Key('accept')));

    expect(h.backend.callsTo('/api/v1/invitations/tok/accept'), hasLength(1));
    expect(h.container.read(currentInstitutionProvider), 'i9');
    expect(h.location, '/i/i9/classes');
  });

  testWidgets('accepting refreshes the cached institution list', (tester) async {
    final h = await startApp(tester, '/invitations/tok', refreshToken: 'r1');
    await tester.runAsync(() async {
      final keepAlive = h.container.listen(institutionsProvider, (_, _) {});
      addTearDown(keepAlive.close);
      await h.container.read(institutionsProvider.future);
    });
    expect(h.backend.callsTo('/api/v1/institutions'), hasLength(1));

    await tapAndWait(tester, find.byKey(const Key('accept')));

    expect(h.backend.callsTo('/api/v1/institutions'), hasLength(2), reason: 'the new membership must show up');
  });

  testWidgets('accepting a membership reloads me', (tester) async {
    final h = await startApp(tester, '/invitations/tok', refreshToken: 'r1');
    final meCalls = h.backend.callsTo('/api/v1/me').length;
    await tapAndWait(tester, find.byKey(const Key('accept')));
    expect(h.backend.callsTo('/api/v1/me').length, meCalls + 1, reason: 'membershipCount must count the new one');
  });

  testWidgets('a mismatched email (403) explains why', (tester) async {
    final backend = FakeBackend()..invitationAcceptStatus = 403;
    final h = await startApp(tester, '/invitations/tok', backend: backend, refreshToken: 'r1');

    await tapAndWait(tester, find.byKey(const Key('accept')));

    expect(find.textContaining('بريد إلكتروني آخر'), findsOneWidget);
    expect(h.location, '/invitations/tok');
  });

  testWidgets('an unknown or expired invitation (404) shows the invalid message', (tester) async {
    final backend = FakeBackend()..invitationPreviewStatus = 404;
    await startApp(tester, '/invitations/tok', backend: backend);

    expect(find.text('الدعوة غير صالحة أو منتهية'), findsOneWidget);
    expect(find.byKey(const Key('signIn')), findsNothing);
  });

  testWidgets('a parent invitation names the children, not a role', (tester) async {
    final backend = FakeBackend()..invitationKind = 'PARENT';
    await startApp(tester, '/invitations/tok', backend: backend);

    expect(find.text('دعوة لمتابعة أبنائك في مسجد النور'), findsOneWidget);
    expect(find.textContaining('الدور'), findsNothing);
    expect(find.textContaining('معلّم'), findsNothing);
  });

  testWidgets('parentInvitationAcceptGoesToChildren', (tester) async {
    final backend = FakeBackend()
      ..invitationKind = 'PARENT'
      ..invitationInstitutionId = 'i1';
    final h = await startApp(tester, '/invitations/tok', backend: backend, refreshToken: 'r1');
    final meCalls = backend.callsTo('/api/v1/me').length;
    // The accept links the child on the server.
    backend
      ..me = {...FakeBackend.meJson, 'childrenCount': 1}
      ..children = [
        {
          'studentId': 's1',
          'firstName': 'يوسف',
          'lastName': 'بن علي',
          'institutionId': 'i1',
          'institutionName': 'مسجد النور',
          'className': null,
          'riwaya': 'WARSH',
          'relation': 'FATHER',
          'percent': 0.1,
          'reached': null,
        },
      ];

    await tapAndWait(tester, find.byKey(const Key('accept')));

    expect(backend.callsTo('/api/v1/invitations/tok/accept'), hasLength(1));
    expect(backend.callsTo('/api/v1/me').length, greaterThan(meCalls), reason: 'me is reloaded');
    final auth = h.container.read(authControllerProvider).value;
    expect((auth! as SignedIn).me.childrenCount, 1);
    expect(h.container.read(currentInstitutionProvider), isNull, reason: 'a parent link selects no institution');
    expect(h.location, '/children');
    expect(find.text('يوسف بن علي'), findsOneWidget);
  });
}
