# Milestone 1 — Foundations Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A running backend skeleton with Warsh and Hafs Quran reference data. The data is validated, seeded into PostgreSQL and served over the API. It comes with the ayah-range math that every later milestone builds on.

**Architecture:** This milestone builds the monorepo with Docker Compose (Postgres and Mailpit). It adds a Spring Boot 4 modular monolith in `/backend`, organized by feature package. The Quran reference data lives as CSV files checked into resources. A pure-Java `QuranStructure` loads them and is validated on startup and in tests. A Flyway Java migration seeds them into tables. Range math (`AyahRange`, `RangeSet`) is pure Java with no dependency on Spring.

**Tech Stack:** Java 25, Spring Boot 4.2.x, Gradle 9 (Kotlin DSL, wrapper), Spring Web MVC, Spring Data JPA, Flyway, PostgreSQL 17, springdoc-openapi, JUnit 5, AssertJ, Testcontainers (`@ServiceConnection`).

**Spec:** `docs/superpowers/specs/2026-12-18-school-followup-design.md` (sections 2, 4, 5.1, 6, 9, 10).

## Global Constraints

- Java package root: `org.schoolfollowup`. Gradle group: `org.schoolfollowup`. Artifact: `backend`.
- Feature packages: `org.schoolfollowup.<feature>.{api,domain,infra}`. Only `quran` and `common` exist in this milestone.
- IDs are UUID v7 (this doesn't apply to reference data, which uses natural keys).
- Ayah global index: 1-based and contiguous within a riwaya. Warsh is 1..6214 and Hafs is 1..6236. Ranges are inclusive `(from, to)`.
- Riwaya codes: `WARSH` and `HAFS`. Smallest division: `THUMN` for Warsh (480 of them) and `RUB` for Hafs (240 of them). Both riwayat have `JUZ` (30) and `HIZB` (60).
- API base path: `/api/v1`. OpenAPI UI: `/swagger-ui`.
- Default institution timezone constant: `Africa/Algiers` (this is only declared here, nothing uses it yet).
- Warsh thumn data: if no trustworthy source is found, **stop and report to the user**. Never invent or interpolate boundaries.
- Git:
  - Branches are `feat/…`, `fix/…`, `chore/…` or `docs/…`, never `claude/…`.
  - Commit messages carry no `Co-Authored-By` or "Generated with" lines.
  - Commits are small and use Conventional Commit prefixes.

## Review Focus

1. **An unknown riwaya in the URL** (`/api/v1/quran/foo/structure`, or lowercase `warsh`). Unknown → 404 JSON problem response, never 500. The code is matched case-insensitively. *(Task 6)*
2. **Adjacent or overlapping ranges.** Adding 1–5 and 6–10 must give a single range 1–10, not two. Subtracting a middle part splits a range. *(Task 4)*
3. **Invalid ranges.** `from > to`, `from < 1`, and `to > ayahCount` are rejected with `IllegalArgumentException` when built or used against a structure. They are never silently clamped. *(Tasks 3, 4)*
4. **Boundary ayahs.** The division containing ayah 1 or the last ayah is the first or last division. Al-Fatiha has 7 ayahs in both riwayat. Al-Baqara has 285 in Warsh and 286 in Hafs. *(Task 3)*
5. **Messy CSV files.** A UTF-8 BOM, CRLF line endings, a trailing blank line, or a header row must all load identically. *(Task 3)*

---

### Task 1: Monorepo and backend skeleton

**Files:**
- Create: `docker-compose.yml`, `README.md`, `.gitignore` (extend), `.editorconfig`
- Create: `backend/` via Spring Initializr (`build.gradle.kts`, `settings.gradle.kts`, wrapper, `src/main/java/org/schoolfollowup/SchoolFollowupApplication.java`)
- Create: `backend/src/main/resources/application.yml`
- Create: `backend/src/test/java/org/schoolfollowup/TestcontainersConfiguration.java`
- Test: `backend/src/test/java/org/schoolfollowup/ApplicationSmokeIT.java`

**Interfaces:**
- Produces:
  - `TestcontainersConfiguration`: a `@TestConfiguration(proxyBeanMethods = false)` exposing a `@Bean @ServiceConnection PostgreSQLContainer<?>` with image `postgres:17-alpine`. Every later integration test does `@Import(TestcontainersConfiguration.class)`.
  - Integration tests are named `*IT` and run with `./gradlew test`. Testcontainers needs Docker running.

- [ ] **Step 1: Generate the backend.** Run this from the repo root:
  ```bash
  curl -s https://start.spring.io/starter.zip -d type=gradle-project-kotlin -d language=java \
    -d bootVersion=4.2.1 -d javaVersion=25 -d groupId=org.schoolfollowup -d artifactId=backend \
    -d name=backend -d packageName=org.schoolfollowup -d baseDir=backend \
    -d dependencies=web,data-jpa,flyway,postgresql,validation,actuator,testcontainers \
    -o /tmp/backend.zip && unzip -q /tmp/backend.zip && rm /tmp/backend.zip
  ```
  - Rename the generated application class to `SchoolFollowupApplication`.
  - Add `org.springdoc:springdoc-openapi-starter-webmvc-ui` at the newest version compatible with Boot 4.2, checked on Maven Central.
  - Add `org.flywaydb:flyway-database-postgresql` if Initializr didn't add it.

- [ ] **Step 2: Configure `application.yml`.**
  - Datasource: `jdbc:postgresql://localhost:5432/schoolfollowup`, user and password `schoolfollowup`, overridable by environment variables.
  - JPA: `ddl-auto: validate` and `open-in-view: false`.
  - springdoc: `swagger-ui.path: /swagger-ui`.
  - Actuator: expose only `health`.

- [ ] **Step 3: Write `docker-compose.yml`.**
  - `postgres` (`postgres:17-alpine`, database, user and password `schoolfollowup`, port 5432, named volume, healthcheck `pg_isready`).
  - `mailpit` (`axllent/mailpit`, ports 1025 and 8025).
  - `backend`: build `./backend` with a multi-stage Dockerfile (`backend/Dockerfile`: a JDK 25 build stage and a JRE 25 runtime), `depends_on` postgres healthy, port 8080, datasource URL pointing at the `postgres` host.

- [ ] **Step 4: Write the failing smoke test** `ApplicationSmokeIT`:
  - `@SpringBootTest(webEnvironment = RANDOM_PORT)`, plus `@Import(TestcontainersConfiguration.class)`.
  - `contextLoads_andHealthIsUp`: GET `/actuator/health` → 200 with body containing `"UP"`.
  - `openApiDocIsServed`: GET `/v3/api-docs` → 200.

- [ ] **Step 5: Run `cd backend && ./gradlew test`.** Expected: PASS. If it fails, fix the configuration until it passes. A failure here means missing setup, not missing product code.

- [ ] **Step 6: Run the stack.** Run `docker compose up -d --build`, wait for the backend, then run `curl -s localhost:8080/actuator/health`. Expected: `{"status":"UP"}`. Then run `docker compose down`.

- [ ] **Step 7: Write `README.md`.** Cover the project purpose (2 lines), prerequisites (Docker, JDK 25, Flutter later), `docker compose up`, `./gradlew test`, the URLs (API 8080, Swagger `/swagger-ui`, Mailpit 8025), and the repo layout from the spec. Extend `.gitignore` with `backend/build/`, `backend/.gradle/`, `*.class` and `app/build/`.

- [ ] **Step 8: Commit.** First fast-forward `main` to `docs/initial-design`, which holds the spec and this plan: `git checkout main && git merge --ff-only docs/initial-design`. Then create branch `chore/backend-skeleton` from `main` and run:
  ```bash
  git add -A && git commit -m "chore: add backend skeleton, docker compose and README"
  ```

---

### Task 2: Source Quran reference data (research gate)

**Files:**
- Create: `backend/src/main/resources/quran/surahs.csv`
- Create: `backend/src/main/resources/quran/warsh/surah_ayahs.csv`, `backend/src/main/resources/quran/warsh/divisions.csv`
- Create: `backend/src/main/resources/quran/hafs/surah_ayahs.csv`, `backend/src/main/resources/quran/hafs/divisions.csv`
- Create: `tools/quran-data/README.md`, plus any conversion script `tools/quran-data/build_csv.py` with its raw inputs in `tools/quran-data/sources/`
- Create: `docs/quran-data.md`

**Interfaces:**
- Produces these CSV formats (UTF-8, header row, comma-separated):
  - `surahs.csv`: `number,name_ar,name_latin,revelation`. 114 rows. `revelation` is `MAKKI` or `MADANI`. `name_ar` has no "سورة" prefix (for example `الفاتحة`).
  - `<riwaya>/surah_ayahs.csv`: `surah_no,ayah_count`. 114 rows.
  - `<riwaya>/divisions.csv`: `kind,number,start_surah,start_ayah`. One row per division start. The end is derived as the next start of the same kind minus 1, and the last one ends at the last ayah. Kinds: Warsh has `JUZ`, `HIZB` and `THUMN`; Hafs has `JUZ`, `HIZB` and `RUB`.

- [ ] **Step 1: Hafs data.** Take the surah ayah counts, juz' starts and hizb-quarter starts from Tanzil `quran-data` metadata.
  - Derive the HIZB starts (every 4th quarter) and the RUB starts (all 240 quarters).
  - Record the source URL, version and licence.

- [ ] **Step 2: Warsh data.** Find a trustworthy source of Warsh (Madani-akhir count, 6214 ayahs) surah ayah counts and juz', hizb and thumn starts.
  - Candidates: KFGQPC Warsh mushaf data, open Warsh text datasets that carry hizb and thumn markers, and Maghrebi mushaf indexes.
  - If a source marks a thumn in the middle of an ayah, use the ayah containing the marker, and list every such case in `docs/quran-data.md`.
  - **Gate:** if no source gives all 480 thumn starts with a clear provenance, stop here and report the candidates and what each lacks to the user. Do not continue to Task 3 with Warsh data missing.

- [ ] **Step 3: Write the conversion.** Write `tools/quran-data/build_csv.py` (stdlib only), which regenerates the five CSV files from `sources/`. Run it and check that it reproduces the committed CSV files byte for byte.

- [ ] **Step 4: Write `docs/quran-data.md`.** Include:
  - each source with its URL, retrieval date and licence;
  - the mid-ayah cases;
  - a spot-check table of 20 Warsh thumn boundaries for the user to verify against a printed Warsh mushaf. Spread them out: hizb 1, 2, 10, 20, 30, 40, 50, 55, 59 and 60, with thumns 1, 4 and 5 mixed in. The columns are: hizb, thumn, start surah:ayah, first words of the ayah, and "verified ✓ / ✗".

- [ ] **Step 5: Commit.** On branch `feat/quran-reference-data`, run:
  ```bash
  git add backend/src/main/resources/quran tools/quran-data docs/quran-data.md
  git commit -m "feat(quran): add Warsh and Hafs reference data with sources"
  ```

---

### Task 3: `QuranStructure`: load and validate the reference data

**Files:**
- Create: `backend/src/main/java/org/schoolfollowup/quran/domain/Riwaya.java`
- Create: `backend/src/main/java/org/schoolfollowup/quran/domain/DivisionKind.java`
- Create: `backend/src/main/java/org/schoolfollowup/quran/domain/AyahRef.java`
- Create: `backend/src/main/java/org/schoolfollowup/quran/domain/SurahInfo.java`
- Create: `backend/src/main/java/org/schoolfollowup/quran/domain/Division.java`
- Create: `backend/src/main/java/org/schoolfollowup/quran/domain/QuranStructure.java`
- Create: `backend/src/main/java/org/schoolfollowup/quran/domain/QuranDataException.java`
- Create: `backend/src/main/java/org/schoolfollowup/quran/infra/QuranCsvLoader.java`
- Create: `backend/src/main/java/org/schoolfollowup/quran/infra/QuranReferenceConfig.java`
- Test: `backend/src/test/java/org/schoolfollowup/quran/domain/QuranStructureTest.java`
- Test: `backend/src/test/java/org/schoolfollowup/quran/infra/QuranCsvLoaderTest.java` (fixtures in `src/test/resources/quran-fixtures/`)

**Interfaces:**
- Produces:
  - `enum Riwaya { WARSH, HAFS; DivisionKind smallDivision(); static Optional<Riwaya> parse(String code) /* case-insensitive */ }`
  - `enum DivisionKind { JUZ, HIZB, THUMN, RUB }`
  - `record AyahRef(int surah, int ayah)`
  - `record SurahInfo(int number, String nameAr, String nameLatin, String revelation, int ayahCount, int firstIdx, int lastIdx)`
  - `record Division(DivisionKind kind, int number, int startIdx, int endIdx)`
  - `final class QuranStructure`. It is immutable and built only by `QuranCsvLoader`. Its methods:
    - `Riwaya riwaya()`, `int ayahCount()`
    - `List<SurahInfo> surahs()`, `SurahInfo surah(int number)`
    - `int indexOf(int surah, int ayah)`. Throws `IllegalArgumentException` if it doesn't exist.
    - `AyahRef refOf(int idx)`. Throws `IllegalArgumentException` if out of 1..ayahCount.
    - `List<Division> divisions(DivisionKind kind)`. Throws `IllegalArgumentException` if the kind isn't defined for this riwaya.
    - `Division divisionContaining(DivisionKind kind, int idx)`
    - `double weight(int idx)`: the weight of the smallest division (1/480 or 1/240) divided by the number of ayahs in that division.
  - `QuranCsvLoader`: `static QuranStructure load(Riwaya r, ResourceLoader rl)` loads `classpath:quran/surahs.csv` and `classpath:quran/<riwaya lowercase>/…`, then calls `validate`. There is also an overload `load(Riwaya r, Reader surahs, Reader surahAyahs, Reader divisions)` for tests.
  - `QuranStructure.validate()` (package-private, called by the loader) throws a `QuranDataException(String)` describing the first broken invariant:
    - 114 surahs;
    - the ayah counts sum to the expected total (WARSH 6214, HAFS 6236);
    - each kind tiles 1..N in order with no gap or overlap;
    - the counts are JUZ 30, HIZB 60, THUMN 480 or RUB 240;
    - every JUZ start is a HIZB start, and every HIZB start is a smallest-division start.
  - `QuranReferenceConfig` is a `@Configuration` exposing `@Bean Map<Riwaya, QuranStructure> quranStructures`. A bad data file makes startup fail.

- [ ] **Step 1: Write the failing tests** in `QuranStructureTest`, loading the real classpath data:
  - `warshTotals`: `ayahCount()==6214`; `surah(1).ayahCount()==7`; `surah(2).ayahCount()==285`; `divisions(THUMN).size()==480`.
  - `hafsTotals`: `ayahCount()==6236`; `surah(2).ayahCount()==286`; `divisions(RUB).size()==240`.
  - `indexRoundTrip`: for every idx 1..N in both riwayat, `indexOf(refOf(idx).surah(), refOf(idx).ayah())==idx`.
  - `hafsKnownAnchors`: the JUZ 2 start equals `indexOf(2,142)`; the JUZ 30 start equals `indexOf(78,1)`; `refOf(6236)==new AyahRef(114,6)`.
  - `warshJuz30StartsAtAnNaba`: the JUZ 30 start equals `indexOf(78,1)`.
  - `boundaryDivisions`: `divisionContaining(JUZ,1).number()==1`; `divisionContaining(JUZ,ayahCount()).number()==30`.
  - `weightsSumToOne`: the sum of `weight(i)` over 1..N is 1.0 within 1e-9, for both riwayat.
  - `smallDivisionsWeighEqually`: for every smallest division d, the sum of its ayahs' weights is `1.0/divisions(small).size()` within 1e-12.
  - `rejectsOutOfRange`: `refOf(0)` throws, `refOf(N+1)` throws, `indexOf(1,8)` throws, and `divisions(RUB)` on Warsh throws (all `IllegalArgumentException`).

- [ ] **Step 2: Write the failing loader tests** in `QuranCsvLoaderTest`, using small fixtures:
  - `toleratesBomCrlfAndTrailingBlankLine`: the same data written with BOM, CRLF and a trailing empty line loads into equal structures. Compare `surahs()` and `divisions(...)`.
  - `rejectsGapInDivisions`: fixture with a THUMN start missing → `QuranDataException` whose message contains `THUMN`.
  - `rejectsWrongTotal`: one surah count off by one → `QuranDataException` whose message contains `6214`.
  - The fixtures are a full copy of the real files with one line changed. Generate them in the test from the real resources and use string replacement, rather than committing modified copies.

- [ ] **Step 3: Run `./gradlew test --tests '*Quran*'`.** Expected: FAIL (the classes don't exist).

- [ ] **Step 4: Implement the domain types,** then `QuranCsvLoader` and `QuranStructure`.
  - Parse with `BufferedReader`: strip a leading `\uFEFF`, skip the header and blank lines, `split(",")`, and trim.
  - Precompute `int[] surahOfIdx`, `int[] ayahOfIdx` and `double[] weights` arrays.
  - Implement `divisionContaining` as a binary search over start indexes.

- [ ] **Step 5: Run `./gradlew test`.** Expected: all tests PASS, including `ApplicationSmokeIT`, which now loads the beans.

- [ ] **Step 6: Commit.**
  ```bash
  git add backend/src && git commit -m "feat(quran): load and validate riwaya structures"
  ```

---

### Task 4: Range math (`AyahRange`, `RangeSet`)

**Files:**
- Create: `backend/src/main/java/org/schoolfollowup/quran/domain/AyahRange.java`
- Create: `backend/src/main/java/org/schoolfollowup/quran/domain/RangeSet.java`
- Test: `backend/src/test/java/org/schoolfollowup/quran/domain/RangeSetTest.java`

**Interfaces:**
- Consumes: `QuranStructure.ayahCount()`, `weight(int)`, `divisions(kind)`, and `Division` (Task 3).
- Produces:
  - `record AyahRange(int from, int to)`. The compact constructor throws `IllegalArgumentException` if `from < 1 || to < from`. It has:
    - `int length()`
    - `boolean contains(int idx)`
    - `void requireWithin(QuranStructure q)`, which throws if `to > q.ayahCount()`
    - `static AyahRange of(Division d)`
  - `final class RangeSet`. It is immutable; ranges are kept sorted, non-overlapping, and with adjacent ranges merged. It has:
    - `static RangeSet empty()`, `static RangeSet of(AyahRange... rs)`
    - `RangeSet union(AyahRange r)`, `RangeSet union(RangeSet o)`
    - `RangeSet subtract(AyahRange r)`, `RangeSet intersect(AyahRange r)`
    - `RangeSet complementWithin(AyahRange bounds)`
    - `boolean containsAll(AyahRange r)`, `int ayahCount()`
    - `double weight(QuranStructure q)`
    - `List<AyahRange> ranges()`. This is an unmodifiable view, and `equals` and `hashCode` are based on it.
    - `boolean isEmpty()`

- [ ] **Step 1: Write the failing tests** in `RangeSetTest`:
  - `adjacentRangesMerge`: `of(r(1,5), r(6,10)).ranges() == [r(1,10)]`.
  - `overlappingRangesMerge`: `of(r(1,5), r(3,8), r(20,25)).ranges() == [r(1,8), r(20,25)]`.
  - `unionIsOrderIndependent`: `of(r(20,25), r(1,5)) equals of(r(1,5), r(20,25))`.
  - `subtractSplits`: `of(r(1,10)).subtract(r(4,6)).ranges() == [r(1,3), r(7,10)]`.
  - `subtractEdges`: `of(r(1,10)).subtract(r(1,10)).isEmpty()`; `of(r(1,10)).subtract(r(11,20)) equals of(r(1,10))`.
  - `intersect`: `of(r(1,5), r(10,15)).intersect(r(4,11)).ranges() == [r(4,5), r(10,11)]`.
  - `complementWithin`: `of(r(3,4), r(8,9)).complementWithin(r(1,10)).ranges() == [r(1,2), r(5,7), r(10,10)]`.
  - `containsAll`: `of(r(1,10)).containsAll(r(2,9))` is true; `of(r(1,5), r(7,10)).containsAll(r(4,8))` is false.
  - `invalidRangesRejected`: `r(0,3)` throws; `r(5,4)` throws; `r(6200,6215).requireWithin(warsh)` throws.
  - `weightOfWholeQuranIsOne`: `of(r(1, warsh.ayahCount())).weight(warsh)` equals 1.0 within 1e-9.
  - `weightOfOneThumn`: `of(AyahRange.of(warsh.divisions(THUMN).get(0))).weight(warsh)` equals `1.0/480` within 1e-12.
  - `ayahCount`: `of(r(1,5), r(10,12)).ayahCount() == 8`.
  - Here `r(a,b)` is a local helper for `new AyahRange(a,b)`, and `warsh` is loaded once with `@BeforeAll` through `QuranCsvLoader`.

- [ ] **Step 2: Run `./gradlew test --tests '*RangeSetTest'`.** Expected: FAIL (the classes don't exist).

- [ ] **Step 3: Implement `AyahRange` and `RangeSet`.** Back `RangeSet` with a sorted `List<AyahRange>`. Every operation builds a new list and normalizes it: sort by `from`, then merge wherever `next.from <= current.to + 1`.

- [ ] **Step 4: Run `./gradlew test`.** Expected: PASS.

- [ ] **Step 5: Commit.**
  ```bash
  git add backend/src && git commit -m "feat(quran): add ayah range set math"
  ```

---

### Task 5: Persist reference data (schema + seed migration)

**Files:**
- Create: `backend/src/main/resources/db/migration/V1__quran_reference.sql`
- Create: `backend/src/main/java/db/migration/V2__SeedQuranReference.java`
- Test: `backend/src/test/java/org/schoolfollowup/quran/infra/QuranSeedIT.java`

**Interfaces:**
- Consumes: `QuranCsvLoader.load(Riwaya, ResourceLoader)` and the `QuranStructure` accessors (Task 3).
- Produces these tables, used by later milestones' foreign keys. Columns are exactly as in spec §5.1:
  - `riwaya(code varchar(10) PK, name_ar text not null, ayah_count int not null, small_division varchar(10) not null)`
  - `surah(number smallint PK check 1..114, name_ar text not null, name_latin text not null, revelation varchar(6) not null)`
  - `riwaya_surah(riwaya varchar(10) FK, surah_no smallint FK, ayah_count smallint, first_idx int, last_idx int, PK(riwaya, surah_no))`
  - `ayah(riwaya varchar(10) FK, idx int, surah_no smallint, ayah_no smallint, weight double precision, PK(riwaya, idx), UNIQUE(riwaya, surah_no, ayah_no))`
  - `division(riwaya varchar(10) FK, kind varchar(10), number smallint, start_idx int, end_idx int, PK(riwaya, kind, number))`
  - Riwaya `name_ar` values: `WARSH` → `ورش عن نافع`; `HAFS` → `حفص عن عاصم`.

- [ ] **Step 1: Write the failing test** `QuranSeedIT`: `@SpringBootTest`, plus `@Import(TestcontainersConfiguration.class)`, with a `JdbcTemplate` injected. It asserts:
  - `select count(*) from ayah where riwaya='WARSH'` == 6214, and for `'HAFS'` == 6236;
  - `select count(*) from division where riwaya='WARSH' and kind='THUMN'` == 480;
  - `select count(*) from division where riwaya='HAFS' and kind='RUB'` == 240;
  - `select count(*) from surah` == 114;
  - `select sum(weight) from ayah where riwaya='WARSH'` is 1.0 within 1e-9;
  - `select ayah_count from riwaya_surah where riwaya='WARSH' and surah_no=2` == 285.

- [ ] **Step 2: Run `./gradlew test --tests '*QuranSeedIT'`.** Expected: FAIL (the tables don't exist).

- [ ] **Step 3: Write `V1__quran_reference.sql`** with the tables above, plus the two `riwaya` rows.

- [ ] **Step 4: Implement `V2__SeedQuranReference extends BaseJavaMigration`.**
  - Load both structures with `QuranCsvLoader` through a `DefaultResourceLoader`; there is no Spring context inside Flyway.
  - Batch-insert the rows with the migration's `Connection` and `PreparedStatement.addBatch`.
  - Insert `surah` once, from Warsh's structure.

- [ ] **Step 5: Run `./gradlew test`.** Expected: PASS.

- [ ] **Step 6: Commit.**
  ```bash
  git add backend/src && git commit -m "feat(quran): add reference schema and seed migration"
  ```

---

### Task 6: `GET /api/v1/quran/{riwaya}/structure`

**Files:**
- Create: `backend/src/main/java/org/schoolfollowup/quran/api/QuranController.java`
- Create: `backend/src/main/java/org/schoolfollowup/quran/api/QuranStructureDto.java`
- Create: `backend/src/main/java/org/schoolfollowup/common/api/ApiExceptionHandler.java`
- Create: `backend/src/main/java/org/schoolfollowup/common/api/NotFoundException.java`
- Test: `backend/src/test/java/org/schoolfollowup/quran/api/QuranControllerIT.java`

**Interfaces:**
- Consumes: the `Map<Riwaya, QuranStructure>` bean (Task 3).
- Produces:
  - `NotFoundException(String message)`, a `RuntimeException` that every later feature uses for 404s.
  - `ApiExceptionHandler`, a `@RestControllerAdvice` mapping:
    - `NotFoundException` → 404;
    - `IllegalArgumentException` → 400;
    - all as `ProblemDetail` (`application/problem+json`).
  - The JSON response is served with `Cache-Control: public, max-age=86400`. Its shape is the contract the Flutter client consumes in milestone 4:
    ```json
    { "riwaya": "WARSH", "ayahCount": 6214, "smallDivision": "THUMN",
      "surahs": [ { "number": 1, "nameAr": "الفاتحة", "nameLatin": "Al-Fatiha",
                    "revelation": "MAKKI", "ayahCount": 7, "firstIdx": 1, "lastIdx": 7 } ],
      "divisions": { "JUZ": [1, …], "HIZB": [1, …], "THUMN": [1, …] } }
    ```
    `divisions` maps each kind defined for the riwaya to its ordered **start indexes**.

- [ ] **Step 1: Write the failing test** `QuranControllerIT`: `@SpringBootTest(webEnvironment = RANDOM_PORT)` with `RestClient` or `TestRestTemplate`.
  - `warshStructure`: GET `/api/v1/quran/WARSH/structure` → 200.
    - `ayahCount == 6214`, `smallDivision == "THUMN"`, `surahs.size() == 114`.
    - `divisions.THUMN.size() == 480`, `divisions.JUZ[0] == 1`.
    - There is no `RUB` key.
    - The `Cache-Control` header contains `max-age=86400`.
  - `lowercaseAccepted`: GET `/api/v1/quran/hafs/structure` → 200, `smallDivision == "RUB"`.
  - `unknownRiwayaIs404`: GET `/api/v1/quran/foo/structure` → 404, content type `application/problem+json`.
  - `documentedInOpenApi`: GET `/v3/api-docs` → its body contains `/api/v1/quran/{riwaya}/structure`.

- [ ] **Step 2: Run `./gradlew test --tests '*QuranControllerIT'`.** Expected: FAIL (404 for every path, or compile errors).

- [ ] **Step 3: Implement the DTO** (records), `QuranController` (`@RestController @RequestMapping("/api/v1/quran")`), `NotFoundException` and `ApiExceptionHandler`.
  - Build the DTO once per riwaya at startup and cache it in a field.
  - Use `Riwaya.parse`; when it's empty, throw `NotFoundException`.

- [ ] **Step 4: Run `./gradlew test`.** Expected: PASS (the whole suite).

- [ ] **Step 5: Check by hand.** Run `docker compose up -d --build`, then `curl -s localhost:8080/api/v1/quran/WARSH/structure | head -c 300`. Open `localhost:8080/swagger-ui` and confirm the endpoint is listed. Then run `docker compose down`.

- [ ] **Step 6: Commit and hand over.**
  ```bash
  git add backend/src && git commit -m "feat(quran): serve riwaya structure endpoint"
  ```
  Then report to the user. Ask them to do the 20-boundary spot-check in `docs/quran-data.md` before milestone 3 uses thumn positions for real students.
