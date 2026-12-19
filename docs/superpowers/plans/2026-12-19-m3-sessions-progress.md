# Milestone 3: Sessions and Progress Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Teachers record class sessions (attendance, per-student notes, NEW and REVISION Quran ranges with ratings) through an idempotent API. Every student gets an accurate memorization state, and progress, history, session-template and class-overview endpoints are built on it.

**Architecture:**
- **Packages:** two new feature packages, `sessions` (subjects, rating scale, sessions, Quran entries) and `progress` (the state engine, progress queries, the range formatter).
- **State engine:** the engine and the progress calculator are pure Java over the in-memory `QuranStructure` (Milestone 1 rule). They replay a student's entries into `student_quran_segment` rows in the same transaction as the write.
- **Reads:** read endpoints compute from the stored segments, never by replaying history.

**Tech Stack:** Spring Boot 4.2.1, Java 25, Spring Data JPA, Liquibase formatted-SQL changesets, JUnit 5, AssertJ, Testcontainers.

**Spec:** `docs/superpowers/specs/2026-12-18-school-followup-design.md` (sections 5.4, 5.5, 6, 7 for the session-template contract, 9, 10, 11).

## Global Constraints

- **Carried from Milestones 1 and 2:**
  - Package root `org.schoolfollowup`, feature packages `<feature>.{api,domain,infra}`, API base `/api/v1`.
  - IDs come from `UuidV7.next()`, except that sessions and entries take client-generated IDs.
  - Problem responses: 400 `BadRequestException`, 401, 403 `AccessDeniedException`, 404 `NotFoundException`, 409 `ConflictException`.
  - `Locale.ROOT` for every case conversion. All "now" values come from the injected `Clock`.
  - "Today" is `LocalDate.now(clock.withZone(institution timezone))`.
- **Tenant routes:**
  - Every new route sits under `/api/v1/institutions/{iid}/…` and calls `TenantAccess` first. Foreign or unknown IDs answer **404**.
  - `TenantIsolationIT` fails the build for any tenant endpoint without a row, so **each task adds rows for its own endpoints**, with valid bodies and B's IDs, and keeps the B-unchanged snapshot passing (add the new B data to the snapshot).
- **Migrations:** schema changes are new Liquibase files `backend/src/main/resources/db/changelog/changes/NNN-<name>.sql` (formatted SQL, author `school-followup`), appended to `db.changelog-master.yaml`. `LiquibaseChangelogIT`'s expected ID list must be updated. Never edit 001–006, and put no `;` inside SQL comments.
- **Ranges:**
  - A range is `(riwaya, fromIdx, toIdx)`, inclusive, with 1 ≤ from ≤ to ≤ `ayahCount` of the riwaya.
  - Small division: `THUMN` for Warsh and `RUB` for Hafs (`Riwaya.smallDivision()`).
  - A student's riwaya is `student.riwaya ?? institution.defaultRiwaya`. `RangeSet` holds no riwaya, so keep the riwaya next to every set.
- **Default rating scale**, verbatim from the spec, rank and Arabic label:
  - 5 ممتاز: memorized
  - 4 جيد: memorized
  - 3 متوسط: memorized
  - 2 ضعيف: memorized, flags revision
  - 1 لم يحفظ: not memorized

  Colors, my call: 5 `#2E7D32`, 4 `#558B2F`, 3 `#F9A825`, 2 `#EF6C00`, 1 `#C62828`. Levels in use are archived, never deleted.
- **Built-in subjects** (`institution_id` null), code and Arabic name:
  - `QURAN` تحفيظ, kind `QURAN`
  - `LESSON` دروس, kind `GENERAL`
  - `SIRA` سيرة, kind `GENERAL`
- **Who records:**
  - An ADMIN records in any class.
  - A user with an ACTIVE membership that has the TEACHER role records only in classes where they are in `class_teacher`. A stale `class_teacher` row of a disabled or demoted teacher grants nothing.
  - Everyone else gets 403. Reads are open to any member.
- **Private notes** (`session_student.private_note`, `quran_entry.private_note`) appear in staff endpoints only. Parent endpoints come in Milestone 5.
- **Out of scope:** parents and notifications (Milestone 5), Flutter (Milestone 4), ayah-level mistakes (`quran_mistake`, not built).

