/// Backend base URL, set with `--dart-define=API_BASE_URL=...`.
/// The Android emulator reaches the host machine at `http://10.0.2.2:8080`.
const String apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8080');

/// Google OAuth client id, set with `--dart-define=GOOGLE_CLIENT_ID=...`.
/// The Google sign-in button is hidden while this is empty.
const String googleClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');
