# Milestone 4: Flutter MVP Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** An Arabic, right-to-left Flutter app for Android, macOS and Web. It lets a teacher sign in, pick an institution, manage classes and students, record a class session in a few taps (also with flaky Wi-Fi), and see each student's progress and the class overview. **The pilot features are complete after this milestone.**

**Architecture:**
- Two short backend tasks first: what the app needs from the API.
- Then a Flutter app in `/app` with feature folders (`lib/features/<feature>/{data,domain,presentation}`) and `lib/core` (API client, auth, router, theme, l10n, outbox).
- The API client is generated from the backend's committed `openapi.json` into `app/packages/api_client`.
- Session saves go through a local outbox (sembast) and are retried with backoff.
- Ranges are labelled by a Dart mirror of the backend formatter, checked against the shared fixture.

**Tech Stack:**
- Flutter 3.35.x / Dart 3.9 (installed locally): `flutter_riverpod` + `riverpod_annotation`/`riverpod_generator`, `go_router`, `dio`, `flutter_localizations` + `intl` (gen-l10n), `sembast` + `sembast_web`, `flutter_secure_storage`, `google_sign_in`.
- Generated client: `openapi-generator` dart-dio via the pinned Docker image `openapitools/openapi-generator-cli:v7.10.0`.
- Backend: Spring Boot 4.2.1.

**Spec:** `docs/superpowers/specs/2026-12-18-school-followup-design.md` (sections 2, 5.5, 6, 7, 8, 9, 10, 11).

## Global Constraints

- **Language and direction:** the UI is Arabic only (`ar`), right-to-left throughout, and every user-visible string lives in `app/lib/l10n/app_ar.arb`. No hard-coded Arabic in widgets, except surah names and labels that come from the API or the range formatter.
- **Fonts:**
  - IBM Plex Sans Arabic for the UI.
  - Amiri Quran for surah names and Quranic text.
  - Both are bundled as assets with their OFL licence files, under `app/assets/fonts/`.
  - No runtime font downloads (no `google_fonts`). Student data and usage stay off third-party servers.
- **Platforms:** Android, macOS and Web (`flutter create --platforms=android,macos,web`). iOS is out of scope.
- **Backend base URL:** comes from `--dart-define=API_BASE_URL=…`, defaulting to `http://localhost:8080`. The Android emulator uses `http://10.0.2.2:8080`.
- **State and navigation:** Riverpod with codegen (`@riverpod`), and go_router with redirects:
  - not signed in → `/login`;
  - signed in with no institution chosen → `/institutions`.
- **Auth tokens:**
  - The access token is held in memory.
  - The refresh token goes in `flutter_secure_storage` on Android and macOS, and in `sessionStorage` on Web (cleared when the tab closes).
  - **Refreshes are single-flight**: one at a time. A refresh token replayed after rotation signs the user out everywhere (Milestone 2 rule).
- **Outbox storage:** sembast on every platform, file-backed on Android and macOS and IndexedDB-backed on Web (`sembast_web`). The spec suggested drift on mobile and left the library to the builder. One pure-Dart store avoids drift's Web/WASM setup and keeps a single code path. Cost if wrong: swap the `OutboxStore` implementation.
- **Outbox:**
  - A session save is written locally first, then sent as `PUT /api/v1/institutions/{iid}/sessions/{id}` with the client-generated UUID v7.
  - Retries use exponential backoff: 2 s, 4 s, 8 s … capped at 5 min, and immediately when connectivity returns or the app resumes.
  - **410 Gone** (the session was deleted) and other 4xx answers (except 401) drop the item and keep it in a "failed" list shown to the user. Network errors and 5xx keep retrying. 401 refreshes once and retries.
