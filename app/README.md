# School Follow-up app

Flutter app for Android, macOS and Web. The UI is Arabic only and right-to-left.
It talks to the Spring Boot backend in `../backend`.

## Backend

From the repo root:

```bash
docker compose up -d --build
```

Check `http://localhost:8080/actuator/health`. The backend's CORS default allows `localhost` on any port.

## Firebase keys (push) — first step

The Firebase API keys are **not in git**. Each build gets them from a git-ignored env file: **DEV** for
debug/profile/local web runs, **PROD** for release builds. Without a key the app runs normally with push disabled
(tests never need one).

| File | Committed | What |
| --- | --- | --- |
| `env/firebase.dev.json.example`, `env/firebase.prod.json.example` | yes | format, empty values |
| `env/firebase.dev.json`, `env/firebase.prod.json` | **no** | `FIREBASE_WEB_API_KEY`, `FIREBASE_ANDROID_API_KEY` |
| `web/firebase-messaging-sw.template.js`, `android/app/google-services.template.json` | yes | placeholders |
| `web/firebase-messaging-sw.js`, `android/app/src/{debug,profile,release}/google-services.json` | **no** | generated |

One-time setup (the canonical copies live outside the repo, in `~/.secrets/schoolfollowup/`):

```bash
# from the repo root; symlinks (or cp) the real files into app/env/
ln -s ~/.secrets/schoolfollowup/firebase.dev.json  app/env/firebase.dev.json
ln -s ~/.secrets/schoolfollowup/firebase.prod.json app/env/firebase.prod.json
# no keys at hand? cp app/env/firebase.dev.json.example app/env/firebase.dev.json  (push off)
```

Before building, generate the service worker and `google-services.json` (re-run after switching dev/prod or
changing a key):

```bash
tools/prepare-firebase.sh dev    # web sw (dev key) + android/app/src/debug and src/profile
tools/prepare-firebase.sh prod   # web sw (prod key) + android/app/src/release
```

The script reads `app/env/firebase.<env>.json`, or the variables `FIREBASE_WEB_API_KEY` /
`FIREBASE_ANDROID_API_KEY` when set (CI). It never prints a key and never fails for a missing one (it writes an empty
key and says push is disabled). An Android build without the generated `google-services.json` stops with an error
telling you to run it. The web service worker is a single file: run `dev` before a local web run and `prod` before a
release web build.

Commands (from `app/`, after the script):

| What | Command |
| --- | --- |
| Run on Android (dev) | `flutter run --dart-define-from-file=env/firebase.dev.json --dart-define=API_BASE_URL=http://10.0.2.2:8080` |
| Run web on port 5173 (dev) | `flutter run -d chrome --web-port 5173 --dart-define-from-file=env/firebase.dev.json --dart-define=API_BASE_URL=http://localhost:8080` |
| Build APK release (prod) | `../tools/prepare-firebase.sh prod && flutter build apk --release --dart-define-from-file=env/firebase.prod.json` |
| Build web release (prod) | `../tools/prepare-firebase.sh prod && flutter build web --release --dart-define-from-file=env/firebase.prod.json` |

CI: `app.yml` needs no secrets. `release.yml` builds the web artifact with the GitHub secrets
`FIREBASE_WEB_API_KEY_PROD` and `FIREBASE_ANDROID_API_KEY_PROD`. Restrict each key in Google Cloud (web key:
HTTP referrers `https://hifz.verathic.com/*` for PROD, `http://localhost:5173/*` for DEV; Android key: package
`com.verathic.schoolfollowup` + signing SHA-1).

## Run

```bash
cd app && flutter pub get
```

| Platform | Command |
| --- | --- |
| Web | `flutter run -d chrome --web-port 5173 --dart-define=API_BASE_URL=http://localhost:8080` |
| macOS | `flutter run -d macos` |
| Android emulator | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080` |

`API_BASE_URL` defaults to `http://localhost:8080` in debug and profile builds (the emulator reaches the host through
`10.0.2.2`). Release builds default to `https://hifz.verathic.com`; a release **web** build uses the page's own origin
(the app and the API are served from the same host). `--dart-define=API_BASE_URL=…` always wins.
Android `--profile` builds allow no cleartext (only debug does), so pass `--dart-define=API_BASE_URL=https://…` to them.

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
- **Push**: registered by the app on Android and Web when the build has the Firebase key (see «Firebase keys» above);
  the backend's FCM sender switches on with `app.push.fcm.credentials-file`.
- **Links**: the web app uses path URLs (`usePathUrlStrategy`), so the backend's email links (`/invitations/…`,
  `/reset-password?token=`, `/verify-email?token=`) open directly. The web server must serve `index.html` for every path.

Failing loads are retried automatically only for connection errors, timeouts and 5xx (twice, within a second,
`lib/core/retry_policy.dart`); a 4xx shows its error at once with a retry button.

## Versions and releases

One version for everything, set by a git tag `vX.Y.Z` on `main` (minor and patch < 100):

```bash
git tag v1.2.3 origin/main && git push origin v1.2.3
```

The `release` workflow then publishes the API image `ghcr.io/mnaami/schoolfollowup-api:1.2.3`
(`/actuator/info` reports `build.version` 1.2.3) and the web build artifact `web-1.2.3` (its `version.json` says
1.2.3). Merges to `main` publish nothing deployable. To ship, run the **deploy** workflow (Actions → deploy → Run
workflow) with version `1.2.3` and approve it; rolling back is deploying an older version.

Android has no CI build: build it from the same tag with the same version. The build number (Android `versionCode`)
is `major*10000 + minor*100 + patch`, so 1.2.3 → 10203, always increasing:

```bash
git checkout v1.2.3
flutter build appbundle --release --build-name=1.2.3 --build-number=10203 --dart-define-from-file=env/firebase.prod.json
```

`version:` in `pubspec.yaml` is only the default for local builds.

## Release build

```bash
../tools/prepare-firebase.sh prod
flutter build web --release --dart-define-from-file=env/firebase.prod.json   # build/web, served at https://hifz.verathic.com (API under /api)
flutter build apk --release --dart-define-from-file=env/firebase.prod.json   # signed with the upload key; defaults to https://hifz.verathic.com
```

Signing: generate the upload keystore once, **outside the repo**, and keep a backup (losing it blocks updates):

```bash
mkdir -p ~/.android-keys
keytool -genkeypair -v -keystore ~/.android-keys/schoolfollowup-upload.jks -alias upload \
  -keyalg RSA -keysize 2048 -validity 10000
```

Then copy `android/key.properties.example` to `android/key.properties` (git-ignored) and fill in the passwords and the
keystore path. Never commit `key.properties` or any `.jks`. Without `key.properties` the release APK falls back to the
debug key (fine for CI, never to be published). Cleartext HTTP (localhost, `10.0.2.2`) is allowed in debug builds only
(`android/app/src/debug/res/xml/network_security_config.xml`).
Print the certificate fingerprints (needed for Android App Links and Google sign-in) with
`keytool -list -v -keystore ~/.android-keys/schoolfollowup-upload.jks -alias upload`.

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

## Brand assets

The logo SVGs live in `assets/brand/`. After changing one, run `tools/gen-brand-assets.sh`
(needs `rsvg-convert`: `brew install librsvg`). It renders `assets/brand/png/`, then runs
`flutter_launcher_icons` and `flutter_native_splash` to rewrite the Android icons and splash
and the web favicon/icons. Commit the results: a fresh checkout builds without the generator.
`web/index.html` carries its own inline splash, which `removeWebSplash()` removes after the first frame.
