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
import 'package:sembast/sembast_memory.dart' show databaseFactoryMemory;
import 'package:shared_preferences/shared_preferences.dart';

import 'core/fake_backend.dart';

const _host = 'hifz.verathic.com';
const _package = 'org.schoolfollowup.school_followup';

/// What Android hands Flutter for an App Link: the URL's path and query.
String _initialRoute(String url) {
  final uri = Uri.parse(url);
  return uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
}

Future<GoRouter> _open(WidgetTester tester, String url, {String? refreshToken}) async {
  SharedPreferences.setMockInitialValues({});
  final container = ProviderContainer(
    retry: appRetry,
    overrides: [
      tokenStoreProvider.overrideWithValue(MemoryTokenStore(refreshToken)),
      httpClientAdapterProvider.overrideWithValue(FakeBackend()),
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      localDbProvider.overrideWithValue(databaseFactoryMemory.openDatabase('links-${url.hashCode}')),
    ],
  );
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(authControllerProvider.future));
  final router = container.read(routerProvider)..go(_initialRoute(url));
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SchoolFollowupApp()));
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
    });
  });

  group('Android App Links wiring', () {
    test('manifest verifies the host and each emailed path', () {
      final xml = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(xml, contains('android:autoVerify="true"'));
      expect(xml, contains('android:scheme="https"'));
      expect(xml, contains('android:host="$_host"'));
      for (final p in ['/invitations/', '/reset-password', '/verify-email']) {
        expect(xml, contains('android:pathPrefix="$p"'), reason: p);
      }
    });

    test('assetlinks.json names the package and a SHA-256 fingerprint', () {
      final json = jsonDecode(File('web/.well-known/assetlinks.json').readAsStringSync()) as List<dynamic>;
      final entry = json.single as Map<String, dynamic>;
      expect(entry['relation'], ['delegate_permission/common.handle_all_urls']);
      final target = entry['target'] as Map<String, dynamic>;
      expect(target['namespace'], 'android_app');
      expect(target['package_name'], _package);
      final prints = (target['sha256_cert_fingerprints'] as List).cast<String>();
      expect(prints, isNotEmpty);
      for (final f in prints) {
        expect(f, matches(RegExp(r'^([0-9A-F]{2}:){31}[0-9A-F]{2}$')));
      }
    });
  });
}