- **Range labels:** produced by the Dart `RangeFormatter`, which must pass every row of `fixtures/range-format.json` (the same file the backend tests use).
- **Tap targets:** at least 48×48 dp. Rating chips use the rating level's `color` from the API. Calm, readable theme, my call: Material 3 with seed colour `#2E7D32`.
- **Tests:**
  - widget tests for the session recording screen (one-tap rating, attendance cycling, outbox badge), student progress, and RTL rendering;
  - unit tests for the formatter (the fixture) and the outbox engine;
  - `flutter analyze` with zero issues.
  - The API is faked through the generated client's `Dio` with an interceptor-based fake, so tests need no backend.
- **Git:** branches `feat/…`, no AI attribution, small Conventional Commits.
- **Out of scope:**
  - parent screens and notifications (Milestone 5);
  - deployment, real Google client IDs and the Firebase project (Milestone 6);
  - iOS.

## Review Focus

1. **Wi-Fi drops mid-save.** The teacher taps حفظ, the request times out, and the app is closed and reopened. The session is still in the outbox, the badge shows 1, and once the network returns it is sent exactly once (the server PUT is idempotent). Owner: Task 9.
2. **Two refreshes at once.** Several requests get 401 at the same moment after the 15-minute expiry. Exactly one `/auth/refresh` call is made, and all the requests retry with the new token. Owner: Task 4.
3. **RTL layout.** Rows read right-to-left. Mixed Arabic and Western digits (`الحزب 59، الثمن 3–8`) render in logical order, and icons such as back arrows are mirrored. Owner: Tasks 3 and 10 (a golden or semantics test).
4. **A Hafs student in a Warsh class.** The recording screen labels that student's range in Hafs numbering, and the range picker's steppers move by rub', not thumn. Owner: Tasks 7 and 10.
5. **A session deleted on the server while still queued.** The outbox gets 410, removes the item from the pending queue, and shows it under "failed" with an explanation. It is not re-created. Owner: Tasks 1 and 9.

---

### Task 1: Backend — tombstones, structure version, CORS

**Files:**
- Create: `backend/src/main/resources/db/changelog/changes/009-session-tombstones.sql`, with table `deleted_session (id uuid primary key, institution_id uuid not null references institution(id), deleted_at timestamptz not null)`. Append it to the master changelog and update `LiquibaseChangelogIT`.
- Modify: `sessions/domain/SessionService` (`delete` records a tombstone; `save` of a tombstoned ID → `GoneException`); `common/api/GoneException.java` (new) plus a handler → **410** problem "Session was deleted".
- Modify: `quran/api/QuranController` → add `dataVersion` to `QuranStructureDto`. It is the hex SHA-256 of the riwaya's CSV bytes, computed once at startup in `QuranReference`, and the same value is sent as a strong `ETag`. `If-None-Match` with the same value → 304.
- Create: `common/infra/CorsConfig.java`. `app.cors.allowed-origins` is a list. The default in `application.yml` is `http://localhost:*`, via `allowedOriginPatterns`, for Flutter web in development. Methods are GET, POST, PUT, DELETE and OPTIONS; the `Authorization` and `Content-Type` headers are allowed; credentials are not.
- Test: `sessions/api/SessionTombstoneIT.java`, `quran/api/QuranControllerIT` (new cases), `common/api/CorsIT.java`

**Interfaces:**
- Produces:
  - `PUT /sessions/{id}` on a deleted ID → 410.
  - `DELETE` of an already-deleted ID → 404 (unchanged).
  - The structure endpoint returns `dataVersion`, with ETag and 304 support.

- [ ] **Step 1: Failing tests.**
  - `SessionTombstoneIT.putAfterDeleteIs410`, and the tombstone is scoped: the same UUID in another institution → 404 as before.
  - `QuranControllerIT.dataVersionAndEtag`: the header equals the body's `dataVersion`, and a second request with `If-None-Match` → 304 with an empty body.
  - `CorsIT.preflightFromLocalhostAllowed`: `OPTIONS` with `Origin: http://localhost:5173` → `Access-Control-Allow-Origin` echoed.
  - `CorsIT.otherOriginRejected`.
