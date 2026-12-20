import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_followup/app.dart';
import 'package:school_followup/core/api.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/auth/token_store.dart';
import 'package:school_followup/core/retry_policy.dart';
import 'package:school_followup/core/storage/local_db.dart';
import 'package:school_followup/features/auth/presentation/accept_invitation_page.dart';
import 'package:school_followup/features/auth/presentation/reset_password_page.dart';
import 'package:school_followup/features/auth/presentation/verify_email_page.dart';
import 'package:sembast/sembast_memory.dart' show databaseFactoryMemory;
import 'package:shared_preferences/shared_preferences.dart';

import 'core/fake_backend.dart';

var _dbCount = 0;
const _host = 'hifz.verathic.com';
const _package = 'org.schoolfollowup.school_followup';
const _uploadKeySha256 =
    'C8:A5:F3:73:97:67:DA:62:CC:57:EC:3D:4A:74:20:BC:0C:D9:6C:6D:E7:57:7F:E4:36:35:F2:3C:FF:2B:25:9D';

/// What Android hands Flutter for an App Link: the URL's path and query.
String _initialRoute(String url) {
  final uri = Uri.parse(url);
  return uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
}

Future<GoRouter> _open(WidgetTester tester, String url, {String? refreshToken, bool cold = false}) async {
  SharedPreferences.setMockInitialValues({});
  final container = ProviderContainer(
    retry: appRetry,
    overrides: [
      tokenStoreProvider.overrideWithValue(MemoryTokenStore(refreshToken)),
      httpClientAdapterProvider.overrideWithValue(FakeBackend()),
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      localDbProvider.overrideWithValue(databaseFactoryMemory.openDatabase('links-${_dbCount++}')),
    ],
  );
  addTearDown(container.dispose);
  // Cold start: the link is routed while the session is still being restored
  // (the router parks it on the splash); only then does the restore finish.
  late final GoRouter router;
  if (cold) {
    // What Android does: the link is the platform's initial route, handed to the
    // router on the first frame, while the session is still being restored.
    tester.binding.platformDispatcher.defaultRouteNameTestValue = _initialRoute(url);
    addTearDown(tester.binding.platformDispatcher.clearDefaultRouteNameTestValue);
    router = container.read(routerProvider); // reads the platform's initial route
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SchoolFollowupApp()));
    // The fake backend answers the refresh after a (fake-clock) delay.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.runAsync(() => container.read(authControllerProvider.future));
  } else {
    await tester.runAsync(() => container.read(authControllerProvider.future));
    router = container.read(routerProvider)..go(_initialRoute(url));
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SchoolFollowupApp()));
  }
  await tester.pumpAndSettle();
  return router;
}

void main() {
  group('email links open the matching screen', () {
    testWidgets('invitation link, signed out', (tester) async {
      final router = await _open(tester, 'https://$_host/invitations/tok123');
      expect(router.routeInformationProvider.value.uri.path, '/invitations/tok123');
      expect(find.byType(AcceptInvitationPage), findsOneWidget);
    });

    testWidgets('reset-password link, signed out', (tester) async {
      final router = await _open(tester, 'https://$_host/reset-password?token=abc');
      expect(router.routeInformationProvider.value.uri.toString(), '/reset-password?token=abc');
      expect(find.byType(ResetPasswordPage), findsOneWidget);
    });

    testWidgets('verify-email link, signed in', (tester) async {
      final router = await _open(tester, 'https://$_host/verify-email?token=t1', refreshToken: 'r1');
      expect(router.routeInformationProvider.value.uri.toString(), '/verify-email?token=t1');
      expect(find.byType(VerifyEmailPage), findsOneWidget);
    });
  });

  group('cold start (link arrives before the session is restored)', () {
    testWidgets('invitation link, signed out (expired session)', (tester) async {
      final router = await _open(tester, 'https://$_host/invitations/tok123', refreshToken: 'stale', cold: true);
      expect(router.routeInformationProvider.value.uri.toString(), '/invitations/tok123');
      expect(find.byType(AcceptInvitationPage), findsOneWidget);
      expect(tester.widget<AcceptInvitationPage>(find.byType(AcceptInvitationPage)).token, 'tok123');
    });

    testWidgets('reset-password link keeps its token, signed out', (tester) async {
      final router = await _open(tester, 'https://$_host/reset-password?token=abc', refreshToken: 'stale', cold: true);
      expect(router.routeInformationProvider.value.uri.toString(), '/reset-password?token=abc');
      expect(find.byType(ResetPasswordPage), findsOneWidget);
      expect(tester.widget<ResetPasswordPage>(find.byType(ResetPasswordPage)).token, 'abc');
    });

    testWidgets('invitation link, signed in', (tester) async {
      final router = await _open(tester, 'https://$_host/invitations/tok123', refreshToken: 'r1', cold: true);
      expect(router.routeInformationProvider.value.uri.toString(), '/invitations/tok123');
      expect(find.byType(AcceptInvitationPage), findsOneWidget);
    });
  });

  group('Android App Links wiring', () {
    test('manifest verifies the host and only the emailed paths', () {
      final xml = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      final filters = RegExp(r'<intent-filter[^>]*android:autoVerify="true"[^>]*>(.*?)</intent-filter>', dotAll: true)
          .allMatches(xml)
          .toList();
      expect(filters, hasLength(1));
      final body = filters.single.group(1)!;
      expect(body, contains('android.intent.action.VIEW'));
      expect(body, contains('android.intent.category.BROWSABLE'));
      final data = RegExp(r'<data\s([^>]*?)/?>').allMatches(body).map((m) => m.group(1)!).toList();
      expect(data, hasLength(3));
      final prefixes = <String>{};
      for (final d in data) {
        expect(d, contains('android:scheme="https"'));
        expect(d, contains('android:host="$_host"'));
        final m = RegExp(r'android:pathPrefix="([^"]*)"').firstMatch(d);
        expect(m, isNotNull, reason: 'host-only <data>: $d');
        prefixes.add(m!.group(1)!);
      }
      expect(prefixes, {'/invitations/', '/reset-password', '/verify-email'});
    });

    test('assetlinks.json names the package and a SHA-256 fingerprint', () {
      final json = jsonDecode(File('web/.well-known/assetlinks.json').readAsStringSync()) as List<dynamic>;
      final entry = json.single as Map<String, dynamic>;
      expect(entry['relation'], ['delegate_permission/common.handle_all_urls']);
      final target = entry['target'] as Map<String, dynamic>;
      expect(target['namespace'], 'android_app');
      expect(target['package_name'], _package);
      final prints = (target['sha256_cert_fingerprints'] as List).cast<String>();
      expect(prints, [_uploadKeySha256]);
    });
  });
}
