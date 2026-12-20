# Milestone 6: Deployment on the VPS (with Grafana logs) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Run School Follow-up for the pilot on the user's VPS:
- the web app and API at `https://hifz.verathic.com`;
- real email (Brevo), Google sign-in and push (FCM) on Android and Web;
- logs and metrics in the existing Grafana.

**Architecture:**
- **Platform:** reuse the flowise multi-app platform (`/Users/mnaami/Data/apps/flowise-projects/flowise-api`, runbook "Adding an application" in `docs/DEPLOY.md`).
  - The backend becomes app `schoolfollowup` in the shared Compose project: one database and role on the shared Postgres, `mem_limit: 1536m`, management port `8082` on the WireGuard IP, and the Docker label `app: schoolfollowup`, so Promtail ships its logs to Loki.
- **Single origin:** Caddy serves the Flutter web build and reverse-proxies `/api/*` to the backend on one hostname. That means no CORS in production and a single certificate.
- **Images:** built in GitHub Actions and pushed to `ghcr.io/mnaami/schoolfollowup-api`. They are deployed with the platform's `deploy/release.sh deploy schoolfollowup <tag>`.

**Tech Stack:**
- Spring Boot 4.2.1 / Java 25: Micrometer Prometheus registry, Boot structured logging, Bucket4j.
- Flutter 3.35.7: `firebase_core`, `firebase_messaging`, `google_sign_in`.
- Platform: Caddy, Docker Compose, Promtail → Loki → Grafana, Prometheus (file_sd), Telegram alerts.
- Mail: Brevo SMTP. DNS: Cloudflare.

**Spec:** `docs/superpowers/specs/2026-12-18-school-followup-design.md` (§2 hosting, §8 security, §10 milestone 6). Debts carried in: memory notes for M1, M2, M4 and M5 (all listed under Tasks).

## Global Constraints

- **User decisions (2026-12-20):**
  - Host: VPS `169.58.74.238` (`host=prod-1`).
  - Domain: `hifz.verathic.com`, a Cloudflare A record, proxied, the same as `quranhub`.
  - Mail: Brevo SMTP.
  - Google Cloud OAuth and the Firebase project are created by the controller in the user's Chrome, with the user approving each terms or consent screen.
  - Server commands: the controller prepares them and runs each SSH/deploy step **only after the user says go for that step**.
- **The platform repo is another repository.** Changes there go on a branch `feat/schoolfollowup-app` in `flowise-projects/flowise-api`, follow its runbook exactly, and are never pushed or merged without the user's approval. School Follow-up code never depends on flowise code.
- **Never bind `0.0.0.0` on the VPS.** The management port is `${FLOWISE_TUNNEL_IP}:8082:8082`. UFW stays 22, 80 and 443.
- **Public actuator surface:** only `/actuator/health` and `/actuator/info`. Prometheus metrics are reachable only on the tunnel, behind basic auth.
- **No secrets in git.** This covers `.env` values, the Brevo SMTP key, the JWT secret, the Firebase service-account JSON and the Android upload keystore. They are referenced by environment variable or file path only.
- **No personal data in logs.** Student data is about minors. Logs carry IDs only, never names, notes, emails, tokens or request bodies.
- **Prod fail-fast:** with profile `prod`, startup fails when the JWT secret equals the dev default or is shorter than 32 bytes, or when `app.public-url` is blank or not `https://`.
- **Rules from earlier milestones still apply:**
  - Arabic-only, RTL UI, with every string in `app/lib/l10n/app_ar.arb`.
  - The contract chain: after any API change, run `UPDATE_OPENAPI=1 …OpenApiContractIT`, then `tools/gen-api-client.sh`, and commit both.
  - Conventional Commits with no AI attribution.
  - Branch `feat/m6-deployment`.

## Review Focus

1. **The phone loses its connection while signing in, or a web tab is duplicated.** The rotated refresh token is replayed within the grace window. That must issue tokens once more, not revoke every session. Owner: Task 3.
2. **Someone spams invitation, register or forgot-password emails.** After the limit they get 429 with `Retry-After`, and Brevo's daily quota is never exhausted by one attacker. Owner: Task 3.
3. **A parent opens an invitation link from Gmail on Android.** If the app is installed, the link opens the app on the accept screen; otherwise the web app shows the same screen. The link never shows a 404 or the backend address. Owner: Tasks 4 and 6.
4. **Two users take turns on one shared tablet.** User A's push token is removed on logout, so B never gets A's child's notifications. Owner: Task 5.
5. **A misconfigured production start**, such as the dev JWT secret, a blank or `http` public URL, or missing mail settings. The app refuses to start with a clear message instead of running insecurely. Owner: Task 1.

