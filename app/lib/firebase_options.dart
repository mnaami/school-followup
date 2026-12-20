// Firebase configuration of project `school-followup-518310`, written by hand
// from the Firebase console values (equivalent to `flutterfire configure`).
// No service-account data belongs here.
//
// The API keys are NOT committed: they come from the build
// (`--dart-define-from-file=env/firebase.dev.json` or `.prod.json`, or
// `--dart-define=FIREBASE_WEB_API_KEY=…` in CI; see README.md). Without the
// key for the running platform push is disabled and the app runs without it.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show TargetPlatform;

/// The web app's Firebase API key, from the build; empty when not supplied.
const String firebaseWebApiKey = String.fromEnvironment('FIREBASE_WEB_API_KEY');

/// The Android app's Firebase API key, from the build; empty when not supplied.
const String firebaseAndroidApiKey = String.fromEnvironment('FIREBASE_ANDROID_API_KEY');

/// [FirebaseOptions] for the platforms that receive push: Android and Web.
class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  /// The options for [web] / [platform], or null when that build has no push
  /// (not Android or Web) or its API key was not supplied at build time.
  static FirebaseOptions? forPlatform({
    required bool web,
    required TargetPlatform platform,
    String webApiKey = firebaseWebApiKey,
    String androidApiKey = firebaseAndroidApiKey,
  }) {
    if (web) return webApiKey.isEmpty ? null : webOptions(webApiKey);
    if (platform == TargetPlatform.android) return androidApiKey.isEmpty ? null : androidOptions(androidApiKey);
    return null;
  }

  static FirebaseOptions webOptions(String apiKey) => FirebaseOptions(
    apiKey: apiKey,
    appId: '1:638017147184:web:4332b28770ec7872ce78f5',
    messagingSenderId: '638017147184',
    projectId: 'school-followup-518310',
    authDomain: 'school-followup-518310.firebaseapp.com',
    storageBucket: 'school-followup-518310.firebasestorage.app',
  );

  static FirebaseOptions androidOptions(String apiKey) => FirebaseOptions(
    apiKey: apiKey,
    appId: '1:638017147184:android:ea312a4ba1311b3ece78f5',
    messagingSenderId: '638017147184',
    projectId: 'school-followup-518310',
    storageBucket: 'school-followup-518310.firebasestorage.app',
  );
}

/// The Web Push (VAPID) public key, passed to `getToken` on the web.
const String webPushVapidKey =
    'BDQkHF8YyXjTED8uz1xJwh640ajV2Ael2vPw8qc3qPyfgbe_F43rR4x1xFZbZNM0PEYhb6ypkfTXlsal4QMmuHg';