- [ ] **Step 2: Run** `./gradlew test --tests '*SessionTombstoneIT' --tests '*QuranControllerIT' --tests '*CorsIT'`. Expected: FAIL.
- [ ] **Step 3: Implement.** CORS must sit in front of Spring Security (`http.cors(...)`), so preflight requests aren't answered 401.
- [ ] **Step 4: Run** `./gradlew test`. Expected: all green.
- [ ] **Step 5: Commit** `feat(api): add session tombstones, structure versioning and CORS for the app`.

### Task 2: Backend — API polish for the client, and OpenAPI export

**Files:**
- Modify: `common/api/ApiExceptionHandler` (or a `ResponseEntityExceptionHandler` override). Bean-validation 400s get the same shape as the others: `detail` is "Invalid request", plus an `errors` property mapping each field to its message.
- Modify: `progress/api/ProgressDtos` and the class-progress DTOs: `percent` and `targetPercent` are computed from `RangeSet.weight` snapped with `Math.round(x * 1e9) / 1e9` before rounding to 4 decimals, so 9/480 → 0.0188.
- Modify: `sessions/domain/RatingScaleService.archive`: archiving the last non-archived level → 400 "At least one rating level must stay active".
- Modify: `fixtures/range-format.json`. Add rows:
  - a multi-juz range (`الجزء 1–30`);
  - JUZ-unit fall-through to a hizb and to a thumn;
  - mid-surah to surah end;
  - the first and last ayah of the Quran;
  - a single-ayah span at the end of a surah;
  - a Hafs hizb range.

  Fix the Al-Mulk note to 31 ayahs.
- Create: `backend/src/test/java/org/schoolfollowup/OpenApiContractIT.java`.
  - It fetches `/v3/api-docs` (pretty-printed, keys sorted) and compares it with the committed `app/openapi.json`.
  - With env `UPDATE_OPENAPI=1`, it writes the file instead.
  - Without it, a difference fails with a message saying to run `UPDATE_OPENAPI=1 ./gradlew test --tests '*OpenApiContractIT'`.
- Create: `app/openapi.json` (generated by that command).
- Modify: the controllers' OpenAPI annotations where response types show as untyped `object`. Every endpoint the app uses needs a named schema: use `@Schema` names or response records, never `Map`.
- Test: `common/api/ValidationErrorsIT.java`, additions in `ProgressIT`, `RatingScaleIT` and `RangeFormatterTest` (the new rows must pass the backend formatter; if one fails, the formatter is wrong — fix it).

- [ ] **Step 1: Failing tests.**
  - `ValidationErrorsIT.registerFieldErrors`: `/auth/register` with a short password → 400 with `errors.password` present.
  - `ProgressIT.percentSnapsToExactFraction`: 9 thumns → 0.0188.
  - `RatingScaleIT.cannotArchiveLastActiveLevel`.
  - The new fixture rows.
  - `OpenApiContractIT.matchesCommittedSpec`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement**, then run `UPDATE_OPENAPI=1 ./gradlew test --tests '*OpenApiContractIT'` to write `app/openapi.json`. Open it and check:
  - every app endpoint has a named request and response schema;
  - every operation has a stable `operationId`, set explicitly with `@Operation(operationId = "…")` in lowerCamelCase.
- [ ] **Step 4: Run** `./gradlew test`. Expected: green.
- [ ] **Step 5: Commit** `feat(api): uniform validation errors, exact percents and a committed OpenAPI contract`.

### Task 3: App scaffold, theme, fonts, l10n, generated client

**Files:**
- Create: `app/` via `flutter create --org org.schoolfollowup --project-name school_followup --platforms=android,macos,web app`.
- Create:
  - `app/assets/fonts/{IBMPlexSansArabic-Regular.ttf, IBMPlexSansArabic-SemiBold.ttf, AmiriQuran-Regular.ttf, OFL-IBMPlexSansArabic.txt, OFL-AmiriQuran.txt}`. Download them from the official upstream repositories, `github.com/IBM/plex` and `github.com/aliftype/amiri` (release assets), and record the URLs and SHA-256 in `app/assets/fonts/SOURCES.md`.
  - `app/l10n.yaml`, `app/lib/l10n/app_ar.arb`.
  - `app/lib/main.dart`, `app/lib/app.dart`, `app/lib/core/theme.dart`.
