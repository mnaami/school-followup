import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:school_followup/core/ui/states.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';

Map<String, Object?> _linked(String id, String name, String email, String relation) => {
  'userId': id,
  'displayName': name,
  'email': email,
  'relation': relation,
};

Map<String, Object?> _pending(String id, String email, String relation) => {
  'invitationId': id,
  'email': email,
  'relation': relation,
  'expiresAt': '2027-01-01T00:00:00.000Z',
};

Future<FakeBackend> _open(
  WidgetTester tester, {
  bool withParents = false,
  String location = '/i/i1/students/s1/parents',
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 1600);
  addTearDown(tester.view.reset);
  final backend = FakeBackend();
  if (withParents) {
    backend.linkedParents.add(_linked('p1', 'خالد بن علي', 'khaled@example.com', 'FATHER'));
    backend.pendingParents.add(_pending('pi1', 'mother@example.com', 'MOTHER'));
  }
  backend.progress = {
    'riwaya': 'WARSH',
    'direction': 'BACKWARD',
    'trackingUnit': 'SURAH',
    'percent': 0.0,
    'reached': null,
    'nextNew': null,
    'needsRevision': <Object?>[],
    'hizbs': [
      for (var n = 1; n <= 60; n++) {'number': n, 'memorizedFraction': 0.0, 'needsRevision': false},
    ],
    'memorized': <Object?>[],
  };
  await startApp(tester, location, backend: backend, refreshToken: 'r1');
  return backend;
}

Future<void> _fill(WidgetTester tester, {String? email, String? relation}) async {
  await tester.tap(find.byKey(const Key('addParent')));
  await tester.pumpAndSettle();
  if (email != null) await tester.enterText(find.byKey(const Key('parentEmail')), email);
  if (relation != null) await tester.tap(find.byKey(Key('relation-$relation')));
  await tester.pump();
}

void main() {
  testWidgets('listsLinkedAndPending', (tester) async {
    await _open(tester, withParents: true);
    expect(find.text('خالد بن علي'), findsOneWidget);
    expect(find.text('khaled@example.com'), findsOneWidget);
    expect(find.text('أب'), findsOneWidget);
    expect(find.text('mother@example.com'), findsOneWidget);
    expect(find.text('أم'), findsOneWidget);
    expect(find.text('دعوة بانتظار القبول'), findsOneWidget);
    expect(find.textContaining('2027-01-01'), findsOneWidget);
  });

  testWidgets('empty state', (tester) async {
    await _open(tester);
    expect(find.text('لا يوجد أولياء أمور مرتبطون'), findsOneWidget);
  });

  testWidgets('parentsEmptyStateText', (tester) async {
    await _open(tester);
    expect(
      find.descendant(
        of: find.byType(EmptyState),
        matching: find.text('لا يوجد أولياء أمور مرتبطون'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('emptyAddParent')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('parentEmail')), findsOneWidget);
  });

  testWidgets('addVerifiedShowsLinked', (tester) async {
    final backend = await _open(tester);
    backend.verifiedParentEmails.add('known@example.com');
    await _fill(tester, email: 'known@example.com', relation: 'GUARDIAN');
    await tester.tap(find.byKey(const Key('parentSave')));
    await tester.pumpAndSettle();
    expect(find.text('تم ربط ولي الأمر'), findsOneWidget);
    expect(find.text('ولي known@example.com'), findsOneWidget);
    expect(find.text('ولي'), findsOneWidget);
    final post = backend.calls.firstWhere((c) => c.method == 'POST' && c.path.endsWith('/parents'));
    expect(post.body, {'email': 'known@example.com', 'relation': 'GUARDIAN'});
  });

  testWidgets('addUnknownShowsInvited', (tester) async {
    await _open(tester);
    await _fill(tester, email: 'new@example.com', relation: 'MOTHER');
    await tester.tap(find.byKey(const Key('parentSave')));
    await tester.pumpAndSettle();
    expect(find.text('أُرسلت دعوة إلى new@example.com'), findsOneWidget);
    expect(find.text('دعوة بانتظار القبول'), findsOneWidget);
  });

  testWidgets('relationRequired', (tester) async {
    final backend = await _open(tester);
    await _fill(tester, email: 'new@example.com');
    await tester.tap(find.byKey(const Key('parentSave')));
    await tester.pumpAndSettle();
    expect(find.text('اختر صلة القرابة'), findsOneWidget);
    expect(backend.calls.where((c) => c.method == 'POST' && c.path.endsWith('/parents')), isEmpty);

    // the email is required too
    await tester.enterText(find.byKey(const Key('parentEmail')), '');
    await tester.tap(find.byKey(const Key('parentSave')));
    await tester.pumpAndSettle();
    expect(find.text('هذا الحقل مطلوب'), findsOneWidget);
    expect(backend.calls.where((c) => c.method == 'POST' && c.path.endsWith('/parents')), isEmpty);
  });

  testWidgets('server failure shows form error', (tester) async {
    final backend = await _open(tester);
    await _fill(tester, email: 'a@b.co', relation: 'FATHER');
    backend.forcedProblems['POST /api/v1/institutions/i1/students/s1/parents'] = (status: 500, detail: 'x');
    await tester.tap(find.byKey(const Key('parentSave')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('formError')), findsOneWidget);
  });

  testWidgets('removeAsksThenRemoves', (tester) async {
    final backend = await _open(tester, withParents: true);
    await tester.tap(find.byKey(const Key('removeParent-p1')));
    await tester.pumpAndSettle();
    expect(find.text('إزالة خالد بن علي؟ لن يرى بيانات الطالب بعد الآن'), findsOneWidget);

    await tester.tap(find.byKey(const Key('parentRemoveNo')));
    await tester.pumpAndSettle();
    expect(backend.calls.where((c) => c.method == 'DELETE'), isEmpty);
    expect(find.text('خالد بن علي'), findsOneWidget);

    await tester.tap(find.byKey(const Key('removeParent-p1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('parentRemoveYes')));
    await tester.pumpAndSettle();
    expect(backend.calls.any((c) => c.method == 'DELETE' && c.path.endsWith('/students/s1/parents/p1')), isTrue);
    expect(find.text('خالد بن علي'), findsNothing);
  });

  testWidgets('cancelPendingInvitation', (tester) async {
    final backend = await _open(tester, withParents: true);
    await tester.tap(find.byKey(const Key('cancelInvite-pi1')));
    await tester.pumpAndSettle();
    expect(find.text('إلغاء الدعوة؟'), findsOneWidget);
    await tester.tap(find.byKey(const Key('parentRemoveYes')));
    await tester.pumpAndSettle();
    expect(
      backend.calls.any((c) => c.method == 'DELETE' && c.path.endsWith('/students/s1/parent-invitations/pi1')),
      isTrue,
    );
    expect(find.text('mother@example.com'), findsNothing);
  });

  testWidgets('actionReachableFromStudentPage', (tester) async {
    await _open(tester, withParents: true, location: '/i/i1/students/s1');
    expect(find.byTooltip('أولياء الأمور'), findsOneWidget);
    await tester.tap(find.byTooltip('أولياء الأمور'));
    await tester.pumpAndSettle();
    expect(find.text('خالد بن علي'), findsOneWidget);
  });
}
