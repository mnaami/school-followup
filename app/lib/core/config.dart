/// Backend base URL, set with `--dart-define=API_BASE_URL=...`.
/// The Android emulator reaches the host machine at `http://10.0.2.2:8080`.
const String apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8080');