- Create: `tools/gen-api-client.sh`. It runs:

  ```bash
  docker run --rm -v "$PWD":/local openapitools/openapi-generator-cli:v7.10.0 generate -i /local/app/openapi.json -g dart-dio -o /local/app/packages/api_client --additional-properties=pubName=api_client,nullableFields=true
  ```

  Then it runs `dart run build_runner build -d` inside `app/packages/api_client`. The generated package is committed.
- Create: `.github/workflows/app.yml`. On PRs touching `app/**` or `fixtures/**`: `flutter pub get`, `dart run build_runner build -d` for the app, `flutter analyze`, `flutter test`. Pin Flutter to `3.35.7` with `subosito/flutter-action`.
- Test: `app/test/app_rtl_test.dart`

**Interfaces:**
- Produces:
  - `SchoolFollowupApp`, a `ConsumerWidget` with `MaterialApp.router`: `locale: Locale('ar')`, `supportedLocales: [Locale('ar')]`, the localization delegates, and the theme from `buildTheme()`.
  - `AppLocalizations` via gen-l10n.
  - The `api_client` package depended on as `path: packages/api_client`.
  - `pubspec.yaml` has the Tech Stack packages, with versions resolved by `flutter pub add` and committed.

- [ ] **Step 1: Write `app_rtl_test.dart`.** Pump `SchoolFollowupApp` with an overridden router that shows one test page. Assert:
  - `Directionality.of(context) == TextDirection.rtl`;
  - the page title equals `AppLocalizations.appTitle`, which is `متابعة الحفظ`;
  - the default text style's `fontFamily` is `IBMPlexSansArabic`.
- [ ] **Step 2: Run** `cd app && flutter test`. Expected: FAIL.
- [ ] **Step 3: Implement.** Create the project, add the fonts, write the ARB with the initial strings, generate the client with the script, and write the theme. The macOS entitlements need `com.apple.security.network.client` so the app can reach the API.
- [ ] **Step 4: Run** `flutter analyze` (0 issues) and `flutter test` (pass). Then `flutter build web` and `flutter build macos --debug`; both must build.
- [ ] **Step 5: Commit** `feat(app): scaffold the Arabic RTL Flutter app with fonts, l10n and the generated API client`.

### Task 4: Core — config, auth session, single-flight refresh, router

**Files:**
- Create:
  - `app/lib/core/config.dart` (`apiBaseUrl` from `String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8080')`);
  - `app/lib/core/auth/{token_store.dart, token_store_io.dart, token_store_web.dart, auth_controller.dart, auth_interceptor.dart}` (conditional import for web);
  - `app/lib/core/api.dart` (one `Dio` and one `ApiClient` provider);
  - `app/lib/core/router.dart`.
- Test: `app/test/core/auth_interceptor_test.dart`, `app/test/core/router_test.dart`

