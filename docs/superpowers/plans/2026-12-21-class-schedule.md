# Class Schedule Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development or superpowers:executing-plans. Steps use checkboxes. TDD: each test first, seen failing, then code. Commit per task.

**Goal:** Weekly class slots by clock or prayer, with prayer hours calculated from the institution's wilaya, on class page, teacher home and parent home.
**Architecture:** new backend package `schedule` (slots, prayer hours, occurrences). Server sends codes and hours; the app writes the words.
**Tech stack:** Spring Boot 4.2.1 / Java 25, Liquibase, `com.batoulapps.adhan:adhan:1.2.1`; Flutter 3.35.7, generated client.
**Spec:** [design](../specs/2026-12-21-class-schedule-design.md)

## Global constraints

- Start only after `feat/multi-language` is on main; rebase this branch first. Every new string goes into `app_ar.arb` and `app_en.arb`.
- «حلقة» only. Design tokens only (guard test). Times 24 h, direction-isolated.
- Prayers: FAJR, DHUHR, ASR, MAGHRIB, ISHA. Angles 18°/17°, Asr shadow 1. Corrections −15..15 min. Max 14 slots.
- Weekday 1–7 = ISO Monday–Sunday in data; shown Sunday→Saturday.
- Admin edits; other roles 403; other institution as existing tenancy rules.
- No secrets, no AI mention in commits. No push/PR without OK. Local backend on 8090.

## Review focus

- Old app saves class name or institution settings → schedule, wilaya, corrections survive. (T2, T1)
- Server in Europe/Berlin, institution in Africa/Algiers, near midnight → right "today" and next slot. (T3)
- One slot a week, today → next slot is today, not in 7 days. (T3)
- Class without slots → homes exactly as now. (T3, T5)
- 14 slots or long prayer text at 360 dp → no overflow. (T5)

## Tasks

### Task 1: Wilaya and prayer hours (backend)

Files: `backend/build.gradle.kts` , changeset `014-prayer-settings.sql` + master, `resources/geo/wilayas.csv` (`code,name_ar,name_latin,lat,lon`), `schedule/domain/{Prayer,Wilayas,PrayerHours}.java`, `tenancy/domain/Institution.java`, `schedule/api/PrayerSettingsController.java`.

Produces:
- `record PrayerSettings(@Nullable String wilaya, Map<Prayer,Integer> corrections)`
- `PrayerHours.at(PrayerSettings s, ZoneId zone, LocalDate day, Prayer p): Optional<LocalTime>` (empty without wilaya)
- `GET /api/v1/wilayas`; `GET|PUT /api/v1/institutions/{iid}/prayer-settings`

- [x] Wilaya list: `geoalgeria` 2.7.0 `data/csv/wilayas.csv` (69 rows, codes as two digits). Record source, MIT and the ODbL credit "© OpenStreetMap contributors" (wilayas 7, 16, 25, 32, 52, 61) in `docs/prayer-hours.md`.
- [x] `PrayerHoursTest` against `fixtures/prayer-hours.csv`, 2026-02-19, the Ministry's announced times (imsak = Fajr − 10 min), within 2 min. Fajr/Maghrib: Algiers 06:06/18:36, Oran 06:20/18:52, Constantine 05:51/18:22, Adrar 06:17/18:59, Tamanrasset 05:52/18:40, Tindouf 06:49/19:30. Raw Maghrib is 3–4 min early: add a fixed 3 or 4 min after sunset, whichever has the smaller largest error. Never copy expected values from the library. Miss > 2 min → stop, report.
- [x] Sanity test, not an official check: Dhuhr < Asr < Maghrib < Isha for all 69 wilayas on both solstices.
- [x] Tests: correction +5 shifts 5 min; no wilaya → empty; unknown wilaya or correction 16 → 400; teacher PUT → 403; institution PUT keeps wilaya.
- [x] Implement; `./gradlew check`; commit.

### Task 2: Slots (backend)

Files: changeset `015-class-slot.sql` (`class_slot`), `schedule/domain/{ClassSlot,ScheduleService}.java`, `schedule/infra/ClassSlotRepository.java`, `schedule/api/{ScheduleController,ScheduleDtos}.java`, `roster/api/ClassDtos.java`.

