import 'package:flutter/foundation.dart';

const String _apiBaseUrlDefine = String.fromEnvironment('API_BASE_URL');

/// The production host: the API lives under `/api` on the same origin as the web app.
const String productionBaseUrl = 'https://hifz.verathic.com';

/// Backend base URL. `--dart-define=API_BASE_URL=...` always wins. Without it:
/// * release on the web → the page's own origin (the app is served by the same
///   host as the API, so any deployment hostname works);
/// * any other release build (the APK) → [productionBaseUrl];
/// * debug and profile → `http://localhost:8080` (the Android emulator reaches
///   the host machine at `http://10.0.2.2:8080`).
String get apiBaseUrl => resolveApiBaseUrl(
      define: _apiBaseUrlDefine,
      release: kReleaseMode,
      web: kIsWeb,
      origin: kIsWeb ? Uri.base.origin : null,
    );

@visibleForTesting
String resolveApiBaseUrl({required String define, required bool release, required bool web, String? origin}) {
  if (define.isNotEmpty) return define;
  if (!release) return 'http://localhost:8080';
  return web && origin != null ? origin : productionBaseUrl;
}

const String _googleClientIdDefine = String.fromEnvironment('GOOGLE_CLIENT_ID');

/// The production Google OAuth *web* client id. The web app signs in with it,
/// and on Android it is the `serverClientId` (the ID token's audience the
/// backend checks against `APP_GOOGLE_CLIENT_IDS`). Public by design.
const String webGoogleClientId = '638017147184-tsv9dv94mv9ojssvbklk3pp2g577d7hk.apps.googleusercontent.com';

/// Google OAuth client id. `--dart-define=GOOGLE_CLIENT_ID=...` always wins;
/// release Android and Web builds default to [webGoogleClientId]. The Google
/// sign-in button is hidden while this is empty (debug builds, macOS).
String get googleClientId => resolveGoogleClientId(
      define: _googleClientIdDefine,
      release: kReleaseMode,
      web: kIsWeb,
      platform: defaultTargetPlatform,
    );

@visibleForTesting
String resolveGoogleClientId({
  required String define,
  required bool release,
  required bool web,
  required TargetPlatform platform,
}) {
  if (define.isNotEmpty) return define;
  if (release && (web || platform == TargetPlatform.android)) return webGoogleClientId;
  return '';
}
