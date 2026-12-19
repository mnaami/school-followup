# School Follow-up — Design

Status: reviewed, awaiting approval · Date: 2026-12-18

## 1. Intent

Quran teachers in Algerian mosques and Quranic schools teach several classes (أقسام). They need precise, per-student follow-up of Quran memorization, recorded quickly while standing in front of the class. Parents need a read-only view of their child's progress. Today this lives in paper notebooks.

First users: a pilot with one or a few known mosques and teachers on a single server. The design must still support many independent institutions and later public sign-up.

### Goals
- Recording a Quran session for a whole class takes a few taps per student.
- Accurate per-student Quran state: what is memorized, where the student has reached, what needs revision, and progress %. This works for Warsh (the default) and for Hafs.
- Two usage modes on one model: an independent teacher, and an institution with admins and several teachers.
- Strict per-institution data isolation.
- Parents see only their own children, read-only, and are notified after sessions and absences.

### Non-goals (for now)
- Student logins.
- Ayah-level mistake markers (the model leaves room for them).
- Full offline sync with conflict resolution.
- French and English text (the ARB setup is ready for them).
- macOS push notifications (an abstraction is in place).
- Audio, payments, grades for non-Quran subjects, and store publishing.

### Anti-goals (failure even if it "works")
- Entry is slow, or needs typing for the common case. Teachers will go back to paper.
- A user sees another institution's students, or a parent sees another child.
- Hafs assumptions are hard-coded, giving wrong Warsh numbering or boundaries.
- Session entries are silently lost when the mosque Wi-Fi drops.

## 2. Decisions already made with the user

| Topic | Decision |
|---|---|
| Memorization direction | Set per student: `BACKWARD` (An-Nas → Al-Fatiha, the default) or `FORWARD`. |
| Smallest division | Each riwaya uses its own: **Warsh → thumn** (8 per hizb, 480 in total); **Hafs → rub'** (4 per hizb, 240 in total). Juz' and hizb exist for both. |
| Quran reference data | We source it from public datasets (KFGQPC mushaf data, Tanzil metadata), validate it automatically, and a teacher spot-checks it against a printed mushaf. |
| Audience | Pilot first, then public. Multi-tenant from day one; store publishing is deferred. |
| Pilot riwaya | Warsh first. The user spot-checks Warsh thumn boundaries. If no trustworthy Warsh thumn source is found, the builder stops and asks; it does not fall back silently. |
| Parent visibility | `teacher_note` and `mistakes_note` are visible to parents. Teachers can also write a `private_note` that parents never see. |
| Hosting | Decided later. Build and test locally with Docker Compose; deployment is its own milestone before the pilot. |
| Tenancy | One shared schema. Every tenant row carries `institution_id`. Access is checked in the service layer against the caller's membership. A dedicated isolation test suite proves it. Postgres row-level security may be added later as a second layer. |
| Quran ranges | Each ayah gets a global number within its riwaya (Warsh 1..6214, Hafs 1..6236). A range is `(riwaya, from_idx, to_idx)`, inclusive. Divisions map onto these numbers. Per-student state is materialized and can be rebuilt from history. |
| Connectivity | Online-first. The session-recording screen saves to the device and retries automatically (an outbox), with idempotent, client-generated IDs. |
| Backend | A single Spring Boot application, organized by feature. The backend issues its own JWTs; Google sign-in is checked by verifying Google ID tokens on the backend. No Firebase Auth or Keycloak. |
| Flutter | Riverpod, go_router, and an API client generated from the backend's OpenAPI spec. |
| Migrations | Liquibase (YAML master changelog + formatted-SQL changesets), replacing Flyway on 2026-12-19 at the user's request. |
| Repo / process | Monorepo (`/backend`, `/app`, `/docs`, `docker-compose.yml`). Branches are `feat/`, `fix/`, `chore/` or `docs/`. Commits and PRs carry no AI attribution. |

## 3. Approaches considered

