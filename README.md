# School Follow-up

Tracks Quran memorization progress for students: teachers record sessions, and parents follow along.
Spring Boot backend and a Flutter app.

## Prerequisites

- Docker
- JDK 25
- Flutter (for `app/`)

## Run

```bash
docker compose up --build
```

## Test

```bash
cd backend && ./gradlew test
```

Integration tests (`*IT`) use Testcontainers, so Docker must be running. No local Postgres is needed.

## URLs

- API: http://localhost:8080 (base path `/api/v1`)
- Swagger UI: http://localhost:8080/swagger-ui
- Mailpit: http://localhost:8025

## Auth & local development

- Outgoing emails (verification, password reset, invitations) land in Mailpit, see URLs above.
- Environment variables:
  - `APP_JWT_SECRET`: signing secret for access tokens, at least 32 bytes (a dev default exists in `application.yml`; always set it in production)
  - `APP_GOOGLE_CLIENT_IDS`: comma-separated Google OAuth client IDs; empty means Google sign-in answers 400 "not configured"
  - `APP_PUBLIC_URL`: base URL used in email links (default `http://localhost:8080`)
- Migrations are Liquibase changesets under `backend/src/main/resources/db/changelog/`. Never edit a committed changeset; add a new one.

## Recording sessions

All routes sit under `/api/v1/institutions/{iid}` and need a bearer token. Admins record in any class; a teacher
only in classes they are assigned to. Any member can read.

1. `GET /subjects` lists the subjects (built-in: `QURAN`, `LESSON`, `SIRA`) and `GET /rating-scale` the rating levels
   (rank 5 ممتاز to 1 لم يحفظ). Ratings are referenced by id.
2. `GET /classes/{cid}/session-template?subject={subjectId}&date=YYYY-MM-DD` returns the class roster with, per
   student, `suggestedNew` and `suggestedRevision` ranges, so the app can prefill the form (`date` defaults to today).
3. `PUT /sessions/{sessionId}` saves a whole session. The client generates the session and entry ids, so a retried
   upload is safe: the same body leaves exactly one session. Dates in the future are rejected, past dates are fine.
4. `GET /students/{sid}/progress` (also `/history`) and `GET /classes/{cid}/overview` show the effect. A NEW entry
   rated لم يحفظ adds nothing, and a REVISION rated ضعيف keeps the ayahs but lists them under `needsRevision`.
   `DELETE /sessions/{sessionId}` removes a session and rewinds progress. Ayah positions (`fromIdx`..`toIdx`)
   are 1-based and follow the student's riwaya (Warsh 6214, Hafs 6236).

```json
PUT /api/v1/institutions/{iid}/sessions/0192f0c4-7a52-7c1e-9a30-5d6f2b8e41aa
{
  "classId": "…", "subjectId": "…", "date": "2026-12-14",
  "students": [{
    "studentId": "…", "attendance": "PRESENT", "teacherNote": "Focused today",
    "entries": [{ "id": "0192f0c4-7a52-7c1e-9a30-5d6f2b8e41ab", "kind": "NEW",
                  "fromIdx": 5896, "toIdx": 5923, "ratingLevelId": "…" }]
  }]
}
```

To set what a student already knew, `POST /students/{sid}/baseline` with `{"date": "…", "ranges": [{"fromIdx": 5924, "toIdx": 6214}]}`.
Admins can do this for any student, a teacher only for students of a class they are assigned to.

## Parents

**Staff** (admins and teachers) open a student and tap «أولياء الأمور», then add a parent by email with a relation
(father, mother, guardian): `POST /institutions/{iid}/students/{sid}/parents`.

- If the email belongs to an account whose email is verified, the parent is **linked** at once and gets a notice email.
- Otherwise the parent is **invited**: an email with a link to `/invitations/{token}` (valid 7 days). Inviting the
  same email for another child of the same institution adds that child to the pending invitation. Pending
  invitations are listed on the student's parents page and can be withdrawn there; a link can be removed, which
  also deletes what that parent was told about that child.

**Parents** become linked in one of three ways: they open the invitation link and accept it (registering first if
needed), or — without the link — they verify their email or sign in with Google using the invited address; any
pending parent invitation for a verified email is claimed then (accepting a staff invitation verifies the email too).
A linked parent lands on «أبنائي» (`GET /me/children`): one card per child, and a read-only child dashboard with
progress, history and attendance (`/me/children/{sid}/progress|history|attendance`; staff-only notes never appear).
A parent who is also staff sees «أبنائي» above their institutions.

**Notifications.** Every saved session creates one in-app notification per linked parent per student
(`SESSION_RECORDED`, or `ABSENT` for an absence), for sessions dated within the last 2 days of the institution's
today. A re-save never notifies again; it corrects the existing notification silently (text and type; it turns
unread only when the type changes), a student taken out of the session loses theirs, and deleting a session deletes
its notifications. The app shows a bell with the unread count (refreshed when the app resumes) and an
inbox (`GET /me/notifications`, `POST /me/notifications/{id}/read`, `POST /me/notifications/read-all`).

**Known issue (Milestone 6):** links in emails are built from `APP_PUBLIC_URL` as `{url}/invitations/{token}` and
`{url}/verify-email?token=…`, while the web app uses hash routes (`/#/invitations/…`). Until the web app switches to
path URLs or the links are built for it, open the link and insert `#` after the host (see `docs/m5-smoke.md`).

## Push notifications

Parents' in-app notifications are always on. Pushes are only logged (ids, never the text) until Firebase Cloud
Messaging is switched on: set `app.push.fcm.credentials-file` (env `FIREBASE_CREDENTIALS_FILE`) to the path of a
Firebase service-account JSON file and restart the backend. The Firebase project and that file come with Milestone 6.
Tokens FCM reports as unregistered or invalid are deleted. Only Android and web tokens get pushes; macOS is in-app only.
Only new notifications are pushed, never a correction. Devices register with `PUT /me/device-tokens` and unregister
with `POST /me/device-tokens/remove` (token in the body, never in the URL). The app does not register for pushes
yet: that arrives with the Firebase project in Milestone 6.

## Layout

- `backend/`: Spring Boot API
- `app/`: Flutter app (Android, macOS, Web), see [app/README.md](app/README.md)
- `fixtures/`: shared test fixtures, e.g. the range-format cases used by both the backend and the app
- `docs/`: specs and plans
- `tools/`: `gen-api-client.sh` (regenerates the app's API client) and `quran-data/` (builds the Quran reference CSVs)
- `docker-compose.yml`: Postgres, Mailpit, backend

## Data & licences

Quran reference data (surahs, ayah counts, juz'/hizb/thumn/rub' boundaries) is documented in
[docs/quran-data.md](docs/quran-data.md), including sources, cross-checks and how to change it.

- Warsh: verse data and eighth boundaries from the ma-mushaf-muhammadi-data project by Noureddine El-Ahmadi,
  licensed under CC BY 4.0.
- Hafs: Quran metadata from Tanzil.net (CC BY, see the licence attribute in `quran-data.xml`).