## Review Focus

1. **A retried or reordered session upload.**
   - The same `PUT /sessions/{id}` sent twice leaves exactly one session, the same entries, the same `recordedAt` values and the same progress.
   - A session dated last week but uploaded today lands in its real place in the history.
   - Owner: Task 4.
2. **A failed attempt is not memorization.** A NEW entry rated لم يحفظ adds nothing to the memorized set. A REVISION rated ضعيف or لم يحفظ keeps the ayahs memorized but puts them on the needs-revision list. Owner: Task 3.
3. **Mixed riwayat in one class.** A Hafs student's ranges and percentages use Hafs numbering (6236 ayahs, `RUB` suggestions) next to Warsh classmates (6214, `THUMN`). Owner: Task 7.
4. **Wrong student or wrong class in a session body.** These are a student of another institution, a student not enrolled in that class on that date, an entry on an absent student, an entry outside the riwaya's range, and a rating level of another institution. Each gets 400 or 404 and writes nothing. Owner: Task 4.
5. **Deleting a session** removes its entries and rebuilds every affected student's state, so the progress drops back. Owner: Task 4.

---

### Task 1: Subjects, rating scale and the sessions schema

**Files:**
- Create: `db/changelog/changes/007-sessions.sql`, with these tables:
  - `subject` (spec §5.4, plus `UNIQUE(institution_id, code)`, and a partial unique on `code` where `institution_id is null`), seeded with the three built-ins;
  - `rating_scale_level`;
  - `session` (§5.4: `id` uuid PK with no default, `date` date, `created_at` and `updated_at` timestamptz);
  - `session_student` (PK `(session_id, student_id)`, FK `session_id` ON DELETE CASCADE);
  - `quran_entry` (§5.4 plus **`entry_date date not null`**, and FK `session_id` ON DELETE CASCADE);
  - `student_quran_segment` (§5.5, with dates named `memorized_on` and `last_revised_on` and typed `date`);
  - CHECKs for every enum;
  - CHECK `from_idx between 1 and to_idx`;
  - CHECK `kind = 'BASELINE'` ⇔ (`session_id is null` and `rating_level_id is null`);
  - indexes `quran_entry(student_id)`, `session(institution_id, class_id, date)` and `student_quran_segment(student_id)`;
  - a backfill that inserts the default scale for every existing institution.
- Create: `sessions/domain/{Subject, SubjectKind, RatingLevel, SubjectService, RatingScaleService, DefaultRatingScale}.java`, `sessions/infra/{SubjectRepository, RatingLevelRepository}.java`, `sessions/api/{SubjectController, RatingScaleController, SessionsDtos}.java`
- Modify: `tenancy/domain/InstitutionService.create` (calls `DefaultRatingScale.createFor(institutionId)`); `TenantIsolationIT`; `LiquibaseChangelogIT`
- Test: `sessions/api/SubjectIT.java`, `sessions/api/RatingScaleIT.java`

**Interfaces:**
- Produces:
  - `RatingLevel` entity with `id, institutionId, rank, labelAr, countsAsMemorized, flagsRevision, color, archived`.
  - `RatingScaleService.requireLevel(UUID iid, UUID levelId): RatingLevel`. It gives 404 when the level is foreign or unknown. Archived levels are allowed, since an existing entry may still use one.
  - `SubjectService.requireSubject(UUID iid, UUID subjectId): Subject`, covering built-ins and the institution's own subjects. Foreign or unknown gives 404.
  - Entities `Session`, `SessionStudent`, `QuranEntry` and `StudentQuranSegment` mapped in `sessions/domain` and `progress/domain`, with repositories in their packages. Later tasks fill in their behaviour.
- Endpoints:
  - `GET /subjects` (member): built-ins first, then the institution's own non-archived subjects.
  - `POST /subjects {nameAr, kind}` (admin) → 201, with code `CUSTOM_<n>`.
  - `PUT /subjects/{id} {nameAr}` (admin). A built-in → 400 "Built-in subjects cannot be changed".
  - `DELETE /subjects/{id}` (admin) archives it. A built-in → 400.
  - `GET /rating-scale?archived=false` (member) → levels by rank, descending.
  - `POST /rating-scale {rank, labelAr, countsAsMemorized, flagsRevision, color}` (admin) → 201.
  - `PUT /rating-scale/{id}` (admin) → same body.
  - `DELETE /rating-scale/{id}` (admin) → archive.
