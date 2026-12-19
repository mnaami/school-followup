import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/auth/auth_controller.dart';

import '../../core/fake_backend.dart';
import 'auth_harness.dart';

void main() {
  testWidgets('verifying the email reloads me (a pending parent link may be claimed)', (tester) async {
    final backend = FakeBackend();
    final h = await startApp(tester, '/institutions', backend: backend, refreshToken: 'r1');
    backend.me = {...FakeBackend.meJson, 'childrenCount': 1};

    h.router.go('/verify-email?token=t1');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('verified')), findsOneWidget);
    final auth = h.container.read(authControllerProvider).value;
    expect((auth! as SignedIn).me.childrenCount, 1);
  });
}
