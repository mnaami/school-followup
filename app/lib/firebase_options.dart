// Firebase configuration of project `school-followup-518310`, written by hand
// from the Firebase console values (equivalent to `flutterfire configure`).
// These are client identifiers, public by design: they ship inside every web
// page and APK. No service-account data belongs here.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// [FirebaseOptions] for the platforms that receive push: Android and Web.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    throw UnsupportedError('Firebase is only configured for Android and Web (no push on $defaultTargetPlatform).');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDQTszHMfMU45fHDOhuhWmCwqbgjd5ne9k',
    appId: '1:638017147184:web:4332b28770ec7872ce78f5',
    messagingSenderId: '638017147184',
    projectId: 'school-followup-518310',
    authDomain: 'school-followup-518310.firebaseapp.com',
    storageBucket: 'school-followup-518310.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBdMtxmWXcEwvV_VuDeSCl3T47csVTFJwg',
    appId: '1:638017147184:android:3af220b2d0e7e72ece78f5',
    messagingSenderId: '638017147184',
    projectId: 'school-followup-518310',
    storageBucket: 'school-followup-518310.firebasestorage.app',
  );
}

/// The Web Push (VAPID) public key, passed to `getToken` on the web.
const String webPushVapidKey =
    'BDQkHF8YyXjTED8uz1xJwh640ajV2Ael2vPw8qc3qPyfgbe_F43rR4x1xFZbZNM0PEYhb6ypkfTXlsal4QMmuHg';
