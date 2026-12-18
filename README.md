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

## Layout

- `backend/`: Spring Boot API
- `app/`: Flutter app (later)
- `docs/`: specs and plans
- `docker-compose.yml`: Postgres, Mailpit, backend
