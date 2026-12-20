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

/// Google OAuth client id, set with `--dart-define=GOOGLE_CLIENT_ID=...`.
/// The Google sign-in button is hidden while this is empty.
const String googleClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');