Produces:
- `record Point(@Nullable LocalTime time, @Nullable Prayer prayer)` (exactly one)
- `record Slot(int weekday, Point start, @Nullable Point end)`
- `ScheduleService.replace(UUID iid, UUID cid, List<Slot>)`, `.slotsOf(Collection<UUID> classIds): Map<UUID, List<Slot>>` (one query)
- `PUT …/classes/{cid}/schedule`; `ClassResponse.schedule: List<SlotDto>`

- [x] `ScheduleIT`: set, replace, clear with `[]`; 403 teacher; other institution's class 404; archived 400; class rename keeps slots.
- [x] Validation, all 400: both or neither in a point; clock 19:00→18:00; ISHA→MAGHRIB; duplicate; 15 slots; weekday 8. Mixed clock/prayer accepted.
- [x] Implement; check; commit.

### Task 3: Occurrences and homes (backend)

Files: `schedule/domain/Occurrences.java`, `home/domain/{StaffHome,StaffHomeService,ParentHome,ParentHomeService}.java`, `home/api/{HomeDtos,HomeController}.java`, `parents/domain/MyChildrenService.java` (`ChildOverview.classId`).

Produces:
- `record Occurrence(LocalDate date, Slot slot, @Nullable LocalTime startsAt, @Nullable LocalTime endsAt)`
- `Occurrences.today(slots, settings, zone, today): List<Occurrence>`, `.next(…): Optional<Occurrence>` (today included)
- `HomeClassDto.today: List<OccurrenceDto>`, `.next`; `ClassResponse.schedule[].next`; `ChildCardDto.nextClass`; `TeacherHome.expectedTodayCount`
- Sort: calculated hour, else nominal 05:00 / 12:30 / 15:45 / 18:45 / 20:15

- [x] `OccurrencesTest`: mixed order, two slots one day, week wrap, today included, no wilaya → null hours but sorted.
- [x] `HomeIT`, `ParentHomeIT`, `HomeTimezoneIT`: today's classes first; expected count = on today ∪ no schedule ∪ recorded; no slots → order and fields as now.
- [x] `HomeTimingIT` still within bound with slots; query count does not grow per class.
- [x] Export contract, `tools/gen-api-client.sh`, `./gradlew check`; commit.

### Task 4: Settings and schedule editing (app)

Files: `features/institutions/presentation/settings_page.dart`, new `prayer_settings_card.dart`; `features/roster/presentation/{class_page,schedule_card,schedule_sheet}.dart`; repositories; both ARBs.

Produces: `String slotLine(SlotDto s, AppLocalizations l)` in `core/ui/format_slot.dart` → «من بعد المغرب إلى العشاء», «من 18:00 إلى 19:00», «بعد الفجر».

- [x] `format_slot_test` for the three lines above, a mixed one, and English.
- [x] Card tests: slots Sunday→Saturday with hours; empty admin → «لم تُحدَّد المواعيد» + «إضافة»; empty teacher → no card; no wilaya, admin → «حدِّد الولاية لعرض أوقات الصلاة» opening settings.
- [x] Sheet tests: add, remove, clock and prayer, end cleared, server 400 shown, 48 dp targets.
- [x] Settings tests: pick wilaya by search, corrections stepper, save.
- [x] Implement; `flutter analyze`, `flutter test`; commit.

### Task 5: Homes (app)

Files: `features/home/presentation/{teacher_home,parent_home}.dart`, both ARBs.

- [x] Teacher tests, the spec's table row by row; KPI out of `expectedTodayCount`; zero → «لا حلقات اليوم».
- [x] Parent test: «الحلقة القادمة: الأحد بعد المغرب (17:35)»; no slot → no line; 360 dp no overflow.
- [x] Implement; analyze, test; commit.

### Task 6: Verify

- [x] Fresh whole-branch review; one fix wave.
- [x] 0.3.0 web app (same generated client as the APK) against the new backend: sign in and home; old-style class and institution saves keep the schedule and wilaya. 0.3.0 server on the migrated database, with the new app: homes render.
- [x] Walk the three screens and settings, both languages, web + `M7_Walkthrough`.
- [ ] Ask before push/PR.

## Unresolved questions

- Dhuhr, Asr, Isha and other seasons against an official timetable: the Ministry's site was down on 2026-12-21. Must be closed before release.