---

### Task 1: Backend — production profile, secure container, safe logs

**Files:**
- Create: `backend/src/main/resources/application-prod.yml`, `common/infra/ProductionGuard.java`.
- Modify:
  - `backend/Dockerfile`: run as non-root user `app` with uid 10001; JVM `-XX:MaxRAMPercentage=70`.
  - `docker-compose.yml`: pin `axllent/mailpit` to a version tag.
  - `common/infra/SmtpMailer.java`: the From address comes from `app.mail.from`.
  - Any log statement that prints personal data.
- Test: `common/infra/ProductionGuardTest.java`, `common/infra/LogHygieneTest.java`.

**Interfaces:**
- Produces:
  - The `prod` profile, configured by env: `APP_JWT_SECRET`, `APP_PUBLIC_URL`, `APP_MAIL_FROM`, `SPRING_MAIL_HOST`, `SPRING_MAIL_PORT` (587), `SPRING_MAIL_USERNAME`, `SPRING_MAIL_PASSWORD`, `APP_CORS_ALLOWED_ORIGINS` (empty by default in prod, since it's the same origin), `SPRING_DATASOURCE_*`, `FIREBASE_CREDENTIALS_FILE`, `APP_GOOGLE_CLIENT_IDS`.
  - In prod, mail uses STARTTLS with auth required.
  - Console logs are JSON (`logging.structured.format.console: ecs`), so Loki can parse fields.

- [ ] **Step 1: Failing tests.**
  - `ProductionGuardTest`: `devSecretRejectedInProd`, `shortSecretRejected`, `httpPublicUrlRejected`, `blankPublicUrlRejected`, `validProdConfigStarts`. Use an `ApplicationContextRunner` with profile `prod`.
  - `LogHygieneTest`: run register, invite, session save and notification creation with a captured logback appender. Assert that no log line contains the email, display name, student name or note text used in the test.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.** `ProductionGuard` is an `ApplicationListener<ApplicationEnvironmentPreparedEvent>` (or a `@Profile("prod")` bean that validates in `@PostConstruct`) that throws `IllegalStateException` with the reason.
  - Fix any log line that leaks.
  - Build the image locally and check that `docker run … id -u` prints `10001`.
- [ ] **Step 4:** `./gradlew test` passes.
- [ ] **Step 5: Commit** `feat(api): production profile, non-root image and safe logs`.

### Task 2: Backend — metrics on the management port

**Files:**
- Modify:
  - `backend/build.gradle.kts`: add `io.micrometer:micrometer-registry-prometheus` with no version (the BOM manages it).
  - `application-prod.yml`: `management.server.port: 8082`, `management.endpoints.web.exposure.include: health,info,prometheus`. (The `app` label comes from the Prometheus target; the app sets no metric tag — final review.)
  - The security config: permit `/actuator/health` and `/actuator/info`. Guard `/actuator/prometheus` with HTTP basic auth using `APP_METRICS_USER` / `APP_METRICS_PASSWORD`, the same scheme flowise uses (its MD12).
- Test: `common/api/ActuatorSecurityIT.java`.

**Interfaces:**
- Produces: `GET :8082/actuator/prometheus` returns 200 with basic auth, 401 without it. `/actuator/health` returns 200 with `"status":"UP"` without auth. Port 8080 serves no `/actuator/prometheus`.

- [ ] **Step 1: Failing tests:** `prometheusNeedsBasicAuth`, `healthIsPublic`, `metricsCarryAppTag` (the body contains `app="schoolfollowup"`), `noPrometheusOnMainPort`.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.** Boot's child management context inherits the main security chain, so add a matcher-scoped chain. This is the finding from flowise's spike.
- [ ] **Step 4:** `./gradlew test` passes.
- [ ] **Step 5: Commit** `feat(api): expose metrics on a separate authenticated port`.

### Task 3: Backend — rate limits and the refresh grace window

**Files:**
- Modify:
  - `backend/build.gradle.kts`: add `com.bucket4j:bucket4j_jdk17-core`.
  - New `common/api/RateLimitFilter.java`.
  - `auth/domain/AuthService.refresh`.
  - `RefreshToken` (add `replaced_at` and `replaced_by_id`), and changeset `013-refresh-grace.sql`.
- Test: `common/api/RateLimitIT.java`, `auth/api/RefreshGraceIT.java`.

**Interfaces:**
- Produces:
  - **Rate limits:** in-memory, keyed by client IP from `X-Forwarded-For`. Caddy overwrites that header, so it can be trusted.
    - `POST /auth/register`: 5 per hour per IP.
    - `POST /auth/password/forgot`: 5 per hour per IP and 3 per hour per email.
    - `POST /auth/email/verify/request` (the existing path): 5 per hour per user.
    - `POST …/invitations` and `POST …/students/{sid}/parents`: 30 per hour per user.
    - `POST /auth/login`: 10 per minute per IP.
    - Over the limit: **429** problem «Too many requests» with a `Retry-After` header in seconds.
  - **Grace window:** reusing a refresh token that was rotated **at most 60 s ago**, by the same user, returns the token pair that was issued at rotation, or a fresh pair that rotates the chain once more. It does **not** revoke the family. Reuse after 60 s keeps the M2 rule: revoke every session for the user.

- [ ] **Step 1: Failing tests:**
  - `registerSixthIn429WithRetryAfter`, `forgotLimitedPerEmail`, `loginLimitedPerIp`, `limitsArePerIp`.
  - `replayWithin60sIssuesTokensWithoutRevoking`, `replayAfter60sRevokesAll`, `graceDoesNotWorkForAnotherUser`, `parallelRefreshFromDuplicatedTabBothSucceed`.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.** Use the injected `Clock`. Then update the contract and client: the 429 problem schema is added to the affected operations.
- [ ] **Step 4:** `./gradlew test` passes. In the app, `flutter analyze` and `flutter test` stay green: the client sees 429 as a problem message, and the app shows it as `detail`.
- [ ] **Step 5: Commit** `feat(api): rate-limit email endpoints and tolerate replayed refreshes`.

### Task 4: App — production build, path URLs, owed M4 fixes

**Files:**
- Modify:
  - `app/lib/main.dart`: call `usePathUrlStrategy()`.
  - `core/config.dart`: release defaults to `API_BASE_URL=https://hifz.verathic.com`.
  - `android/app/src/main/res/xml/network_security_config.xml`: cleartext only on debug. Move the localhost/10.0.2.2 entries to `src/debug/res/xml/`.
  - `android/app/build.gradle.kts`: release signing from `android/key.properties`, which is git-ignored, with an example file committed.
  - `features/auth/presentation/offline_page.dart`: add «تسجيل الخروج» via `confirmLogout`.
  - `core/router.dart`: an offline cold start with `from=/` resumes the stored institution's classes (`iid == null ? '/institutions' : '/i/$iid/classes'`).
  - `app/README.md`: release build and signing.
- Test: `test/core/router_test.dart` (new cases), `test/features/auth/offline_page_test.dart`.

**Interfaces:**
- Produces:
  - Every route works as a real path (`/invitations/<token>`, `/reset-password?token=`, `/verify-email?token=`), which the backend's email links will use.
  - A release APK and the web build target `https://hifz.verathic.com`.

- [ ] **Step 1: Failing tests:**
  - `offlinePageOffersSignOut` (it signs out locally and lands on login);
  - `offlineColdStartResumesStoredInstitution`;
  - `invitationPathRouteResolves` (a path URL, no `#`).
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.** Generate the upload keystore **locally**, outside the repo, at `~/.android-keys/schoolfollowup-upload.jks`, and record its SHA-256 fingerprint for Task 6.
- [ ] **Step 4:** `flutter analyze` (0), `flutter test`, `flutter build web --release`, `flutter build apk --release`.
- [ ] **Step 5: Commit** `feat(app): production build, path URLs and offline sign-out`.

### Task 5: App — Google sign-in and push (FCM)

Blocked until Task 7 has produced the Firebase config and the OAuth client IDs.

**Files:**
- Add `firebase_core` and `firebase_messaging` (versions compatible with Dart 3.9).
- `app/lib/firebase_options.dart`: generated from the Firebase project. The web API key is public by design; no service-account data goes in it.
- `android/app/google-services.json` (git-ignored if the user prefers; the plan defaults to committed, as Firebase recommends).
- `web/firebase-messaging-sw.js`.
- New `core/push/push_registration.dart`.
- Modify `core/auth/confirm_logout.dart`, so that logout calls `POST /me/device-tokens/remove` first, and `google_button.dart`, which takes its client ID from `--dart-define=GOOGLE_CLIENT_ID`.
- Test: `test/core/push/push_registration_test.dart`.

**Interfaces:**
- Consumes: `PUT /me/device-tokens` and `POST /me/device-tokens/remove` (M5).
- Produces:
  - After sign-in, the app asks permission once (Android 13+ and Web), gets the token and registers it with `platform` `ANDROID` or `WEB`. macOS skips this.
  - When the token refreshes, it is re-registered.
  - Logout removes it, best effort, without blocking the logout.
  - Tapping a notification opens `/children/{studentId}`, taken from the `data` field.

- [ ] **Step 1: Failing tests:**
  - `registersTokenAfterSignIn`;
  - `reRegistersOnRefresh`;
  - `logoutRemovesTokenBeforeClearingSession`;
  - `notificationTapOpensChild`;
  - `macosSkipsPush`.

  Use a fake `PushMessagingPort` that wraps `FirebaseMessaging`.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4:** `flutter analyze`, `flutter test`, and both release builds.
- [ ] **Step 5: Commit** `feat(app): Google sign-in and push notifications`.

### Task 6: Email links, Android App Links, CI image

**Files:**
- Create:
  - `app/web/.well-known/assetlinks.json` (package `org.schoolfollowup.school_followup` plus the SHA-256 fingerprint from Task 4).
  - `.github/workflows/release.yml`: on push to `main` and on `v*` tags, build and push `ghcr.io/mnaami/schoolfollowup-api:sha-<7>` and `:latest`, and upload the web build (`app/build/web`) as an artifact `web-<sha>`.
- Modify:
  - `android/app/src/main/AndroidManifest.xml`: an `autoVerify` intent filter for `https://hifz.verathic.com` with path prefixes `/invitations/`, `/reset-password` and `/verify-email`.
  - The backend email builders (`InvitationEmails`, `ParentEmails`, `AccountEmails`): links are `{app.public-url}/invitations/{token}` and so on, where `public-url` is the **web app** origin. Add a test that the link has no `#` and no `:8080`.
- Test: backend `EmailLinksTest`; app `test/app_links_test.dart` (deep-link parsing → route).

- [ ] **Steps:**
  1. Failing tests.
  2. Run them: FAIL.
  3. Implement.
  4. Run them: green. Also check that `actionlint` (if available) or a dry run of the workflow is valid.
  5. Commit `feat: email links and app links for hifz.verathic.com; publish images`.

### Task 7: External accounts (controller, in the user's Chrome)

This task is not a subagent task. Each consent, terms or "create" screen is confirmed with the user in chat before clicking. Secrets go to `~/.secrets/schoolfollowup/` on the Mac (outside git) and later to the VPS `.env`. No password is ever typed by the controller.

- [ ] **Google Cloud:**
  - Create the project `school-followup`.
  - Set up the OAuth consent screen: External, app name «متابعة الحفظ», user support email = the user's, test users.
  - Create three OAuth clients:
    - **Web:** origin `https://hifz.verathic.com`, plus `http://localhost:5173` for dev.
    - **Android:** package `org.schoolfollowup.school_followup`, with the upload key's SHA-1.
    - **iOS/macOS:** skipped (out of scope).
  - Record the client IDs for `APP_GOOGLE_CLIENT_IDS` and `GOOGLE_CLIENT_ID`.
- [ ] **Firebase:**
  - Add Firebase to that project and create the Android app and the Web app.
  - Download `google-services.json`, the web config and the VAPID key (Cloud Messaging → Web Push certificates).
  - Download a service-account key for FCM into `~/.secrets/schoolfollowup/firebase-sa.json`. Confirm the download with the user first.
- [ ] **Brevo:** the user creates the account and signs in. The controller then:
  - adds the sending domain `verathic.com`, with sender `noreply@verathic.com`;
  - shows the DKIM, SPF and DMARC records;
  - creates an SMTP key, which the user copies into the VPS `.env`, never into chat.
- [ ] **Cloudflare (verathic.com):** add the A record `hifz → 169.58.74.238` (proxied) and the Brevo DNS records. Ask before each change.
- [ ] **Record** the non-secret IDs in `docs/deploy-schoolfollowup.md`.

### Task 8: Platform repo changes (branch in `flowise-projects/flowise-api`)

**Files (in that repo):**
- `compose.schoolfollowup.yaml`:
  - service `schoolfollowup`, image `ghcr.io/mnaami/schoolfollowup-api:${SCHOOLFOLLOWUP_IMAGE_TAG}`;
  - `labels: { app: schoolfollowup }`, `mem_limit: 1536m`;
  - environment from `.env` (Task 1 list), DB `jdbc:postgresql://postgres:5432/schoolfollowup` with role `schoolfollowup`;
  - the Firebase JSON mounted read-only at `/run/secrets/firebase-sa.json`;
  - `"${FLOWISE_TUNNEL_IP}:8082:8082"`;
  - healthcheck on `localhost:8082/actuator/health`.
- **Caddyfile:** a block `hifz.verathic.com` that:
  - routes `/api/*` and the health/info allowlist to `schoolfollowup:8080`/`8082`, with the same `proxy_headers` (`X-Forwarded-For` overwrite) as `app_site`;
  - otherwise uses `root * /srv/sites/schoolfollowup` with `try_files {path} /index.html` and `file_server`;
  - sets `Cache-Control: no-cache` on `index.html`, `flutter_service_worker.js` and `.well-known/*`.
- **`monitoring/prometheus/targets/apps/schoolfollowup.yml`:** `10.100.0.1:8082` (role api, basic auth from the monitoring `.env`) and the probe `https://hifz.verathic.com/actuator/health`, both labelled `host: prod-1, app: schoolfollowup`.
- **`docs/DEPLOY.md`:** a short "schoolfollowup" entry, plus the SQL for the role and database (per the runbook, non-superuser, cross-REVOKE).
- **`.env.example`:** `APPS="flowise schoolfollowup"`, `SCHOOLFOLLOWUP_IMAGE_TAG`, the env names. No values.

- [ ] Check every file against the runbook. Run `docker compose -f compose.prod.yaml -f compose.schoolfollowup.yaml config` locally, which must be valid, and `caddy validate` in a container. Commit on `feat/schoolfollowup-app`; **do not push** without the user's OK.

### Task 9: Go-live (controller, each server step approved by the user)

> **Superseded detail:** `/opt/flowise` is not a git checkout. The authoritative go-live steps are the copy-files runbook in the platform repo's `docs/DEPLOY.md` (schoolfollowup section, branch `feat/schoolfollowup-app`); the list below is the outline.

Prepared as a numbered checklist in `docs/deploy-schoolfollowup.md`. The controller runs a step only after the user's "go" for that step.

1. Push the platform branch, after the user approves, and pull it on the VPS.
2. Create the role and database on the shared Postgres, using the runbook SQL.
3. Fill `/opt/flowise/.env`, which the user does for the secrets.
4. Copy the Firebase JSON to the VPS with `chmod 600`.
5. Deploy the image with `deploy/release.sh deploy schoolfollowup sha-xxxxxxx`.
6. Copy the web build with `rsync` to `/opt/flowise/sites/schoolfollowup`.
7. Restart Caddy (the admin API is off).
8. Drop the monitoring target file on mon-1.
9. **Verify:**
   - `https://hifz.verathic.com` loads, and `/api/v1/quran/WARSH/structure` returns 200.
   - `/actuator/prometheus` is not public.
   - The target is up in Prometheus.
   - `{app="schoolfollowup"}` shows JSON logs in Grafana with no personal data.
   - The flowise alerts are untouched.
   - The app's role is denied on the flowise database.
10. **Production smoke test**, with a real phone using the release APK:
    - register;
    - email verification arrives through Brevo, and the link opens the app;
    - create an institution and record a session;
    - parent invite → accept → notification arrives as a **push** on Android;
    - unlink.
11. Record the results in `docs/m6-smoke.md`. The nightly backup produces `schoolfollowup-YYYY-MM-DD.sql.gz`; check it the next morning.

---

## Open questions (none block starting Tasks 1–4)

1. **Brevo account:** you create it and sign in during Task 7. OK?
2. **`google-services.json` and `firebase_options.dart`:** commit them, which is normal since they are not secret, or keep them out of git? I default to committing them.
3. **Release APK distribution for the pilot:** sideloaded APK (default), or a Google Play internal track (a Play developer account, $25)?
4. **RAM slot:** School Follow-up takes the second app slot planned for `inventoryhub`. OK?