**Interfaces:**
- Produces:
  - `AuthState` (sealed): `SignedOut` | `SignedIn(me)`.
  - `authControllerProvider` with `login(email, password)`, `register(...)`, `google(idToken)`, `logout()` and `restore()`. `restore` runs on start: it reads the stored refresh token → `/auth/refresh` → `/me`.
  - `AuthInterceptor`:
    - attaches `Authorization: Bearer`;
    - on 401 (except for `/auth/*` calls) it awaits a **single shared** `Future` for the refresh, then retries the request once;
    - if the refresh fails → `logout()`.
  - `currentInstitutionProvider` holds the chosen institution ID, persisted in `shared_preferences`.
  - `routerProvider` with routes:
    - `/login`, `/register`, `/forgot`, `/reset-password?token=`, `/verify-email?token=`, `/invitations/:token`, `/institutions`;
    - `/i/:iid/classes`, `/i/:iid/classes/:cid`, `/i/:iid/classes/:cid/record`, `/i/:iid/classes/:cid/overview`;
    - `/i/:iid/students/:sid`, `/i/:iid/members`, `/i/:iid/settings`.
  - Redirects:
    - signed out and the route isn't public → `/login?from=…`;
    - signed in on `/login` → `/institutions`;
    - the public routes are `/login`, `/register`, `/forgot`, `/reset-password`, `/invitations/:token` (preview);
    - `/verify-email` needs sign-in (backend rule).

- [ ] **Step 1: Failing tests.**
  - `auth_interceptor_test.concurrentUnauthorizedTriggersOneRefresh`: three requests get 401 at once from a fake adapter → exactly 1 refresh call, and all three retried with the new token.
  - `.refreshFailureLogsOut`.
  - `.authEndpointsNotRetried`.
  - `router_test.signedOutRedirectsToLogin`.
  - `.signedInWithoutInstitutionGoesToInstitutions`.
  - `.verifyEmailRequiresSignIn`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** `flutter analyze` and `flutter test` → pass.
- [ ] **Step 5: Commit** `feat(app): add auth session with single-flight refresh and guarded routes`.

### Task 5: Auth screens

**Files:**
- Create: `app/lib/features/auth/presentation/{login_page.dart, register_page.dart, forgot_password_page.dart, reset_password_page.dart, verify_email_page.dart, accept_invitation_page.dart}`, plus their strings in `app_ar.arb`.
- Test: `app/test/features/auth/login_page_test.dart`, `accept_invitation_page_test.dart`

**Interfaces:**
- **Login and register:**
  - email and password fields; on submit, call `authController`;
  - field errors come from the 400 `errors` map (Task 2);
  - 401 shows `بيانات الدخول غير صحيحة`.
- **Google:** the button shows only when `--dart-define=GOOGLE_CLIENT_ID` is set. It uses `google_sign_in` to get an ID token and calls `/auth/google`.
- **Forgot password:** always shows the same confirmation.
- **Reset password:** reads `token` from the query and posts the new password.
- **Verify email:** posts the token once signed in, then shows the result.
- **Accept invitation:**
  - previews the invitation (institution name and role) without being signed in;
  - shows a button to sign in or register, then accept;
  - on 403, explains the email mismatch;
  - on 404, shows `الدعوة غير صالحة أو منتهية`.

- [ ] **Step 1: Failing widget tests** (fake API):
  - `loginShowsFieldErrors`;
  - `loginSuccessNavigatesToInstitutions`;
  - `wrongPasswordShowsMessage`;
  - `invitationPreviewShowsInstitutionAndRole`;
  - `acceptAfterSignInJoinsAndOpensInstitution`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → pass, analyze clean.
- [ ] **Step 5: Commit** `feat(app): add sign-in, registration, password reset, email verification and invitation screens`.

### Task 6: Institutions, members and settings

**Files:**
- Create: `app/lib/features/institutions/{data/institutions_repository.dart, presentation/institutions_page.dart, presentation/create_institution_page.dart, presentation/settings_page.dart, presentation/members_page.dart}`.
- Test: `app/test/features/institutions/institutions_page_test.dart`, `members_page_test.dart`

**Interfaces:**
- **Institutions page:**
  - lists `GET /institutions` (name and role chips);
  - tapping one sets `currentInstitutionProvider` and opens `/i/:iid/classes`;
  - a "create" action opens the form: name, kind, city, default riwaya, revision interval.
- **Settings (admin only):** `PUT /institutions/{iid}`, showing the backend's 400 messages, for example the riwaya lock.
- **Members (admin):**
  - the member list with role and status toggles (`PUT members/{id}`);
  - the pending invitations list with revoke;
  - an invite form (email and role).