- Validation (400):
  - `labelAr` and `nameAr`: 1–100 characters after trimming;
  - `rank`: 1–10;
  - `color`: `^#[0-9A-Fa-f]{6}$`;
  - a duplicate rank among the non-archived levels → 409.

- [ ] **Step 1: Failing tests.**
  - `RatingScaleIT.newInstitutionGetsDefaultScale`: 5 levels, ranks 5..1, labels exactly as listed in Global Constraints. Only rank 1 has `countsAsMemorized=false`, and only rank 2 has `flagsRevision=true`.
  - `.archiveHidesFromDefaultList`.
  - `.duplicateRank409`.
  - `.teacherCannotEdit403`.
  - `SubjectIT.builtInsListedFirst`: codes are `QURAN, LESSON, SIRA`, with `QURAN` of kind `QURAN`.
  - `.customSubjectCrud`.
  - `.builtInImmutable400`.
  - `.foreignSubject404`.
  - `LiquibaseChangelogIT` expects `007-sessions`.
- [ ] **Step 2: Run** `./gradlew test --tests '*SubjectIT' --tests '*RatingScaleIT'`. Expected: FAIL.
- [ ] **Step 3: Implement.** Map every entity to the changeset (`ddl-auto: validate`). Add the isolation rows for the 8 new endpoints.
- [ ] **Step 4: Run** `./gradlew test`. Expected: all green.
- [ ] **Step 5: Commit** `feat(sessions): add subjects, rating scale and the sessions schema`.

### Task 2: Range formatter

**Files:**
- Create: `progress/domain/RangeFormatter.java`
- Create: `fixtures/range-format.json` at the repo root, shared with the Flutter mirror in Milestone 4. It holds an array of `{riwaya, unit, fromIdx, toIdx, expected}`.
- Test: `progress/domain/RangeFormatterTest.java`, which loads the fixture by path `../fixtures/range-format.json` relative to `backend/`.

**Interfaces:**
- Produces: `RangeFormatter.format(QuranStructure q, TrackingUnit unit, AyahRange r): String`. It is static and pure.
- The algorithm, in order:
  1. **Whole surahs.** Tried first when `unit == SURAH`, and third otherwise. If `r.from` is the first ayah of surah *a* and `r.to` the last ayah of surah *b*:
     - *a == b* → `سورة {a}`;
     - otherwise → `سورة {a} – سورة {b}`.
  2. **Whole divisions,** tried first when `unit != SURAH`.
     - Try `JUZ` only when `unit == JUZ`, then `HIZB`, then the small division.
     - Use the first kind whose boundaries contain both ends: `from` is a division start and `to` is a division end.
     - JUZ → `الجزء a` or `الجزء a–b`.
     - HIZB → `الحزب a` or `الحزب a–b`.
     - Small division, with label `الثمن` for THUMN and `الربع` for RUB, and its number taken within its hizb (1–8 or 1–4):
       - inside one hizb → `الحزب H، الثمن a` or `الحزب H، الثمن a–b`;
       - across hizbs → `الحزب H1 الثمن a – الحزب H2 الثمن b`.
  3. **Ayahs:**
     - inside one surah → `{name} a–b`, or `{name} a` when a single ayah;
     - otherwise → `{name1} a – {name2} b`.
- Surah names come from `SurahInfo.nameAr` (for example `الملك`, without `سورة`).
- Digits are Western. The range dash is `–` (U+2013), spaced in cross-unit forms and unspaced inside one unit. The comma is `،` (U+060C).

