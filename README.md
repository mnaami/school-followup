# School Follow-up

Tracks Quran memorization progress for students: teachers record sessions, and parents follow along.
Spring Boot backend and a Flutter app (to come).

## Prerequisites

- Docker
- JDK 25
- Flutter (later, for `app/`)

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

- Mailpit UI (catches outgoing emails such as verification, password reset, invitations): http://localhost:8025
- Environment variables:
  - `APP_JWT_SECRET`: signing secret for access tokens, at least 32 bytes (a dev default exists in `application.yml`; always set it in production)
  - `APP_GOOGLE_CLIENT_IDS`: comma-separated Google OAuth client IDs; empty means Google sign-in answers 400 "not configured"
  - `APP_PUBLIC_URL`: base URL used in email links (default `http://localhost:8080`)
- Migrations are Liquibase changesets under `backend/src/main/resources/db/changelog/`. Never edit a committed changeset; add a new one.

## Layout

- `backend/`: Spring Boot API
- `app/`: Flutter app (later)
- `docs/`: specs and plans
- `tools/`: data tooling (`tools/quran-data/` builds the Quran reference CSVs)
- `docker-compose.yml`: Postgres, Mailpit, backend

## Data & licences

Quran reference data (surahs, ayah counts, juz'/hizb/thumn/rub' boundaries) is documented in
[docs/quran-data.md](docs/quran-data.md), including sources, cross-checks and how to change it.

- Warsh: verse data and eighth boundaries from the ma-mushaf-muhammadi-data project by Noureddine El-Ahmadi,
  licensed under CC BY 4.0.
- Hafs: Quran metadata from Tanzil.net (CC BY, see the licence attribute in `quran-data.xml`).