- Admin-only actions are hidden for non-admins, using the roles from `GET /institutions`.

- [ ] **Step 1: Failing tests:**
  - `listsInstitutionsWithRoles`;
  - `selectingOpensClasses`;
  - `teacherDoesNotSeeAdminActions`;
  - `inviteSendsAndListsPending`;
  - `lastAdminErrorShown` (the backend's 400 message is displayed).
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → pass.
- [ ] **Step 5: Commit** `feat(app): add institution switcher, settings and member management`.

### Task 7: Quran structure cache, range formatter and range picker

**Files:**
- Create:
  - `app/lib/core/quran/{quran_structure.dart, quran_repository.dart, range_formatter.dart}`;
  - `app/lib/core/quran/range_picker.dart` (bottom sheet).
- Test: `app/test/core/quran/range_formatter_test.dart` (fixture), `quran_structure_test.dart`, `range_picker_test.dart`

**Interfaces:**
- **`QuranStructure`:** a Dart mirror of the backend with `ayahCount`, `surahs`, `divisions(kind)`, `divisionContaining(kind, idx)`, `refOf(idx)` and `indexOf(s, a)`. It is built from `GET /quran/{riwaya}/structure`.
- **`QuranRepository.structure(riwaya)`:**
  - caches the JSON on the device (sembast store `quran`), with `dataVersion`;
  - on start, revalidates with `If-None-Match` and replaces the cache on a 200;
  - works offline from the cache.
- **`RangeFormatter.format(structure, unit, from, to)`:** the same algorithm as the backend's `RangeFormatter`, ported rule for rule.
- **Range picker:**
  - opens on a given range and unit;
  - the − and + steppers shrink or extend by one unit of the student's tracking unit (SMALL = thumn or rub' by riwaya; SURAH; HIZB; JUZ), at both the start and the end;
  - a "custom" tab offers surah and ayah pickers;
  - it shows the live label and returns `(from, to)`;
  - it never allows out-of-range values.

- [ ] **Step 1: Failing tests.**
  - `range_formatter_test` loads `../fixtures/range-format.json`, relative to `app/`, and asserts every row. The structures come from fixtures of the API JSON: `app/test/fixtures/{warsh,hafs}-structure.json`, captured once from the backend with `curl` and committed.
  - `quran_structure_test.divisionContainingBoundaries`.
  - `range_picker_test.stepperExtendsByThumnForWarsh`.
  - `.stepperExtendsByRubForHafs`.
  - `.cannotExtendPastLastAyah`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → pass.
- [ ] **Step 5: Commit** `feat(app): mirror the Quran structure and range formatter and add the range picker`.

### Task 8: Classes and students management

**Files:**
- Create: `app/lib/features/roster/{data/roster_repository.dart, presentation/classes_page.dart, presentation/class_page.dart, presentation/student_form_page.dart, presentation/move_class_sheet.dart, presentation/baseline_sheet.dart}`.
- Test: `app/test/features/roster/classes_page_test.dart`, `student_form_test.dart`

**Interfaces:**
- **Classes page:**
  - classes with their student count;
  - admins can create, rename and archive a class and assign teachers (a multi-select of TEACHER members);
  - each class row has two actions: "تسجيل حصة" (record) and "نظرة عامة" (overview).
