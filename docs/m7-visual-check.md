# Milestone 7: visual check

This is a walkthrough of the design-system milestone on an Android emulator (API 35, debug build) and on the web (local build). Both ran against a local backend from this branch with seed data: one mosque, an admin who also teaches, a second teacher, a parent, two classes and 7 recorded sessions.

| Screen | Role | Result |
|---|---|---|
| Login (brand band, card, Google button on web in Arabic) | all | OK after fixes. The band is now anchored at the top and the GIS button reads «المواصلة باستخدام Google». |
| Institution picker (first sign-in, none chosen) | admin/teacher | OK, matches spec §9. |
| Teacher home (KPIs, my classes, follow-up, admin summary, «أبنائي», outbox badge, FAB) | admin+teacher | OK. Follow-up flags محمد (absent twice) and يوسف (no new memorization in 14 days). The stale-classes row is hidden at 0. |
| Class page (averages, ranked students, sessions tab) | teacher | OK. The class average reads «0.6 حزب» after the plural fix. |
| Student progress (total, hizb map, legend, recent sessions) | teacher | OK. The legend matches the cells, and recent sessions use relative dates. |
| Record session (filters, attendance, ratings, sticky save «حفظ الحصة · n من m») | teacher | OK. Saving updates the home to «تمّ اليوم», «1 من 1». |
| Classes, members, notifications, more tabs | admin+teacher | OK. «تحديد الكل كمقروء» only shows when something is unread, and sign-out has no chevron. |
| More → institutions → members | admin | OK, no shell crash (final-review fix). |
| Sign out, then sign in as another user | parent | Lands on the home tab (walkthrough fix). Protected deep links still return after sign-in. |
| Parent home (child cards, last memorization line, latest notifications, unread badge) | parent | OK. The last memorization has its own line in Amiri Quran. |
| Web, wide window | admin+teacher | Content is centered at a 720 px maximum width. |

Timing: the institution home answered with a median of 52–58 ms locally (`HomeTimingIT`). In production (v0.2.1, 2026-12-21) the first two requests averaged 182 ms on the server: about 305 ms for the slower one and 59 ms for the other. Two requests are only a first reading; `/me/home` (parents) has no production reading yet.
