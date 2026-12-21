# Milestone 7: design system and dashboards — Design

Status: approved direction (2026-12-20). Mockups: `docs/design/m7/` (`directions.html`, `logos.html`, `screens.html`; open in a browser).

## 1. Intent

The app works and is tested, but it looks like a prototype. The theme is stock Material 3 with one seed color and default widgets, and there is no logo, splash or home screen. Before mosques use it in the pilot, the user wants it to look and feel like a professional product.

- **For teachers:** fast and clear in class.
- **For parents:** reassuring and readable.
- **For admins:** an overview of their mosque.

Success is that a teacher or parent opening the app for the first time sees a polished, branded product with a useful home screen, not a list of mosques.

This milestone comes before the hardening work. The old milestone 7 ("Polish: docs and hardening, rate limits, data export/delete") becomes milestone 8. *(Builder's call, from "a design milestone before the pilot".)*

## 2. Decisions taken with the user

| Topic | Decision |
|---|---|
| Visual direction | **B, "Modern clean"**: white and light-grey surfaces, one teal accent (`#0D9488`), big numbers, dashboard cards, generous spacing, rounded corners (cards 16, rows 14, pills fully rounded). See `directions.html`, option B. |
| Scope | **Visual polish plus dashboards**: a new home screen per role, fed by one new backend summary endpoint, plus restyling of all 21 existing screens. |
| Brand | Name stays **متابعة الحفظ**. Logo is **concept 2, "Mihrab of progress"**: a mihrab arch outline whose inside rises in three bars like a progress chart, with a small gold light (`#F59E0B` on light, `#FCD34D` on teal). At small sizes the bars reduce to one bar. See `logos.html`, concept 2. Tagline for lockups: «لحلقات تحفيظ القرآن». |
| Build approach | **Our own design system** inside the existing Flutter app: tokens plus a themed Material 3 plus a small shared component set in `lib/core/ui/`. No third-party UI kit, no Figma. |
| Screens before code | The layouts in `screens.html` are agreed: three home screens (teacher, parent, admin), record session, student progress, class. |

## 3. Goals

1. **Design tokens and theme.**
   - One source of truth for color, type scale, spacing, radius and elevation.
   - `theme.dart` builds a fully themed Material 3 from these tokens: app bar, cards, list tiles, inputs, buttons, chips, navigation bar, FAB, dialogs and snack bars. A plain Material widget then already looks like direction B.
2. **Shared components** in `lib/core/ui/`:
   - KPI card, with a highlighted variant;
   - list row with a leading avatar, title, subtitle and trailing pill;
   - status pill (ok / warn / bad / muted);
   - section header with an optional action;
   - segmented progress bar and a linear progress bar;
   - empty state, loading skeleton and error state with retry;
   - a sticky primary action bar (the "حفظ الحصة · 5 من 14" pattern);
   - the logo widget, drawn as vector (`CustomPainter` or an SVG asset).
3. **Bottom navigation per role.**
   - Teacher: الرئيسية · الحلقات · الإشعارات · المزيد.
   - Parent: الرئيسية · الإشعارات · المزيد.
   - Admin: الرئيسية · الحلقات · الأعضاء · المزيد.
   - "More" holds the institution switcher, settings and sign-out.
4. **Home screens** as in `screens.html`. The route `/` becomes the role home instead of the placeholder and redirect.
   - **Teacher:**
     - four KPIs: sessions recorded today out of their classes, attendance over the last 7 days with the change from the previous 7, new hizb memorized this month, and the count of students needing follow-up;
     - "my classes", each with a recorded-today state or its last session date;
     - a "needs follow-up" list;
     - a FAB to record a session.
   - **Parent:**
     - one card per child: hizb out of the riwaya's total, a progress bar, last session, last new memorization and attendance;
     - the latest notifications.
   - **Admin:**
     - totals: students, classes, sessions this week, attendance over 7 days;
     - classes with no session for 7 days or more;
     - pending invitations.
   - **Several roles:** someone who is both teacher and parent gets the teacher home plus a "my children" card. Admin plus teacher gets the teacher home plus an admin summary card. *(Builder's call.)*
5. **"Needs follow-up" rule:** a student in one of the teacher's classes who matches any of these:
   - absent in their last 2 recorded sessions;
   - no new memorization in the last 14 days, while attending;
   - a revision currently flagged weak (the existing `needsRevision.weak`).

   Each listed student shows the reason.
6. **Backend summary endpoint:** one read-only endpoint returning the home data for the caller's role(s) in the current institution. It follows the existing tenancy, authorization and error rules, and is added to the OpenAPI spec and the generated Dart client. It must be fast at the design scale: about 40 students per class, about 500 per institution, the same target as `session-template`, under 300 ms.
7. **Restyle every existing screen** with the tokens and components:
   - **auth:** login, register, forgot/reset password, verify email, accept invitation, offline;
   - **institutions:** list, create, members, settings;
   - **roster:** classes, class, student form;
   - **teaching:** record session, class overview, student progress;
   - **parents:** children, child, the student's parents;
   - **notifications.**

   Record session, student progress and class follow `screens.html` closely. The others get the same system without a dedicated mockup.
8. **Brand assets:**
   - Android adaptive app icon and a monochrome icon;
   - web favicon and PWA icons (`app/web/icons`, `manifest.json` theme color teal);
   - native splash for Android and web: teal background, white mark, the name under it on web;
   - the login screen header with the logo.
9. **States everywhere:** loading skeletons instead of bare spinners on lists, friendly empty states (no classes, no students, no sessions, no children linked) with the next action, and error states with retry. The offline banner and outbox behavior stay as they are, restyled.

## 4. Non-goals

- **No class timetable.** Classes have no schedule data. Cards say "recorded today" or "last session …", never "after Asr". Class times would be a separate feature.
- **No new features beyond the home summary:** no gamification, badges or streaks (direction C was not chosen).
- **No dark mode** in this milestone. Tokens are structured so it can be added later.
- **No HTML emails:** emails stay plain text, and the brand in emails is out of scope.
- **No iOS-specific assets.** The app ships Android and web, plus a macOS dev build that is left as is.
- **No change to the Arabic copy's meaning, the flows or the routes** other than `/` becoming the home. Strings stay in `app_ar.arb`; new strings are added there.

## 5. Anti-goals (a failure even if it "works")

- **Not RTL-native:** icons that point the wrong way, misaligned numbers, fractions that read backwards. "1 / 3" reverses inside RTL text, so use "1 من 3" or isolate numbers.
- **Slower in class:** recording a session must not get slower than today. Same or fewer taps, big touch targets (≥ 48 dp), usable one-handed.
- **Inconsistent:** a screen restyled by hand outside the token system, or hard-coded colors and sizes.
- **Broken behavior:** any existing test broken by a layout change and "fixed" by weakening it. Tests may change how they find widgets, never what they assert.
- **Decoration over readability:** low-contrast grey text, so body text must meet WCAG AA, or Quranic text set in the UI font. Surah names and ranges keep Amiri Quran.

## 6. Constraints

- **Stack:** Flutter 3.35.7 / Dart 3.9.2, Riverpod and go_router as today; Spring Boot 4.2.1 / Java 25 backend. Use the existing generated-client chain for the new endpoint (OpenAPI to the Dart client; `client-drift` CI must pass).
- **Fonts:** Arabic only, RTL. IBM Plex Sans Arabic for the UI, already bundled; Amiri Quran for Quranic text. Tajawal in the mockups is a stand-in. Keep IBM Plex Sans Arabic unless the builder shows a concrete reason to switch, with the license recorded.
- **Assets:** must be vector-sourced (SVG or painter) and committed. Raster icons are generated from the source; adding a dev-time icon generator package is fine.
- **Tests:** CI gates stay green — `./gradlew check`, `flutter analyze`, `flutter test`, client drift. New components get widget tests, and the summary endpoint gets service and integration tests, including tenancy isolation.
- **Release builds:** they keep working with `tools/prepare-firebase.sh` and the `env/firebase.*.json` dart-defines.
- **Deploy:** the redesigned web build and the new backend image deploy with the existing runbook (flowise-api `docs/DEPLOY.md`, section "schoolfollowup"; the app's `deploy/README.md`).

## 7. Approaches considered

1. **Own design system in the existing app (chosen).** Tokens, themed Material 3 and `lib/core/ui/` components; screens migrate in priority order. Most control and no new dependency; tests keep working. Costs the most screen-by-screen work.
2. **Ready-made Flutter UI kit** (shadcn_flutter, forui). It would look modern faster. Rejected: younger libraries with less proven RTL and Arabic support, a clash with the existing widget tests, and a costly lock-in.
3. **Figma design system first.** The most polished hand-off. Rejected: roughly doubles the time before anything shows in the app, and leaves two sources to keep in sync.

## 8. Suggested order (for the plan)

1. Tokens, theme and the logo widget, plus brand assets: icon, splash, favicon.
2. The `lib/core/ui/` components with widget tests.
3. The summary endpoint in the backend, then the client regeneration.
4. Role homes and the bottom navigation; `/` becomes the home.
5. The high-traffic screens: record session, student progress, class.
6. The remaining screens, plus empty, loading and error states.
7. A visual check on a phone (release APK) and on the web, then deploy.

## 9. Settled details (builder's calls after the review; the user may override)

- **Two data sources:**
  - **Teacher and admin parts:** institution-scoped, like every `/i/:iid` endpoint. They come from one new endpoint under the current institution, for example `GET /api/v1/institutions/{iid}/home`, with sections for the caller's teacher and admin roles there.
  - **Parent part:** global, like today's `/children` (`MyChildrenController`). It covers all the parent's children across institutions, with no institution parameter. It extends the existing my-children response, or adds a sibling endpoint, with last session, last new memorization and 30-day attendance per child.
  - **Unread badge:** the unread notification count comes with whichever call the home already makes.
- **What `/` shows:**
  - **Pure parent, with no institution membership:** the parent home. It replaces today's `/children` landing; `/children/:sid` stays.
  - **User with a current institution and a teacher or admin role there:** the teacher or admin home. Their children appear as a "أبنائي" card fed by the global parent data.
  - **Membership but no institution chosen:** the institution picker, as today, then the home.
  - **Redirects:** existing redirect rules for `from` and the public pages stay unchanged.
- **Navigation shell:**
  - **One `StatefulShellRoute`** with the bottom bar for top-level destinations only.
  - **Detail screens hide the bar:** class, record session, student, child, forms. Back returns to the tab.
  - **Multi-role users** get the union of tabs in a fixed order: الرئيسية · الحلقات (teacher or admin) · الأعضاء (admin) · الإشعارات · المزيد, with at most 5 tabs.
  - **Notifications:** the tab exists for every role, so it is also added for admins, with an unread badge.
- **Time windows:**
  - **Timezone:** all date windows use the **institution's timezone** (`institution.timezone`, as `ProgressService` already does), keyed on the **session date**, not the time it was recorded.
  - **Today** is that calendar day.
  - **Last 7 days** and **last 30 days** are rolling windows that include today. "Change from the previous 7" compares days 1–7 with days 8–14.
  - **This month** is the Gregorian calendar month. "Sessions this week" on the admin home means the last 7 days.
  - **Parent cards** use each child's institution's timezone.
- **Attendance and the follow-up rule:**
  - **Present:** PRESENT and LATE count as present.
  - **Absent:** ABSENT counts as absent.
  - **Excused:** EXCUSED is left out of both the numerator and the denominator of the attendance percentage, and never counts as absent.
  - **"Absent in the last 2 sessions"** means the student's own last two attendance records in that class are both ABSENT. A student with fewer than two records is never flagged for absence.
  - **"No new memorization in 14 days while attending":** at least one PRESENT or LATE record in the last 14 days, and no new-memorization Quran entry in that window. Students enrolled less than 14 days ago are skipped.
  - **The list** shows up to 5 students, each with one reason. A student matching several reasons shows the first, in this order: absence, weak revision, no new memorization. "عرض الكل" leads to the full list.
- **"Hizb" numbers:**
  - **"New hizb this month"** is the sum of the ayahs covered by new-memorization entries dated this month, converted to hizb with the riwaya's hizb sizes, rounded to one decimal. Re-memorizing an already memorized range doesn't count twice; use the materialized segments to count only newly covered ayahs. Baselines are excluded.
  - **"Hizb X out of 60"** is the existing student progress value; the 60-hizb map is the existing `HizbDto` list.
  - **Speed:** if a date-bounded count can't meet the 300 ms target from existing tables, a supporting index is fine. A stored summary is not, unless measured necessary.
- **Admin actions:**
  - **Rows:** a stale-class row opens the class page; the pending-invitations row opens the members page.
  - **FAB:** an admin who teaches nothing gets no record-session FAB. An admin who also teaches gets it for their own classes only, as recording rules already require.
- **Parent home notifications:** the latest 3, with "عرض الكل" leading to the notifications tab.

## 10. Left to the builder

- **Exact tokens:** the neutral greys, the warning and danger hues, the type scale steps and the elevation values, within direction B and WCAG AA.
- **Payload and path:** the summary endpoint's exact payload and path, and whether the per-role parts are one response or sections. Keep it one call per home load.
- **Attendance:** how the attendance percentage counts excused or late states, if the data distinguishes them. Document the rule.
- **Painter or SVG:** whether the logo is a `CustomPainter` or an SVG asset (with `flutter_svg`), and the icon and splash generation tooling.
- **Animations:** small transitions and progress fills are welcome, but none may slow down recording.
- **Generic screens:** how the screens without a mockup are laid out, using the same components.