- [ ] **Step 1: Write the fixture and the failing test.** At least these cases, with the exact Warsh and Hafs indices worked out from the CSVs:
  - Al-Mulk whole as SURAH → `سورة الملك`.
  - Al-Mulk..An-Nas as SURAH → `سورة الملك – سورة الناس`.
  - Warsh hizb 59 thumns 3–8 as SMALL → `الحزب 59، الثمن 3–8`.
  - Warsh hizb 60 whole as SMALL → `الحزب 60` (hizb wins over small).
  - A Hafs single rub' → `الحزب H، الربع n`.
  - Juz 30 as JUZ → `الجزء 30`, and the same range as HIZB → `الحزب 59–60`.
  - Al-Mulk 1 – Al-Qalam 15 → `الملك 1 – القلم 15`.
  - Al-Baqara 1–5 → `البقرة 1–5`.
  - A single ayah → `الفاتحة 1`.
  - The parameterized test asserts `format(...)` equals `expected` for every fixture row.
- [ ] **Step 2: Run** `./gradlew test --tests '*RangeFormatterTest'`. Expected: FAIL.
- [ ] **Step 3: Implement.** Use `QuranStructure.divisions`, `divisionContaining`, `refOf` and `surah(n)`.
- [ ] **Step 4: Run.** Expected: PASS.
- [ ] **Step 5: Commit** `feat(progress): format ayah ranges in the student's tracking unit`.

### Task 3: State engine and progress calculator (pure)

**Files:**
- Create: `progress/domain/{EntryEvent, SegmentState, StateBuilder, Progress, ProgressCalculator, RevisionItem, HizbStatus}.java`
- Test: `progress/domain/StateBuilderTest.java`, `progress/domain/ProgressCalculatorTest.java`

**Interfaces:**
- Produces:
  - `record EntryEvent(UUID entryId, EntryKind kind, int fromIdx, int toIdx, LocalDate entryDate, Instant recordedAt, UUID ratingLevelId, boolean countsAsMemorized, boolean flagsRevision)`. `progress/domain/EntryKind` (create it in this task) is `NEW`, `REVISION` or `BASELINE`, and the `quran_entry` entity maps its `kind` column to it.
  - `record SegmentState(int fromIdx, int toIdx, LocalDate memorizedOn, LocalDate lastRevisedOn, UUID lastRatingLevelId, boolean lastFlagsRevision, UUID lastEntryId)`.
  - `StateBuilder.build(QuranStructure q, List<EntryEvent> events): List<SegmentState>`.
  - `ProgressCalculator.compute(QuranStructure q, List<SegmentState> segs, List<EntryEvent> newestNewFirst, Direction dir, TrackingUnit unit, AyahRange target /*nullable*/, LocalDate today, int revisionIntervalDays): Progress`.
  - `record Progress(RangeSet memorized, double percent, Double targetPercent, AyahRange reached, AyahRange nextNew, List<RevisionItem> needsRevision, List<HizbStatus> hizbs)`. `reached` and `nextNew` may be null.
  - `record RevisionItem(AyahRange range, LocalDate since, boolean weak)`.
  - `record HizbStatus(int number, double memorizedFraction, boolean needsRevision)`.
- **StateBuilder replay.** Sort the events by `(entryDate, recordedAt, entryId)`. Track per-ayah arrays of size `ayahCount + 1`, then for each event:
  - **BASELINE:** every ayah in range becomes memorized. `memorizedOn = entryDate` if not already memorized. `lastRating = null`, `lastFlagsRevision = false`, `lastEntry = entryId`.
  - **NEW with `countsAsMemorized`:**
    - ayahs not yet memorized become memorized with `memorizedOn = entryDate`;
    - ayahs already memorized get `lastRevisedOn = entryDate`;
    - for all of them, `lastRating = level`, `lastFlagsRevision = flagsRevision` and `lastEntry = entryId`.
  - **NEW without `countsAsMemorized`:** no change.
  - **REVISION:** only ayahs already memorized change: `lastRevisedOn = entryDate`, `lastRating = level`, `lastFlagsRevision = flagsRevision || !countsAsMemorized`, `lastEntry = entryId`. Ayahs not memorized are ignored.
  - **Output:** merge consecutive memorized ayahs whose (`memorizedOn`, `lastRevisedOn`, `lastRatingLevelId`, `lastFlagsRevision`, `lastEntryId`) are equal into one `SegmentState`, ordered by index.