**Tenancy.**
- **(A) Shared schema plus `institution_id` and service-layer checks.** Chosen: simple, testable, and works with Liquibase and Testcontainers.
- (B) Row-level security from day one. Stronger, but adds friction with connection pooling and migrations. Deferred.
- (C) A schema per tenant. Rejected, because teachers belong to several institutions.

**Quran storage.**
- **(A) Global ayah numbers plus materialized per-student ranges.** Chosen: fast class views and parent dashboards.
- (B) Compute everything from history on every read. Rejected as too slow for overviews.
- (C) Store ranges as surah:ayah pairs. Rejected, because every comparison would need to look up numbering.

**Connectivity.**
- **(A) Online-first plus a local outbox for session entry.** Chosen.
- (B) Full offline-first. Too much for the MVP; we revisit it if the pilot shows no-signal classrooms.

## 4. Architecture

```
Flutter app (Android / macOS / Web, Arabic RTL)
   │  HTTPS, JSON, Bearer JWT
   ▼
Spring Boot API (modular monolith)
   ├─ auth        email/password, Google ID token, JWT + refresh tokens, invitations
   ├─ tenancy     institutions, memberships, roles, access checks
   ├─ roster      classes, students, enrollments, parents ↔ students
   ├─ quran       reference data (riwayat, surahs, ayahs, divisions), range math
   ├─ sessions    sessions, attendance, per-student notes, Quran entries, rating scales
   ├─ progress    materialized student Quran state, progress / revision queries, class overview
   └─ notify      in-app notifications, device tokens, PushSender (FCM, log)
   ▼
PostgreSQL (Liquibase)     Mailpit in dev for e-mails (invites, password reset)
```

- **Backend:** Java 25, Spring Boot 4.x, Gradle (Kotlin DSL), Spring Data JPA, Liquibase, Spring Security (resource server with our own HS256/RS256 JWT), springdoc-openapi, and Testcontainers. Each feature is a package with `api` (controllers and DTOs), `domain` and `infra`. Cross-feature calls go through the services only.
- **Docker Compose:** `postgres`, `backend` and `mailpit`.
- **IDs:** UUID v7 everywhere. Sessions and entries take client-generated IDs, so a retried POST is idempotent: an upsert by ID.
- **Time:** dates are `LocalDate` in the institution's timezone (default `Africa/Algiers`); timestamps are `timestamptz`.

## 5. Data model

### 5.1 Quran reference data (seed data, the same for every tenant)

