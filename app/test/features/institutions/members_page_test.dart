import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/section_header.dart';
import 'package:school_followup/core/ui/status_pill.dart';
import 'package:school_followup/features/institutions/data/institutions_repository.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';

Future<void> _send(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('inviteSend')));
  await tester.pumpAndSettle();
  await tapAndWait(tester, find.byKey(const Key('inviteSend')));
}

void main() {
  testWidgets('membersPendingSectionHeader', (tester) async {
    await startApp(tester, '/i/i1/members', refreshToken: 'r1');

    expect(find.widgetWithText(SectionHeader, 'الأعضاء'), findsOneWidget);
    expect(find.widgetWithText(SectionHeader, 'الدعوات المعلّقة'), findsOneWidget);
  });

  testWidgets('members are listed with roles and status', (tester) async {
    await startApp(tester, '/i/i1/members', refreshToken: 'r1');

    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('sara@example.com'), findsOneWidget);
    expect(find.widgetWithText(StatusPill, 'مشرف'), findsOneWidget);
    expect(find.widgetWithText(StatusPill, 'معلّم'), findsOneWidget);
    expect(find.text('لا توجد دعوات معلّقة'), findsOneWidget);
  });

  testWidgets('reloading the roles keeps half-typed input', (tester) async {
    final h = await startApp(tester, '/i/i1/members', refreshToken: 'r1');
    await tester.enterText(find.byKey(const Key('inviteEmail')), 'half@exam');

    h.container.invalidate(institutionsProvider);
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('inviteEmail')), findsOneWidget);
    expect(tester.widget<TextFormField>(find.byKey(const Key('inviteEmail'))).controller?.text, 'half@exam');
  });

  testWidgets('inviteSendsAndListsPending', (tester) async {
    final h = await startApp(tester, '/i/i1/members', refreshToken: 'r1');

    await tester.enterText(
      find.byKey(const Key('inviteEmail')),
      'new@example.com',
    );
    await _send(tester);

    final post = h.backend.calls.singleWhere(
      (c) => c.method == 'POST' && c.path.endsWith('/invitations'),
    );
    expect(post.body, {'email': 'new@example.com', 'role': 'TEACHER'});
    expect(
      find.text('new@example.com'),
      findsOneWidget,
      reason: 'listed under pending invitations',
    );
    expect(find.text('لا توجد دعوات معلّقة'), findsNothing);
  });

  testWidgets('an invalid invite email is rejected before sending', (
    tester,
  ) async {
    final h = await startApp(tester, '/i/i1/members', refreshToken: 'r1');

    await tester.enterText(find.byKey(const Key('inviteEmail')), 'nope');
    await _send(tester);

    expect(find.text('بريد إلكتروني غير صالح'), findsOneWidget);
    expect(
      h.backend.calls.where(
        (c) => c.method == 'POST' && c.path.endsWith('/invitations'),
      ),
      isEmpty,
    );
  });

  testWidgets('inviting an existing member (409) shows the Arabic message', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..forcedProblems['POST /api/v1/institutions/i1/invitations'] = (
        status: 409,
        detail: 'Already a member',
      );
    await startApp(
      tester,
      '/i/i1/members',
      backend: backend,
      refreshToken: 'r1',
    );

    await tester.enterText(
      find.byKey(const Key('inviteEmail')),
      'sara@example.com',
    );
    await _send(tester);

    expect(
      find.text('هذا الشخص عضو في المؤسسة بهذا الدور بالفعل'),
      findsOneWidget,
    );
  });

  testWidgets('revoking asks for confirmation then deletes', (tester) async {
    final backend = FakeBackend()
      ..invitations.add({
        'id': 'inv1',
        'email': 'pending@example.com',
        'role': 'TEACHER',
        'expiresAt': '2027-01-01T00:00:00.000Z',
      });
    final h = await startApp(
      tester,
      '/i/i1/members',
      backend: backend,
      refreshToken: 'r1',
    );
    expect(find.text('pending@example.com'), findsOneWidget);

    await tester.tap(find.byKey(const Key('revoke-inv1')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('revokeNo')));
    expect(h.backend.calls.where((c) => c.method == 'DELETE'), isEmpty);

    await tester.tap(find.byKey(const Key('revoke-inv1')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('revokeYes')));

    expect(h.backend.calls.where((c) => c.method == 'DELETE'), hasLength(1));
    expect(find.text('pending@example.com'), findsNothing);
  });

  testWidgets('editing a member sends roles and status', (tester) async {
    final h = await startApp(tester, '/i/i1/members', refreshToken: 'r1');

    await tester.tap(find.text('سارة'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('role-ADMIN')));
    await tester.tap(find.byKey(const Key('memberActive')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('memberSave')));

    final put = h.backend.calls.singleWhere(
      (c) => c.method == 'PUT' && c.path.endsWith('/members/m2'),
    );
    final body = put.body as Map;
    expect((body['roles'] as List).toSet(), {'ADMIN', 'TEACHER'});
    expect(body['status'], 'DISABLED');
  });

  testWidgets('a member must keep at least one role', (tester) async {
    final h = await startApp(tester, '/i/i1/members', refreshToken: 'r1');

    await tester.tap(find.text('سارة'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('role-TEACHER')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FilledButton>(
            find.descendant(
              of: find.byKey(const Key('memberSave')),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(find.text('اختر دورًا واحدًا على الأقل'), findsOneWidget);
    expect(h.backend.calls.where((c) => c.method == 'PUT'), isEmpty);
  });

  testWidgets('lastAdminErrorShown', (tester) async {
    final backend = FakeBackend()
      ..forcedProblems['PUT /api/v1/institutions/i1/members/m1'] = (
        status: 400,
        detail: 'An institution needs at least one active admin',
      );
    await startApp(
      tester,
      '/i/i1/members',
      backend: backend,
      refreshToken: 'r1',
    );

    await tester.tap(find.text('أحمد'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('memberActive')));
    await tester.pumpAndSettle();
    await tapAndWait(tester, find.byKey(const Key('memberSave')));

    expect(
      find.text('يجب أن تحتفظ المؤسسة بمشرف نشط واحد على الأقل'),
      findsOneWidget,
    );
  });
}