- **ProgressCalculator:**
  - **Percentages.** `percent = memorized.weight(q)`, in 0..1. `targetPercent = memorized.intersect(target).weight / weight(target)`, or null when there is no target.
  - **`reached`:** the range of the newest NEW event with `countsAsMemorized`, else null.
  - **`nextNew`:**
    - Order the small divisions by number, ascending for FORWARD and descending for BACKWARD.
    - Keep only divisions that intersect the target when a target is set.
    - Take the first division not fully memorized. The suggestion is the first contiguous not-memorized range inside it, clipped to the target.
    - Null when everything is memorized.
  - **`needsRevision`:**
    - A segment is due when `today - coalesce(lastRevisedOn, memorizedOn) > revisionIntervalDays`. It is weak when `lastFlagsRevision`.
    - Group by tracking unit: SURAH → surahs; JUZ → juz; HIZB → hizb; SMALL and CUSTOM → the small division.
    - One `RevisionItem` per unit containing needing ayahs. Its range runs from the first to the last needing ayah inside that unit. `since` is the oldest `coalesce(lastRevisedOn, memorizedOn)` among them, and `weak` is true if any is weak.
    - Order: weak first, then oldest `since`, then index.
  - **`hizbs`:** 60 entries; `memorizedFraction` is the memorized ayahs / ayahs in the hizb, and `needsRevision` is true when any ayah in the hizb is due or weak.

- [ ] **Step 1: Failing tests** (Warsh structure loaded through `QuranCsvLoader` from the classpath CSVs):
  - `StateBuilderTest.newMemorizedAddsSegment`.
  - `.failedNewAddsNothing` (rank-1 level, `countsAsMemorized=false`).
  - `.revisionUpdatesOnlyMemorizedAyahs`.
  - `.failedRevisionKeepsMemorizedButFlags`.
  - `.baselineThenNew`.
  - `.replayOrderIsByDateNotUploadOrder`: an event dated 10 Dec but recorded on 19 Dec sorts before one dated 12 Dec.
  - `.segmentsSplitWhereHistoryDiffers`: one NEW over 1–20, then a REVISION over 5–10, gives three segments 1–4, 5–10 and 11–20.
  - `.emptyHistoryEmptyState`.
  - `ProgressCalculatorTest.percentOfWholeQuranIsOneWhenAllMemorized`.
  - `.backwardSuggestsLastSmallDivisionFirst`: an empty Warsh state, BACKWARD → thumn 480's range.
  - `.forwardSuggestsFirst` → thumn 1.
  - `.suggestionSkipsMemorizedAndFillsGap`.
  - `.suggestionClippedToTarget`.
  - `.dueAfterInterval`: day 14 not due, day 15 due, with an interval of 14.
  - `.weakComesFirst`.
  - `.groupedByHizbUnit`.
  - `.hizbMapHas60`.
  - `.hafsUsesRub`: a Hafs structure, FORWARD → rub' 1.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(progress): replay Quran entries into memorization state and compute progress`.

### Task 4: Recording sessions

**Files:**
- Create: `sessions/domain/{SessionService, SessionCommand, Attendance}.java` (entry kinds use `progress/domain/EntryKind` from Task 3), `sessions/infra/{SessionRepository, SessionStudentRepository, QuranEntryRepository}.java`, `sessions/api/{SessionController, SessionDtos}.java`, `progress/domain/StudentStateService.java`, `progress/infra/SegmentRepository.java`
- Modify: `TenantIsolationIT`
- Test: `sessions/api/SessionIT.java`

**Interfaces:**
- Consumes: `StateBuilder` (Task 3), `RatingScaleService.requireLevel` and `SubjectService.requireSubject` (Task 1), `ClassService` (Milestone 2), and the student/enrollment repositories.
- Produces:
  - `StudentStateService.rebuild(UUID iid, Collection<UUID> studentIds)`:
    1. Locks the student rows `FOR UPDATE` in ascending ID order.
    2. Loads all their entries (one query) and the levels (one query).
    3. Runs `StateBuilder` per student with the student's effective riwaya, ignoring entries of any other riwaya.
    4. Deletes and inserts the `student_quran_segment` rows.

    It must be called inside the writer's transaction. Task 5 uses it too.
  - `SessionService.requireCanRecord(Caller caller, UUID classId)`: the Global Constraints rule, else `AccessDeniedException`.
