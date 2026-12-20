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

## Parents

- **Staff**: on a student's page, «أولياء الأمور» lists linked parents and pending invitations. «إضافة ولي أمر»
  takes an email and a relation; the result says whether the parent was linked (verified account) or invited
  (an email with an invitation link).
- **Parents**: accept the invitation link (`/invitations/{token}`, registering or signing in first), or simply verify
  the invited email or sign in with Google with it: pending invitations are claimed then. The app reloads `/me`
  afterwards and on every resume, so `childrenCount` (the «أبنائي» card and the bell) follows new links.
  A parent without an institution lands on «أبنائي» (`/children`); a child opens the read-only dashboard
  (`/children/{sid}`); a child no longer linked shows «لم يعد بإمكانك عرض هذا الطالب».
- **Notifications**: the bell (app bar of «أبنائي» and the institutions page, for parents or anyone with unread
  items) shows the unread count and opens the inbox (`/notifications`), which pages older items and marks items read.
- **Push**: not registered by the app yet. The backend's FCM sender switches on with `app.push.fcm.credentials-file`;
  app-side registration (Firebase config files, `PUT /me/device-tokens`) arrives in Milestone 6.
- **Known issue**: email links use the backend's `APP_PUBLIC_URL` with path URLs (`/invitations/…`), but the web app
  uses hash routes (`/#/invitations/…`); insert `#` after the host by hand until Milestone 6 fixes it.

Failing loads are retried automatically only for connection errors, timeouts and 5xx (twice, within a second,
`lib/core/retry_policy.dart`); a 4xx shows its error at once with a retry button.

## Tests

```bash
flutter analyze && flutter test
```

The API is faked in tests, so no backend is needed. Test containers and scopes use the app's retry policy
(`retry: appRetry`), so a test sees what a user sees.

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