```
riwaya          (code PK: 'WARSH'|'HAFS', name_ar, ayah_count, small_division: 'THUMN'|'RUB')
surah           (number PK 1..114, name_ar, name_latin, revelation: 'MAKKI'|'MADANI')
riwaya_surah    (riwaya, surah_no, ayah_count, first_idx, last_idx)        PK(riwaya, surah_no)
ayah            (riwaya, idx, surah_no, ayah_no, weight)                    PK(riwaya, idx)
division        (riwaya, kind: 'JUZ'|'HIZB'|'THUMN'|'RUB', number, start_idx, end_idx)
                PK(riwaya, kind, number)
```
- Warsh rows: 30 JUZ, 60 HIZB, 480 THUMN. Hafs rows: 30 JUZ, 60 HIZB, 240 RUB.
- `ayah.weight` is used for progress %. Each smallest division counts equally (1/480 of the Quran for Warsh, 1/240 for Hafs). Inside a division, its weight is split evenly across its ayahs. This avoids the distortion of counting raw ayahs, where a short Juz' Amma ayah would count as much as a long Al-Baqara one, and needs no letter-count data.
- The data ships as CSV files in `backend/src/main/resources/quran/` and is loaded by a Liquibase custom change (`SeedQuranReferenceChange`).
- **A validation test must pass before seeding:**
  - surah ayah counts sum to the riwaya total;
  - each division kind exactly tiles 1..N, with no gaps or overlaps;
  - every juz' boundary is a hizb boundary, and every hizb boundary is a thumn or rub' boundary;
  - known anchors match (Warsh 6214 and Hafs 6236 ayahs; Al-Fatiha has 7 ayahs in both but splits differently, because Warsh doesn't count the Basmala as an ayah).
- Spot-check: a teacher verifies about 20 Warsh thumn boundaries against a printed Warsh mushaf. A checklist lives in `docs/quran-data.md`.
- **Source risk:** Hafs divisions are well documented (Tanzil `quran-data`). Warsh thumn boundaries are the hardest data to find. The builder researches candidate sources (KFGQPC Warsh mushaf data, open Warsh datasets) and records the source used and its license in `docs/quran-data.md`. If no reliable source is found, stop and report back; don't guess boundaries.

### 5.2 Identity and tenancy

```
app_user        (id, email UNIQUE nullable, email_verified, password_hash nullable,
                 google_sub UNIQUE nullable, display_name, phone, locale default 'ar',
                 platform_admin bool, created_at)
refresh_token   (id, user_id, token_hash, expires_at, revoked_at, device_label)
institution     (id, name, kind: 'MOSQUE'|'SCHOOL'|'OTHER', city, timezone,
                 default_riwaya, revision_interval_days default 14, created_by, created_at)
membership      (id, institution_id, user_id, roles: set{'ADMIN','TEACHER'}, status: 'ACTIVE'|'DISABLED')
                 UNIQUE(institution_id, user_id)
invitation      (id, institution_id, email, intended: 'TEACHER'|'ADMIN'|'PARENT',
                 student_ids (for PARENT), token_hash, expires_at, accepted_at, created_by)
```
- **Independent teacher.** They sign up, then "create institution". They automatically get `ADMIN` and `TEACHER` membership in it. An institution with admins is the same thing with more members. Any admin can invite others, so ownership can be handed to a mosque later.
- **Roles are per institution.** `PARENT` is not a membership role. It comes from `parent_student` links, and those are reached only through `/me/children`.
- **Teacher scope:**
  - An admin sees everything in their institution.
  - A teacher sees all students of the institution, but records sessions only for classes they are assigned to (`class_teacher`).
  - Builder may tighten this so teachers see only their assigned classes, if the pilot asks for it.
- **Access check.** Every tenant-scoped endpoint is under `/api/v1/institutions/{institutionId}/...`. A single `TenantAccess` component resolves the caller's membership and throws 404 (not 403) for foreign IDs. Every repository query on tenant data filters by `institution_id`.

### 5.3 Roster

```
class_group     (id, institution_id, name, subject_hint, archived)
class_teacher   (class_id, user_id)                          PK(class_id, user_id)
student         (id, institution_id, first_name, last_name, gender, birth_date,
                 riwaya nullable → falls back to institution.default_riwaya,
                 direction: 'BACKWARD'|'FORWARD' default BACKWARD,
                 tracking_unit: 'SURAH'|'JUZ'|'HIZB'|'SMALL'|'CUSTOM' default 'SMALL',
                 target_from_idx, target_to_idx nullable,   -- the target set by the teacher
                 active, created_at)
enrollment      (id, student_id, class_id, start_date, end_date nullable)   -- class history
parent_student  (parent_user_id, student_id, relation: 'FATHER'|'MOTHER'|'GUARDIAN', created_by)
```
- `SMALL` means thumn for Warsh students and rub' for Hafs students.
- A student has at most one open enrollment. Changing class closes the old enrollment and opens a new one.
- **Riwaya change:** allowed freely while the student has no Quran entries. After that it's blocked in the MVP with a clear message; converting ranges between riwayat is future work.
- **Parent linking.** An admin or teacher enters the parent's email and picks the children.
  - If a user with that email exists, the link is created immediately.
  - Otherwise a `PARENT` invitation is sent and the links are created on first sign-in with that email, whether by Google or by password.
  - A link is created only for a **verified** email: Google sign-in with a verified email, or a password account that has clicked the verification link. This stops anyone from claiming a child by registering with a guessed email.

### 5.4 Sessions and entries

```
subject         (id, institution_id nullable (null = built-in), code, name_ar,
                 kind: 'QURAN'|'GENERAL', archived)
                 built-ins: QURAN (تحفيظ), LESSON (دروس), SIRA (سيرة)
rating_scale_level (id, institution_id, rank, label_ar, counts_as_memorized bool,
                 flags_revision bool, color, archived)
                 default: ممتاز 5, جيد 4, متوسط 3, ضعيف 2 (memorized, flags_revision) · لم يحفظ 1 (not memorized)
                 levels in use are archived, never deleted
session         (id client-generated, institution_id, class_id, subject_id, teacher_id,
                 date, note, created_at, updated_at)
session_student (session_id, student_id, attendance: 'PRESENT'|'ABSENT'|'LATE'|'EXCUSED',
                 teacher_note, private_note)                  PK(session_id, student_id)
quran_entry     (id client-generated, institution_id, student_id, session_id nullable,
                 kind: 'NEW'|'REVISION'|'BASELINE', riwaya, from_idx, to_idx,
                 rating_level_id nullable (null for BASELINE), mistakes_note, private_note,
                 recorded_by, recorded_at)
```
- **Saving a session:** `PUT /sessions/{id}` replaces the whole session in one transaction: the roster rows and the Quran entries. Retrying it is harmless.
- **Several entries per student per session are allowed**, for example a new range plus two revision ranges.
- **Each range is rated on its own:** a NEW range and a REVISION range each have their own rating.
- **A rating with `counts_as_memorized = false`** on a NEW entry means it was attempted but not memorized. The range is not added to the memorized state.
- **`BASELINE`** entries record what a student already knew on joining. They have no session.
- **Deleting a session or entry** triggers a rebuild of that student's state.
- **Future ayah-level mistakes** go in a `quran_mistake(entry_id, ayah_idx, kind, note)` table. It is not built now.

### 5.5 Materialized progress

```
student_quran_segment (student_id, riwaya, from_idx, to_idx,
                       memorized_at, last_revised_at nullable, last_rating_level_id,
                       last_entry_id)                         -- non-overlapping, ordered
```
- **Rebuilt for one student** after any change to that student's entries, in the same transaction. All of the student's entries are replayed in order of `(session date or entry date, recorded_at)`. A late upload from the outbox therefore lands in its real place in the history. The volumes are small: hundreds of entries per student.
- **Each segment covers a stretch with the same history.** The memorized ranges are cut wherever `last_revised_at` or `last_rating` changes, so every segment carries a single value for each. An update is a delete-then-insert for that student.
- **Derived values:**
  - **Memorized set:** the union of segments.
  - **Not yet memorized:** the complement within 1..N, or within the target range.
  - **Progress %:** Σ weight of memorized ayahs over the total, and the same over the target range.
  - **"Reached":** the end of the most recent `NEW` entry, displayed in the student's tracking unit.
  - **Next suggested range:** the next not-yet-memorized smallest division in the student's direction. A `BACKWARD` student goes from the last division toward the first, by division number, while ayah order within a division stays ascending.
  - **Needs revision:** segments where `now - coalesce(last_revised_at, memorized_at) > institution.revision_interval_days`, or where the last rating level has `flags_revision = true`. These are grouped and displayed by tracking unit.
- **Mixed riwayat.** Each student's % and positions are computed in their own riwaya. The class overview shows them side by side, with a small riwaya badge.
- **Basmala.** In Warsh the basmala is not counted as an ayah; this only affects display.
- **Displaying ranges.** A range `(from, to)` is shown in the student's unit:
  - whole surahs → "سورة الملك – سورة الناس";
  - whole divisions → "الحزب 59، الثمن 3–8";
  - otherwise → "الملك 1 – القلم 15".
  - This formatter lives in the backend (for notifications) and is mirrored in Flutter. Both use the same reference data, served once via `GET /quran/{riwaya}/structure` and cached on the device.

### 5.6 Notifications

```
notification    (id, user_id, type: 'SESSION_RECORDED'|'ABSENT', student_id, session_id,
                 title_ar, body_ar, read_at, created_at)
device_token    (id, user_id, platform: 'ANDROID'|'WEB'|'MACOS', token, last_seen_at)
```
- **Sending.** When a session is saved, an after-commit event creates one notification per linked parent per student:
  - `ABSENT` if the student was absent;
  - otherwise `SESSION_RECORDED`, with a short summary such as "حفظ: الملك 1–15 · ممتاز".
  - Then `PushSender.send(...)` is called.
- **Push channels.** `FcmPushSender` is used when Firebase credentials are configured; `LogPushSender` is used in dev and tests. macOS falls back to in-app notifications only.
- **No duplicates.** Editing a session the same day doesn't re-notify; at most one notification per (parent, session).

## 6. API outline (`/api/v1`, OpenAPI at `/swagger-ui`)

```
POST /auth/register | /auth/login | /auth/google | /auth/refresh | /auth/logout
POST /auth/password/forgot | /auth/password/reset        GET /me   PUT /me/device-tokens
GET  /quran/{riwaya}/structure
GET/POST /institutions                 GET/PUT /institutions/{iid}
GET/POST /institutions/{iid}/members   POST /institutions/{iid}/invitations   POST /invitations/{token}/accept
CRUD /institutions/{iid}/classes, /classes/{cid}/teachers
CRUD /institutions/{iid}/students, POST /students/{sid}/move-class, /students/{sid}/baseline
CRUD /institutions/{iid}/subjects, /rating-scale
GET  /institutions/{iid}/classes/{cid}/session-template?subject=&date=   -- roster + suggested ranges
PUT  /institutions/{iid}/sessions/{id}   GET /sessions?classId=&from=&to=   DELETE /sessions/{id}
GET  /institutions/{iid}/students/{sid}/progress | /history
GET  /institutions/{iid}/classes/{cid}/overview
POST/DELETE /institutions/{iid}/students/{sid}/parents
GET  /me/children   GET /me/children/{sid}/progress | /history | /attendance
GET  /me/notifications   POST /me/notifications/{id}/read
```

## 7. Flutter app

- **Structure:** `lib/features/<feature>/{data,domain,presentation}`, plus `lib/core` (API client, auth, router, theme, l10n, outbox).
- **Localization:** only `ar` is enabled, so the UI is RTL throughout. All strings go in `lib/l10n/app_ar.arb` from day one.
- **Fonts:** IBM Plex Sans Arabic for the UI; Amiri Quran (OFL licence) for surah names and Quranic text.
- **Main screens:**
  1. **Auth:** login, register, Google, and accepting invitations.
  2. **Institution switcher:** a user may belong to several institutions.
  3. **Classes, students and teachers management.**
  4. **Session recording** (the critical screen).
  5. **Student progress:** a map of all 60 hizb (or 30 juz') colored memorized / not memorized / needs revision, plus % bars, "reached", the revision list, and a history timeline.
  6. **Class overview:** each student's position, last result and attendance streak.
  7. **Parent:** the children list, a child's dashboard, and notifications.
- **Session recording screen** (sketch, RTL):

```
┌ قسم الأحد • تحفيظ • 2026-12-18 ─────────── [حفظ] ┐
│ أحمد بن علي          ✓حاضر                         │
│  حفظ جديد: الحزب 59 الثمن 4  [ممتاز][جيد][متوسط][ضعيف][لم يحفظ] │
│  مراجعة:  الحزب 60          [ممتاز][جيد]...   [+ مراجعة]   │
│  ملاحظة ✎                                         │
├───────────────────────────────────────────────────┤
│ ياسين قاسم           ✗غائب   (collapsed)            │
└───────────────────────────────────────────────────┘
```
  - Every student starts as present, with the suggested next NEW range pre-filled. The common case is one tap on a rating chip.
  - Tapping the range opens a picker that defaults to the student's unit, with steppers to extend or shrink the range one unit at a time, or a "custom" sura:ayah picker.
  - Tapping attendance cycles through present → absent → late → excused. Absent collapses the row.
  - The REVISION suggestion is the top item of the student's "needs revision" list.
- **Outbox.** Each edit is written to a local store (`drift` on Android and macOS, IndexedDB-backed storage on Web), then sent as `PUT /sessions/{id}`.
  - Sends are retried with backoff.
  - A small badge shows unsent sessions.
- **Client.** It is generated from `openapi.json` (the `openapi-generator` dart-dio generator) into `app/packages/api_client`.
- **State.** Riverpod (with codegen); navigation uses go_router with role-based redirects.

## 8. Security

- **Passwords:** hashed with BCrypt (Spring Security's `DelegatingPasswordEncoder`).
- **Rate limits:** on login, register and forgot-password (Bucket4j, in memory).
- **Tokens:**
  - The access JWT lasts 15 minutes and carries only the user ID; memberships are loaded on each request and cached briefly.
  - The refresh token lasts 30 days, is rotated on every use, and is stored hashed.
- **Google sign-in:** the Google ID token is verified against our configured client IDs (Web, Android and macOS/iOS). If an account already exists with the same email and that email is verified, the two are linked.
- **Data isolation:** every tenant endpoint is covered by an automated isolation test. Two institutions are seeded, and every endpoint is checked for cross-tenant access and must answer 404.
- **Parents:** read-only. They are reachable only through `/me/children/**`, which checks the `parent_student` link. Parent DTOs never include `private_note`.
- **Personal data:** student data is personal data about minors. It is not sent to third parties, except push notifications through FCM, whose payloads hold only the title and summary. A data export and delete per student are planned for before the public launch.

## 9. Testing

- **Backend unit tests:** range math (union, subtract, split, weights), the formatter, the next-range suggestion in both directions, the state rebuild, and Quran data validation.
- **Backend integration tests** (Testcontainers Postgres): the auth flows, the tenant isolation suite, session PUT idempotency, the progress endpoints, parent access, and notification creation.
- **Flutter tests:**
  - widget tests for the session recording screen (one-tap rating, attendance cycling, outbox badge), student progress, the parent dashboard, and RTL rendering;
  - unit tests for the range formatter, shared with the backend through fixture JSON.
- **CI** (GitHub Actions, once a remote exists): backend `./gradlew check` and Flutter `analyze` plus `test`.

## 10. Milestones

1. **Foundations:** monorepo, Docker Compose, the backend skeleton, Quran reference data with validation, and range math.
2. **Auth and tenancy:** auth, institutions, memberships, invitations, classes, students and enrollments, plus the isolation tests.
3. **Sessions and progress:** sessions, attendance, Quran entries, rating scales, the materialized state, and the progress and overview endpoints.
4. **Flutter MVP:** auth, the institution switcher, management screens, session recording with the outbox, student progress, and the class overview. ← **pilot features complete** (goes live after deployment, milestone 6).
5. **Parents:** parent linking and invitations, the parent dashboard, in-app notifications, then FCM.
6. **Deployment:** hosting chosen with the user, HTTPS, Google client IDs, a Firebase project, and backups. This comes before the pilot goes live.
7. **Polish:** docs and hardening (rate limits, data export/delete), plus whatever the pilot asks for.

## 11. Left to the builder

- **Which Warsh data source to use**, recorded with its license. Stop if none is reliable.
- **Exact package and class names**, and whether to use Spring Modulith.
- **Local storage library** for the outbox per platform.
- **Exact colors and theme**, within a calm, readable design with large tap targets.
- **Scale assumption:** up to about 40 students per class and about 500 per institution. `session-template` should respond in under 300 ms.
- **Whether teachers see all institution students or only their classes'.** Default: all students, but they record only in their own classes.