- Endpoints (under `/api/v1/institutions/{iid}`):
  - **`PUT /sessions/{id}`** with body:

    ```json
    {"classId", "subjectId", "date": "yyyy-MM-dd", "note",
     "students": [{"studentId", "attendance": "PRESENT|ABSENT|LATE|EXCUSED", "teacherNote", "privateNote",
       "entries": [{"id", "kind": "NEW|REVISION", "fromIdx", "toIdx", "ratingLevelId", "mistakesNote", "privateNote"}]}]}
    ```

    It answers 200 with the stored session (the same shape as GET) and works as an upsert:
    - **Concurrency:** take `pg_advisory_xact_lock` on the session ID first, so concurrent PUTs of one ID serialise.
    - **Existing session in another institution** → 404.
    - **Existing session in this institution:** the caller must be able to record in both the old class and the new one. The roster rows and entries are replaced: delete, then insert.
      - An entry ID that existed in this session keeps its `recordedAt` and `recordedBy`.
      - An entry ID that exists in another session or for another student → 409 "Entry id already used".
    - **`entryDate` and riwaya:** every entry gets `entryDate = session date`, and its riwaya is the student's effective riwaya.
    - **Rebuild:** for the union of the students before and after the change.
    - **Validation** (400, nothing written):
      - `date` after the institution's today, or unparseable;
      - a duplicate `studentId` in the body;
      - a student not enrolled in the class on `date` (enrollment semantics from Milestone 2);
      - entries on ABSENT or EXCUSED;
      - entries when the subject kind is GENERAL;
      - a range out of bounds or `from > to`;
      - a missing `ratingLevelId`;
      - kind BASELINE;
      - notes over 2000 characters;
      - a duplicate entry ID inside the body.
    - **Foreign references** (class, subject, student, level) → 404.
  - **`GET /sessions/{id}`** (member) → the full session, private notes included.
  - **`GET /sessions?classId=&from=&to=`** (member): newest first, at most 200. Each item is `{id, classId, subjectId, teacherId, date, note, presentCount, absentCount, entryCount}`.
  - **`DELETE /sessions/{id}`** (admin, or a teacher who can record in its class) → 204. Rebuilds the affected students. An unknown or foreign session → 404.

- [ ] **Step 1: Failing tests in `SessionIT`.** All of them seed through the API, using a class with an assigned teacher and two Warsh students.
  - `recordNewRaisesProgress`: a NEW over a whole thumn rated ممتاز gives the student segments covering it (check through the repository until Task 6 adds the endpoint).
  - `putIsIdempotent`: the same body twice → one session, the same entry count, unchanged `recordedAt`.
  - `editReplacesEntries`: the second PUT drops one entry, and the segments shrink.
  - `lateUploadReplaysInDateOrder`: upload the session of day 2 before the one of day 1. The final segments equal those from uploading in date order.
  - `absentWithEntries400`.
  - `studentNotInClass400`.
  - `foreignStudent404`.
  - `foreignRatingLevel404`.
  - `generalSubjectRejectsEntries400`.
  - `futureDate400`.
  - `rangeOutOfBounds400`: Warsh `toIdx` 6215.
  - `entryIdUsedElsewhere409`.
  - `unassignedTeacher403`.
  - `disabledTeacherWithStaleAssignment403`.
  - `deleteRebuilds`.
  - `listFiltersByClassAndDates`.
  - `sessionIdOfOtherInstitution404`: a PUT with B's session ID under A.
  - Add the 4 endpoints to the isolation table.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** `./gradlew test` → all green.
- [ ] **Step 5: Commit** `feat(sessions): record sessions idempotently and rebuild student state`.

### Task 5: Baseline and riwaya-change guard

**Files:**
- Modify: `sessions/domain/SessionService` (or create `sessions/domain/BaselineService.java`), `roster/domain/StudentService.update`, `tenancy/domain/InstitutionService.update`, `roster/api/StudentController` (the baseline route)
- Test: `sessions/api/BaselineIT.java`, plus additions in `StudentIT` and `InstitutionIT`

