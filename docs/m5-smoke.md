# Milestone 5 — manual smoke test (2026-12-19)

Setup:
- Backend: `docker compose up -d --build` (backend from `feat/m5-parents-notifications`, Liquibase at 012).
- App: the web build served on `http://localhost:5173`, driven in a browser.
- Email: read through mailpit (`http://localhost:8025`).
- Test accounts (dev database only):
  - teacher `smoke-m4@example.com`, from the Milestone 4 smoke test;
  - parent `parent-m5@example.com`.

  Both use the password `smoke-test-pass`.
- FCM: off (no credentials), so push uses `LogPushSender`.

| Step | Result |
|---|---|
| The teacher opens «أولياء الأمور» for أحمد and adds `parent-m5@example.com` as أب | OK. Snackbar «أرسلت دعوة إلى …». The pending row shows the relation and the expiry date. Screenshot: `docs/m5-parents-page.jpg`. |
| Invitation email | OK. Arabic subject «متابعة أبنائك في مسجد التجربة», with the child's first name and a 7-day link. **But the link points to the backend**; see finding 1. |
| The parent registers and opens the invitation in the app | OK. «دعوة لمتابعة أبنائك في مسجد التجربة», with no role line. |
| Accept | OK. Lands on «أبنائي» with أحمد's card (institution, class, Warsh badge, 0.2٪, «وصل إلى»). Screenshot: `docs/m5-children.jpg`. |
| The teacher re-saves today's session with a teacher note, a mistakes note and a private note (API) | 200. The parent gets exactly one notification: «أحمد — حصة تحفيظ» / «حفظ: الحزب 60، الثمن 8 (ممتاز)». |
| Bell and inbox | OK. The bell shows 1; the inbox shows the item as unread with «اليوم». Screenshot: `docs/m5-notifications.jpg`. |
| Tapping the notification | OK. It opens the child page with a back arrow, and the item is marked read (unread 0). |
| Child page | OK. Hizb map, the history with «الأخطاء: …» and the teacher's note. **The private note is absent**: `grep privateNote\|سري` over `/me/children/{sid}/history`, `/attendance` and `/progress` finds 0 matches. Screenshot: `docs/m5-child.jpg`. |
| The teacher unlinks the parent | 204. The parent's `/progress` returns 404 and their notifications about the child are gone (0). |
| The parent reloads the child page | **Spinner forever** instead of «لم يعد بإمكانك عرض هذا الطالب»; see finding 2. |

## Findings

1. **Email links open the backend, not the app.**
   - `app.public-url` defaulted to `http://localhost:8080`. The links are `{public-url}/invitations/{token}`, while the web app used hash routes (`/#/invitations/…`). **Fixed in M6:** the web app uses path URLs and `public-url` is the web origin (default `http://localhost:5173`).
   - This affects every email link: staff and parent invitations, email verification and password reset.
   - Milestone 6 needs to:
     - point `APP_PUBLIC_URL` at the web app;
     - switch the web app to path URLs (`usePathUrlStrategy`) or build hash links;
     - decide how the Android app opens these links (App Links).
2. **A child page whose request fails keeps loading forever.**
   - The app re-requests `/me/children/{sid}/progress` (404) every few seconds and never shows the error state.
   - The likely cause is Riverpod 3's automatic retry of failing providers: `ProviderScope`/`ProviderContainer` has no `retry` setting.
   - Widget tests don't advance real time, so they pass. The same may affect every `LoadError` screen in the app.
   - **Fixed** after the final review: a shared retry policy (`app/lib/core/retry_policy.dart`) retries only connection errors, timeouts and 5xx, twice within a second; a 4xx shows its error at once.
3. **Minor:**
   - On the staff parents page, the pending invitation's email is forced LTR and sits at the far left, away from the rest of the row.
   - The parents page opened by URL has no back arrow, because it is a top-level route.