- **Class page:** the student list (the class's students) and an "add student" action.
- **Student form:** first and last name, gender, birth date, riwaya (empty = the institution default), direction, tracking unit, target range (via the range picker from Task 7, optional).
- **Student actions:** move class (class picker plus date, never in the future) and deactivate.
- **Baseline sheet:** a list of ranges, each added with the range picker, then `POST baseline`.

- [ ] **Step 1: Failing tests:**
  - `classListShowsCounts`;
  - `archiveWithStudentsShowsServerMessage`;
  - `studentFormValidatesRequired`;
  - `riwayaLockedMessageShown`;
  - `moveClassRejectsFutureDate`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → pass.
- [ ] **Step 5: Commit** `feat(app): add class and student management`.

### Task 9: Outbox and sync engine

**Files:**
- Create: `app/lib/core/outbox/{outbox_store.dart (sembast), outbox_item.dart, sync_engine.dart, outbox_providers.dart, outbox_badge.dart}`.
- Test: `app/test/core/outbox/sync_engine_test.dart`, `outbox_badge_test.dart`

**Interfaces:**
- **`OutboxItem`:** `{sessionId, institutionId, body (JSON), status: pending|sending|failed, attempts, nextAttemptAt, lastError, updatedAt}`, keyed by `sessionId`.
- **`OutboxStore.put(item)`:** replaces any pending item for the same session, so the last edit wins.
- **`SyncEngine`:**
  - `enqueue(iid, sessionId, body)`;
  - `run()` drains the due items one at a time;
  - backoff `min(2^attempts × 2 s, 5 min)`;
  - triggers: app start, app resume (`AppLifecycleListener`), connectivity regained (`connectivity_plus`), a periodic 30 s timer while items are pending, and immediately after enqueue;
  - result handling: 200 → remove; 410 or other 4xx → failed (keep the server message); 5xx or network → back off; 401 is handled by the interceptor (Task 4).
- **`pendingCountProvider`** and **`failedItemsProvider`**.
- **`OutboxBadge`:** shows the pending count in the app bar. Tapping it opens a sheet listing pending and failed sessions; failed ones can be discarded or retried.

- [ ] **Step 1: Failing tests** (in-memory sembast and a fake API with a fake clock):
  - `enqueueThenSuccessRemoves`;
  - `networkErrorBacksOffAndRetries`: delays 2, 4, 8 s;
  - `lastEditWinsForSameSession`;
  - `goneMovesToFailedAndIsNotRetried`;
  - `serverValidationErrorMovesToFailedWithMessage`;
  - `survivesRestart`: reopen the store and the item is still pending;
  - `outbox_badge_test.showsPendingCount`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → pass.
- [ ] **Step 5: Commit** `feat(app): add the session outbox with backoff and a pending badge`.

### Task 10: Session recording screen

**Files:**
- Create: `app/lib/features/recording/{data/recording_repository.dart, domain/recording_draft.dart, presentation/record_session_page.dart, presentation/student_row.dart, presentation/rating_chips.dart}`.
- Test: `app/test/features/recording/record_session_page_test.dart`

**Interfaces:**
- **Opening the page.** `GET session-template?subject=&date=`. The subject defaults to the built-in QURAN subject, and the date to today. If `existingSessionIds` is not empty, offer to open the latest one: `GET sessions/{id}` gives the draft.
- **Draft.** One per session ID (a new UUID v7 for a new session). Every student starts PRESENT.
  - A NEW entry is pre-filled from `suggestedNew`, with no rating yet.
  - The REVISION row is pre-filled from `suggestedRevision`. It is collapsed until the teacher taps `+ مراجعة`.
- **Rows:**
  - The attendance chip cycles حاضر → غائب → متأخر → معذور. Absent and excused collapse the row and drop its entries.
  - The range label opens the range picker (Task 7).
  - The rating chips come from the active rating scale (`GET rating-scale`), using the level colours. **One tap sets the rating.**
  - A note field holds teacher and private notes.
  - Entries with no rating are not sent, so an unrated NEW is simply not recorded.
- **Saving.** "حفظ" builds the PUT body (entry IDs are UUID v7, generated when an entry is first created and stable across edits), enqueues it in the outbox (Task 9), shows a snackbar `تم الحفظ — سيُرسل تلقائيًا`, and stays on the page for further edits. Each save enqueues again, and the last edit wins.
- **Subjects.** A GENERAL subject hides the Quran rows (attendance and notes only).
- **Mixed riwayat.** Each student's labels and picker use their own riwaya's structure.

- [ ] **Step 1: Failing widget tests** (fake API and in-memory outbox):
  - `prefillsSuggestedNewPerStudent`;
  - `oneTapRatingRecordsEntry`: tap ممتاز, then حفظ → the outbox body has a NEW entry with that `ratingLevelId` and the suggested range;
  - `attendanceCyclesAndAbsentCollapses`;
  - `unratedEntriesNotSent`;
  - `addRevisionUsesSuggestion`;
  - `hafsStudentLabelledInRub`;
  - `reopenExistingSessionLoadsIt`;
  - `badgeShowsPendingAfterSave`;
  - `rtlRowOrder`: the student name sits at the start (the right edge) of the row.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → pass.
- [ ] **Step 5: Commit** `feat(app): add the one-tap session recording screen`.

### Task 11: Student progress and class overview

**Files:**
- Create: `app/lib/features/progress/{data/progress_repository.dart, presentation/student_progress_page.dart, presentation/hizb_map.dart, presentation/history_timeline.dart, presentation/class_overview_page.dart}`.
- Test: `app/test/features/progress/student_progress_page_test.dart`, `class_overview_page_test.dart`

**Interfaces:**
- **Student progress** (`GET progress` and `history`):
  - a header with the name and riwaya badge;
  - `percent` and `targetPercent` bars, shown as `nn.n٪` with one decimal and the `٪` sign;
  - "وصل إلى" with `reached.label`;
  - "التالي" with `nextNew.label`;
  - the **hizb map**: a 60-cell grid with hizb 1 at the start, coloured memorized (fraction = 1), partial (0 < fraction < 1), not memorized, and needs revision (an orange outline). Tapping a cell shows the hizb number and its fraction;
  - the revision list (label, since, weak marker);
  - the history timeline: entries and attendance, newest first.
- **Class overview** (`GET overview`): one row per student with name, riwaya badge, percent, reached label, last result (rating label with its colour), and attendance or absence streak. Tapping a row opens the student's progress.

- [ ] **Step 1: Failing tests:**
  - `showsPercentWithOneDecimal`: 0.0188 → `1.9٪`;
  - `hizbMapHas60CellsColouredByStatus`;
  - `revisionListWeakFirst`;
  - `overviewRowsNavigateToStudent`;
  - `streaksShown`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → pass.
- [ ] **Step 5: Commit** `feat(app): add student progress with hizb map and the class overview`.

### Task 12: End-to-end run and docs

**Files:**
- Create: `app/README.md` covering:
  - running on Web, macOS and the Android emulator against `docker compose up`;
  - the `API_BASE_URL` and `GOOGLE_CLIENT_ID` dart-defines;
  - regenerating the client (`tools/gen-api-client.sh` after `UPDATE_OPENAPI=1 …`).
- Modify: the root `README.md` layout section (add `app/` and `fixtures/`).
- Test: a manual smoke, recorded in `docs/m4-smoke.md`:
  1. `docker compose up -d --build`, then `flutter run -d chrome --web-port 5173`.
  2. Register.
  3. Create an institution, a class and two students, one of them Hafs.
  4. Record a session with one tap per student.
  5. Stop the backend container mid-save. The badge shows 1. Start the container again and the badge clears.
  6. Open progress and the overview.
  7. Note what was seen.
- Test: `flutter build apk --debug` and `flutter build macos --debug` succeed.

- [ ] **Step 1:** Do the smoke run and write `docs/m4-smoke.md`, with a screenshot of the recording screen at `docs/m4-recording.png`.
- [ ] **Step 2:** Fix anything it reveals: each fix is its own `fix(app): …` commit, with a test when it is logic.
- [ ] **Step 3:** Write the READMEs.
- [ ] **Step 4: Run** `flutter analyze`, `flutter test` and `./gradlew test` → all green.
- [ ] **Step 5: Commit** `docs(app): document running the app and the Milestone 4 smoke test`.