**Interfaces:**
- Endpoint: `POST /api/v1/institutions/{iid}/students/{sid}/baseline {date?, ranges: [{fromIdx, toIdx}]}` (admin or teacher) → 200 `{ranges}`.
  - It **replaces** all of the student's BASELINE entries: they are deleted, then one entry per range is inserted, with `entryDate = date`, defaulting to today and never in the future.
  - Then it rebuilds the student's state. An empty list clears the baseline.
  - Ranges are validated as in Task 4, and an inactive student → 400.
- Guard: a riwaya change once Quran entries exist.
  - `StudentService.update` changing the effective riwaya of a student who has any `quran_entry` → 400 "Riwaya cannot change after Quran entries are recorded".
  - `InstitutionService.update` changing `defaultRiwaya` while any student without their own riwaya has entries → 400 "Default riwaya cannot change while students using it have Quran entries".

- [ ] **Step 1: Failing tests.**
  - `BaselineIT.baselineMarksMemorized`.
  - `.replaceNotAppend`.
  - `.emptyClears`.
  - `.futureDate400`.
  - `.inactiveStudent400`.
  - `.foreignStudent404`.
  - `StudentIT.riwayaLockedAfterEntries`.
  - `InstitutionIT.defaultRiwayaLockedWhenUsedByStudentsWithEntries`.
  - Add the isolation row.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** `./gradlew test` → green.
- [ ] **Step 5: Commit** `feat(sessions): add baseline entries and lock riwaya once entries exist`.

### Task 6: Progress and history endpoints

**Files:**
- Create: `progress/domain/ProgressService.java`, `progress/api/{ProgressController, ProgressDtos}.java`
- Test: `progress/api/ProgressIT.java`

**Interfaces:**
- Consumes: `ProgressCalculator`, `RangeFormatter`, `SegmentRepository`, `QuranEntryRepository`, `QuranReference`.
- Produces: `ProgressService.forStudents(Institution inst, List<Student> students): Map<UUID, Progress>`. It runs batched: one query for segments and one for the latest NEW entries. Task 7 reuses it.
- Endpoints:
  - **`GET /students/{sid}/progress`** (member) →

    ```json
    {"studentId", "riwaya", "direction", "trackingUnit", "percent", "targetPercent",
     "reached": {"fromIdx", "toIdx", "label"} | null,
     "nextNew": {"fromIdx", "toIdx", "label"} | null,
     "needsRevision": [{"fromIdx", "toIdx", "label", "since", "weak"}],
     "hizbs": [{"number", "memorizedFraction", "needsRevision"}],
     "memorized": [{"fromIdx", "toIdx"}]}
    ```

    - `percent` and `targetPercent` are rounded to 4 decimals.
    - Labels use `RangeFormatter` in the student's unit.
  - **`GET /students/{sid}/history?from=&to=`** (member) →

    ```json
    {"entries": [{"id", "kind", "fromIdx", "toIdx", "label", "date", "ratingLevelId", "ratingLabel",
                  "mistakesNote", "privateNote", "sessionId"}],
     "attendance": [{"sessionId", "date", "classId", "subjectId", "attendance", "teacherNote", "privateNote"}]}
    ```

    Both lists are newest first and capped at 500.

- [ ] **Step 1: Failing tests in `ProgressIT`,** using sessions recorded through the API:
  - `progressAfterSessions`: the percent equals the hand-computed weight of the recorded thumns. `nextNew` is the following thumn for BACKWARD. `reached.label` is the formatter's label.
  - `failedNewNotCounted`.
  - `revisionDueAfterInterval`: the institution's `revisionIntervalDays=1` and entries dated 3 days ago.
  - `targetPercentWithTarget`.
  - `historyNewestFirstWithAttendance`.
  - `hafsStudentUsesRub`.
  - Add the 2 isolation rows.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** `./gradlew test` → green.
- [ ] **Step 5: Commit** `feat(progress): serve student progress and history`.

### Task 7: Session template and class overview

**Files:**
- Create: `progress/api/ClassProgressController.java`, `progress/domain/ClassProgressService.java`
- Modify: `application.yml` test profile, or a test property, to enable `hibernate.generate_statistics` for the query-count test only
- Test: `progress/api/ClassProgressIT.java`

