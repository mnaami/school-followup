# School Follow-up app

Flutter app for Android, macOS and Web. The UI is Arabic only and right-to-left.
It talks to the Spring Boot backend in `../backend`.

## Backend

From the repo root:

```bash
docker compose up -d --build
```

Check `http://localhost:8080/actuator/health`. The backend's CORS default allows `localhost` on any port.

## Run

```bash
cd app && flutter pub get
```

| Platform | Command |
| --- | --- |
| Web | `flutter run -d chrome --web-port 5173 --dart-define=API_BASE_URL=http://localhost:8080` |
| macOS | `flutter run -d macos` |
| Android emulator | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080` |

`API_BASE_URL` defaults to `http://localhost:8080`. The emulator reaches the host through `10.0.2.2`.

`GOOGLE_CLIENT_ID` (`--dart-define=GOOGLE_CLIENT_ID=<web client id>`) enables Google sign-in.
When it is empty the button is hidden. Never commit a real id here; use your own build config.

Debug builds: `flutter build apk --debug`, `flutter build macos --debug`, `flutter build web`.
The Android build needs a JDK that Gradle 8.12 accepts (17 or 21). If Flutter picks Android Studio's JDK 25,
point it at a 21 with `flutter config --jdk-dir <path>`.

## Tests

```bash
flutter analyze && flutter test
```

The API is faked in tests, so no backend is needed.

## Generated code

- **API client** (`packages/api_client`, from `openapi.json`, needs Docker):
  ```bash
  cd backend && UPDATE_OPENAPI=1 ./gradlew test --tests '*OpenApiContractIT'
  tools/gen-api-client.sh   # from the repo root
  ```
- **Riverpod, freezed, json**: `flutter pub run build_runner build -d`.
  `dart run build_runner` does not work with this setup.
- **Localization** (`lib/l10n/app_ar.arb`, the only place for UI strings): `flutter gen-l10n`.
  `flutter pub get` and `flutter run` also run it.

## Local data

A session save is written to the outbox first, then sent with a client-generated id (the server PUT is idempotent).
Failed sends are retried with backoff. The outbox lives in a sembast database named `school_followup.db`:
a file in the app support directory on Android and macOS, IndexedDB on Web.
The refresh token is in secure storage on Android and macOS, and in `sessionStorage` on Web.
To reset local state, clear the app's data (Web: clear site data for the origin).
