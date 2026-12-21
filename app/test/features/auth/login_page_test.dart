import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/core/config.dart';
import 'package:school_followup/core/ui/app_logo.dart';

import '../../core/fake_backend.dart';
import 'auth_harness.dart';

void main() {
  testWidgets('loginShowsLogoLockup', (tester) async {
    await startApp(tester, '/login');

    expect(find.byType(BrandLockup), findsOneWidget);
    expect(find.text('لحلقات تحفيظ القرآن'), findsOneWidget);
  });

  testWidgets('the brand band is anchored at the top, full-bleed, with the card right under it', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 24);
    addTearDown(tester.view.reset);
    await startApp(tester, '/login');

    final band = tester.getRect(find.byKey(const Key('authBrandBand')));
    expect(band.top, 0, reason: 'under the status bar, no empty band above');
    expect(band.width, 400, reason: 'full-bleed');
    // The lockup stays clear of the status bar.
    expect(tester.getRect(find.byType(BrandLockup)).top, greaterThanOrEqualTo(24));
    final card = tester.getRect(find.byKey(const Key('authCard')));
    expect(card.top - band.bottom, lessThanOrEqualTo(AppSpace.lg));

    // Still scrollable with the keyboard open.
    tester.view.viewInsets = const FakeViewPadding(bottom: 500);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.byKey(const Key('submit')), 100, scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('submit')).hitTestable(), findsOneWidget);
  });

  testWidgets('loginShowsFieldErrors', (tester) async {
    final backend = FakeBackend()..loginFieldErrors = {'email': 'must be a well-formed email address'};
    await startApp(tester, '/login', backend: backend);

    await tester.enterText(find.byKey(const Key('email')), 'a@b.co');
    await tester.enterText(find.byKey(const Key('password')), 'whatever1');
    await tapAndWait(tester, find.byKey(const Key('submit')));

    expect(find.text('بريد إلكتروني غير صالح'), findsOneWidget);
    expect(find.textContaining('well-formed'), findsNothing);
  });

  testWidgets('loginSuccessNavigatesToInstitutions', (tester) async {
    final h = await startApp(tester, '/login');

    await tester.enterText(find.byKey(const Key('email')), 'teacher@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'password1');
    await tapAndWait(tester, find.byKey(const Key('submit')));

    expect(h.location, '/institutions');
  });

  testWidgets('wrongPasswordShowsMessage', (tester) async {
    final backend = FakeBackend()..rejectLogin = true;
    final h = await startApp(tester, '/login', backend: backend);

    await tester.enterText(find.byKey(const Key('email')), 'teacher@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'wrong-pass');
    await tapAndWait(tester, find.byKey(const Key('submit')));

    expect(find.text('بيانات الدخول غير صحيحة'), findsOneWidget);
    expect(h.location, startsWith('/login'));
  });

  testWidgets('a 429 on login shows the too-many-requests message', (tester) async {
    final backend = FakeBackend()..loginTooManyRequests = true;
    final h = await startApp(tester, '/login', backend: backend);

    await tester.enterText(find.byKey(const Key('email')), 'teacher@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'password1');
    await tapAndWait(tester, find.byKey(const Key('submit')));

    expect(find.text('محاولات كثيرة، حاول مرة أخرى بعد قليل'), findsOneWidget);
    expect(h.location, startsWith('/login'));
  });

  testWidgets('googleButtonIsHiddenWithoutClientId', (tester) async {
    expect(googleClientId, isEmpty);
    await startApp(tester, '/login');
    expect(find.byKey(const Key('google')), findsNothing);
  });

  testWidgets('register checks the password client side and maps a 409', (tester) async {
    final backend = FakeBackend()..registerStatus = 409;
    final h = await startApp(tester, '/register', backend: backend);

    await tester.enterText(find.byKey(const Key('displayName')), 'معلم');
    await tester.enterText(find.byKey(const Key('email')), 'a@b.co');
    await tester.enterText(find.byKey(const Key('password')), 'short');
    await tapAndWait(tester, find.byKey(const Key('submit')));
    expect(find.text('كلمة المرور يجب ألا تقل عن ٨ أحرف'), findsOneWidget);
    expect(backend.callsTo('/api/v1/auth/register'), isEmpty);

    await tester.enterText(find.byKey(const Key('password')), 'long-enough-1');
    await tapAndWait(tester, find.byKey(const Key('submit')));
    expect(find.text('هذا البريد الإلكتروني مسجّل مسبقًا'), findsOneWidget);
    expect(h.location, startsWith('/register'));
  });

  testWidgets('forgot password always shows the same confirmation', (tester) async {
    final backend = FakeBackend();
    await startApp(tester, '/forgot', backend: backend);

    await tester.enterText(find.byKey(const Key('email')), 'nobody@example.com');
    await tapAndWait(tester, find.byKey(const Key('submit')));

    expect(find.textContaining('إن كان هذا البريد مسجّلًا'), findsOneWidget);
    expect(backend.callsTo('/api/v1/auth/password/forgot'), hasLength(1));
  });

  testWidgets('reset password posts the token and the new password', (tester) async {
    final backend = FakeBackend();
    await startApp(tester, '/reset-password?token=abc', backend: backend);

    await tester.enterText(find.byKey(const Key('password')), 'brand-new-pass');
    await tapAndWait(tester, find.byKey(const Key('submit')));

    final body = backend.callsTo('/api/v1/auth/password/reset').single.body as Map;
    expect(body['token'], 'abc');
    expect(body['newPassword'], 'brand-new-pass');
    expect(find.text('تم تغيير كلمة المرور. يمكنك تسجيل الدخول الآن.'), findsOneWidget);
  });

  testWidgets('reset password with a bad token shows the Arabic message', (tester) async {
    final backend = FakeBackend()..resetStatus = 400;
    await startApp(tester, '/reset-password?token=abc', backend: backend);

    await tester.enterText(find.byKey(const Key('password')), 'brand-new-pass');
    await tapAndWait(tester, find.byKey(const Key('submit')));

    expect(find.text('رابط إعادة التعيين غير صالح أو منتهي'), findsOneWidget);
  });

  testWidgets('verify email posts the token exactly once and shows the result', (tester) async {
    final backend = FakeBackend();
    await startApp(tester, '/verify-email?token=t1', backend: backend, refreshToken: 'r1');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    expect(backend.callsTo('/api/v1/auth/email/verify'), hasLength(1));
    expect(find.text('تم تأكيد بريدك الإلكتروني'), findsOneWidget);
  });

  testWidgets('verify email shows a failure message for a bad token', (tester) async {
    final backend = FakeBackend()..verifyStatus = 400;
    await startApp(tester, '/verify-email?token=t1', backend: backend, refreshToken: 'r1');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    expect(find.textContaining('تعذّر تأكيد البريد'), findsOneWidget);
  });
}