**Interfaces:**
- Consumes: `ProgressService.forStudents` (Task 6), `SessionService.requireCanRecord` (Task 4).
- Endpoints:
  - **`GET /classes/{cid}/session-template?subject=&date=`**:
    - Access: anyone who can record in the class (Task 4 rule). `subject` is a subject ID and is required. `date` defaults to today.
    - Returns:

      ```json
      {"classId", "subjectId", "date", "existingSessionIds": [...],
       "students": [{"studentId", "firstName", "lastName", "riwaya",
                     "suggestedNew": {"fromIdx", "toIdx", "label"} | null,
                     "suggestedRevision": {"fromIdx", "toIdx", "label"} | null}]}
      ```

    - `students` are those enrolled in the class on `date`, ordered by last and first name.
    - `suggestedNew` is `Progress.nextNew`, and `suggestedRevision` is the first `needsRevision` item.
    - For a GENERAL subject, both suggestions are null.
    - `existingSessionIds` lists the sessions of that class, subject and date, so the app can reopen one instead of creating a duplicate.
  - **`GET /classes/{cid}/overview`** (member) → one entry per enrolled student today:

    ```json
    [{"studentId", "firstName", "lastName", "riwaya", "percent",
      "reached": {"label"} | null,
      "lastResult": {"date", "ratingLabel", "kind"} | null,
      "attendanceStreak", "absentStreak", "needsRevisionCount"}]
    ```

    - `attendanceStreak` is the count of the class's most recent sessions in which the student was PRESENT or LATE. It counts back from the newest session and stops at the first other value or a session without the student.
    - `absentStreak` is the same count for ABSENT.
- Performance: both endpoints use a constant number of SQL statements, whatever the number of students.

- [ ] **Step 1: Failing tests.**
  - `ClassProgressIT.templateSuggestsPerStudent`.
  - `.templateListsExistingSessions`.
  - `.generalSubjectNoSuggestions`.
  - `.mixedRiwayatClass`: a Hafs and a Warsh student get suggestions in their own numbering.
  - `.movedStudentAppearsOnlyInCurrentClass`.
  - `.overviewStreaks`.
  - `.queryCountIndependentOfClassSize`: the prepared-statement count of the template for 5 students equals the count for 40 students, each with 30 entries.
  - `.unassignedTeacherTemplate403`.
  - Add the 2 isolation rows.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** `./gradlew test` → green.
- [ ] **Step 5: Commit** `feat(progress): add session template and class overview`.

### Task 8: End-to-end flow, follow-ups and docs

**Files:**
- Test: `progress/api/MemorizationJourneyIT.java`
- Modify:
  - `roster/domain/ClassGroup` (teacher IDs no longer EAGER per row in lists: batch-load the `class_teacher` rows for the listed classes in one query);
  - `roster/domain/ClassService.saveChecked` (map only the `class_group_active_name_uq` violation to 409; rethrow others);
  - `README.md` (a short "Recording sessions" API walkthrough: subjects, template, PUT session, progress).

- [ ] **Step 1: Write `MemorizationJourneyIT`.** A BACKWARD Warsh student with a baseline over hizb 60 goes through:
  1. 3 sessions, one per day, each a NEW on the suggested thumn rated ممتاز;
  2. a REVISION rated ضعيف;
  3. a NEW rated لم يحفظ;
  4. a deletion of the middle session.

  After each step, assert the progress fields (`percent`, `nextNew.label`, `needsRevision` and `reached`) and that the template's `suggestedNew` matches `nextNew`. Then add `ClassIT.listUsesConstantQueries` (the same statement-count technique as Task 7) and `ClassIT.otherIntegrityErrorsAre500NotConflict`, using a probe that violates a different constraint through the repository.
- [ ] **Step 2: Run** → it should pass, apart from the two `ClassIT` follow-up tests; fix those.
- [ ] **Step 3: Update the README.** **Step 4: Run** `./gradlew test` → green.
- [ ] **Step 5: Commit** `test(progress): cover a full memorization journey and tidy class queries`.
