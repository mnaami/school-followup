# Milestone 4 — manual smoke test (2026-12-19)

Setup: `docker compose up -d --build` (backend from `feat/m4-flutter-mvp`, Liquibase at 009), the web build
(`flutter build web`) served on `http://localhost:5173`, driven in a browser. Local throwaway account:
`smoke-m4@example.com` / `smoke-test-pass` (dev database only).

| Step | Result |
|---|---|
| Register in the app | OK — lands on the institutions page (empty state), all text Arabic, RTL. |
| Create institution "مسجد التجربة" | OK — defaults Warsh / 14 days; opens its classes page. |
| Class "قسم الأحد" + two students (one Hafs), via the API | OK |
| Open "تسجيل حصة" | OK — both students present, NEW pre-filled: Warsh student `الحزب 60، الثمن 8`, Hafs student `الحزب 60، الربع 4` (mixed riwayat correct). Screenshot: `docs/m4-recording.jpg`. |
| Stop the backend, tap ممتاز / جيد, tap حفظ | OK — snackbar `تم الحفظ — سيُرسل تلقائيًا`, outbox badge shows 1. |
| Reload the page while the backend is down | Outbox kept (badge 1), **but the app shows the login screen** — see finding 1. |
| Start the backend, reload | Session restored from the stored refresh token; badge cleared. Server has exactly **one** session with 2 present / 2 entries. |
| Class overview | OK — riwaya badges, 0.2٪ (Warsh, 1/480) and 0.4٪ (Hafs, 1/240), reached labels, last result chips, streak 1. |
| Student progress | OK — hizb 1 top-right, reached `الحزب 60، الثمن 8`, next `الحزب 60، الثمن 7` (backward direction). |

Builds: `flutter build web`, `flutter build macos --debug`, `flutter build apk --debug` all succeed.

## Findings

1. **Opening the app offline shows the login screen.** After a reload with no backend, session restore
   fails on the network and the app treats the user as signed out (the refresh token is kept, so the next
   online start signs in again, and the outbox is preserved). A teacher who opens the app in a classroom
   without Wi-Fi can't record until the network returns. Follow-up: keep a "signed in, offline" state
   (cached `/me` + institution list) and let the recording screen work from cached template data.
2. **No way back to the institution switcher from the classes page** when it is the start page (no menu or
   back button in its app bar). Follow-up: add the switcher/logout menu to the classes page app bar.
