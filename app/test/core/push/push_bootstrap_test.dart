import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/push/firebase_push_messaging_port.dart';
import 'package:school_followup/core/push/push_bootstrap.dart';
import 'package:school_followup/core/push/push_registration.dart';
import 'package:school_followup/firebase_options.dart';

void main() {
  late List<FirebaseOptions> inits;
  Future<void> fakeInit(FirebaseOptions options) async => inits.add(options);

  setUp(() => inits = []);

  test('tests are built without Firebase API keys', () {
    expect(firebaseWebApiKey, isEmpty);
    expect(firebaseAndroidApiKey, isEmpty);
  });

  test('web without FIREBASE_WEB_API_KEY: push disabled, Firebase never initialised', () {
    final port = createPushPort(web: true, platform: TargetPlatform.linux, initialize: fakeInit);
    expect(port, isNull);
    expect(inits, isEmpty);
  });

  test('android without FIREBASE_ANDROID_API_KEY: push disabled, Firebase never initialised', () {
    final port = createPushPort(
      web: false,
      platform: TargetPlatform.android,
      webApiKey: 'web-only',
      initialize: fakeInit,
    );
    expect(port, isNull);
    expect(inits, isEmpty);
  });

  test('platforms without push never touch Firebase, even with keys', () {
    final port = createPushPort(
      web: false,
      platform: TargetPlatform.macOS,
      webApiKey: 'k',
      androidApiKey: 'k',
      initialize: fakeInit,
    );
    expect(port, isNull);
    expect(inits, isEmpty);
  });

  test('with the key, Firebase initialises with that key and a real port is returned', () async {
    final port = createPushPort(web: true, platform: TargetPlatform.linux, webApiKey: 'test-web-key', initialize: fakeInit);
    expect(port, isA<FirebasePushMessagingPort>());
    await (port! as FirebasePushMessagingPort).ready;
    expect(inits.single.apiKey, 'test-web-key');
    expect(inits.single.projectId, 'school-followup-518310');
  });

  test('the app container started like main() has no push port without a key', () {
    final container = ProviderContainer(
      overrides: [
        pushMessagingPortProvider.overrideWithValue(
          createPushPort(web: true, platform: TargetPlatform.linux, initialize: fakeInit),
        ),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(pushMessagingPortProvider), isNull);
    expect(inits, isEmpty);
  });
}
