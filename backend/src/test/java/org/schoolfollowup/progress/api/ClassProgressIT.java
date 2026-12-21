package org.schoolfollowup.progress.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.hibernate.SessionFactory;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.quran.domain.Division;
import org.schoolfollowup.quran.domain.DivisionKind;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranReference;
import org.schoolfollowup.sessions.domain.BuiltInSubjects;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class ClassProgressIT {

    private static final JsonMapper MAPPER = new JsonMapper();
    /** The server's today: the institution's timezone (the default, Africa/Algiers), not UTC. */
    private static final LocalDate TODAY = LocalDate.now(ZoneId.of("Africa/Algiers"));

    @LocalServerPort
    int port;

    @Autowired
    QuranReference quran;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    MembershipRepository memberships;

    @Autowired
    jakarta.persistence.EntityManagerFactory emf;

    Api api;

    record Ctx(UUID iid, TestUser admin, UUID cid, Map<Integer, UUID> levels) {
        String base() {
            return "/api/v1/institutions/" + iid;
        }
    }

    private Ctx seed(String prefix) throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, prefix + "-admin");
        UUID iid = TestTenants.institution(api, admin);
        UUID cid = newClass(iid, admin);
        Map<Integer, UUID> levels = new HashMap<>();
        for (JsonNode l : api.json(api.get("/api/v1/institutions/" + iid + "/rating-scale", admin.accessToken()))) {
            levels.put(l.get("rank").asInt(), UUID.fromString(l.get("id").asText()));
        }
        return new Ctx(iid, admin, cid, levels);
    }

    private UUID newClass(UUID iid, TestUser admin) throws Exception {
        var c = api.post("/api/v1/institutions/" + iid + "/classes", admin.accessToken(),
            "{\"name\":\"Class " + UUID.randomUUID() + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        return UUID.fromString(api.json(c).get("id").asText());
    }

    private UUID student(Ctx ctx, UUID cid, String first, String last, String riwaya) throws Exception {
        String rw = riwaya == null ? "" : ",\"riwaya\":\"" + riwaya + "\"";
        var s = api.post(ctx.base() + "/students", ctx.admin().accessToken(),
            "{\"firstName\":\"" + first + "\",\"lastName\":\"" + last + "\",\"gender\":\"MALE\","
                + "\"direction\":\"BACKWARD\",\"trackingUnit\":\"SMALL\",\"classId\":\"" + cid + "\"" + rw + "}");
        assertThat(s.statusCode()).as(s.body()).isEqualTo(201);
        UUID id = UUID.fromString(api.json(s).get("id").asText());
        jdbc.update("update enrollment set start_date = start_date - 60 where student_id = ?", id);
        return id;
    }

    private Division division(Riwaya r, DivisionKind kind, int number) {
        return quran.structure(r).divisions(kind).get(number - 1);
    }

    private Map<String, Object> entry(Ctx ctx, String kind, int from, int to, int rank) {
        Map<String, Object> e = new LinkedHashMap<>();
        e.put("id", UUID.randomUUID().toString());
        e.put("kind", kind);
        e.put("fromIdx", from);
        e.put("toIdx", to);
        e.put("ratingLevelId", ctx.levels().get(rank).toString());
        return e;
    }

    private Map<String, Object> row(UUID studentId, String attendance, List<Map<String, Object>> entries) {
        Map<String, Object> st = new LinkedHashMap<>();
        st.put("studentId", studentId.toString());
        st.put("attendance", attendance);
        st.put("entries", entries);
        return st;
    }

    private void session(Ctx ctx, UUID cid, UUID subject, LocalDate date, List<Map<String, Object>> rows)
        throws Exception {
        Map<String, Object> b = new LinkedHashMap<>();
        b.put("classId", cid.toString());
        b.put("subjectId", subject.toString());
        b.put("date", date.toString());
        b.put("students", rows);
        var r = api.put(ctx.base() + "/sessions/" + UUID.randomUUID(), ctx.admin().accessToken(),
            MAPPER.writeValueAsString(b));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    private JsonNode template(Ctx ctx, UUID cid, UUID subject, LocalDate date) throws Exception {
        var r = api.get(ctx.base() + "/classes/" + cid + "/session-template?subject=" + subject
            + (date == null ? "" : "&date=" + date), ctx.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return api.json(r);
    }

    private JsonNode overview(Ctx ctx, UUID cid) throws Exception {
        var r = api.get(ctx.base() + "/classes/" + cid + "/overview", ctx.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return api.json(r);
    }

    private JsonNode progress(Ctx ctx, UUID studentId) throws Exception {
        var r = api.get(ctx.base() + "/students/" + studentId + "/progress", ctx.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return api.json(r);
    }

    private JsonNode byStudent(JsonNode students, UUID id) {
        for (JsonNode s : students) {
            if (s.get("studentId").asText().equals(id.toString())) {
                return s;
            }
        }
        throw new AssertionError("student " + id + " not listed in " + students);
    }

    private void baseline(Ctx ctx, UUID sid, LocalDate date, Division d) throws Exception {
        var bl = api.post(ctx.base() + "/students/" + sid + "/baseline", ctx.admin().accessToken(),
            "{\"date\":\"" + date + "\",\"ranges\":[{\"fromIdx\":" + d.startIdx() + ",\"toIdx\":" + d.endIdx() + "}]}");
        assertThat(bl.statusCode()).as(bl.body()).isEqualTo(200);
    }

    @Test
    void templateSuggestsPerStudent() throws Exception {
        Ctx ctx = seed("cp-sugg");
        UUID zed = student(ctx, ctx.cid(), "Zed", "Zayn", null);
        UUID amy = student(ctx, ctx.cid(), "Amy", "Alaoui", null);
        UUID fresh = student(ctx, ctx.cid(), "Bob", "Alaoui", null);
        Division t480 = division(Riwaya.WARSH, DivisionKind.THUMN, 480);
        Division t479 = division(Riwaya.WARSH, DivisionKind.THUMN, 479);
        baseline(ctx, amy, TODAY.minusDays(9), t480);
        // a weak revision of the baseline puts it on the needs-revision list
        session(ctx, ctx.cid(), BuiltInSubjects.QURAN_ID, TODAY.minusDays(3), List.of(
            row(amy, "PRESENT", List.of(entry(ctx, "REVISION", t480.startIdx(), t480.endIdx(), 2)))));
        session(ctx, ctx.cid(), BuiltInSubjects.QURAN_ID, TODAY.minusDays(2), List.of(
            row(zed, "PRESENT", List.of(entry(ctx, "NEW", t480.startIdx(), t480.endIdx(), 5)))));

        JsonNode t = template(ctx, ctx.cid(), BuiltInSubjects.QURAN_ID, null);
        assertThat(t.get("classId").asText()).isEqualTo(ctx.cid().toString());
        assertThat(t.get("subjectId").asText()).isEqualTo(BuiltInSubjects.QURAN_ID.toString());
        assertThat(t.get("date").asText()).isEqualTo(TODAY.toString());
        JsonNode students = t.get("students");
        assertThat(students).hasSize(3);
        // ordered by last name, first name
        assertThat(students.get(0).get("studentId").asText()).isEqualTo(amy.toString());
        assertThat(students.get(1).get("studentId").asText()).isEqualTo(fresh.toString());
        assertThat(students.get(2).get("studentId").asText()).isEqualTo(zed.toString());

        for (UUID id : List.of(amy, fresh, zed)) {
            JsonNode s = byStudent(students, id);
            JsonNode p = progress(ctx, id);
            assertThat(s.get("riwaya").asText()).isEqualTo(p.get("riwaya").asText());
            assertThat(s.get("suggestedNew")).isEqualTo(p.get("nextNew"));
            JsonNode rev = p.get("needsRevision");
            if (rev.isEmpty()) {
                assertThat(s.get("suggestedRevision").isNull()).isTrue();
            } else {
                assertThat(s.get("suggestedRevision").get("fromIdx")).isEqualTo(rev.get(0).get("fromIdx"));
                assertThat(s.get("suggestedRevision").get("toIdx")).isEqualTo(rev.get(0).get("toIdx"));
                assertThat(s.get("suggestedRevision").get("label")).isEqualTo(rev.get(0).get("label"));
            }
        }
        JsonNode a = byStudent(students, amy);
        assertThat(a.get("firstName").asText()).isEqualTo("Amy");
        assertThat(a.get("lastName").asText()).isEqualTo("Alaoui");
        assertThat(a.get("suggestedNew").get("fromIdx").asInt()).isEqualTo(t479.startIdx());
        assertThat(a.get("suggestedRevision").get("fromIdx").asInt()).isEqualTo(t480.startIdx());
        assertThat(a.get("suggestedRevision").get("toIdx").asInt()).isEqualTo(t480.endIdx());
        assertThat(a.get("suggestedRevision").get("label").asText()).isNotBlank();
        assertThat(byStudent(students, fresh).get("suggestedRevision").isNull()).isTrue();
        assertThat(byStudent(students, fresh).get("suggestedNew").isNull()).isFalse();

        // missing subject and a future date are rejected
        var missing = api.get(ctx.base() + "/classes/" + ctx.cid() + "/session-template", ctx.admin().accessToken());
        assertThat(missing.statusCode()).as(missing.body()).isEqualTo(400);
        var future = api.get(ctx.base() + "/classes/" + ctx.cid() + "/session-template?subject="
            + BuiltInSubjects.QURAN_ID + "&date=" + TODAY.plusDays(3), ctx.admin().accessToken());
        assertThat(future.statusCode()).as(future.body()).isEqualTo(400);
    }

    @Test
    void templateListsExistingSessions() throws Exception {
        Ctx ctx = seed("cp-exist");
        UUID sid = student(ctx, ctx.cid(), "Amy", "Alaoui", null);
        LocalDate d = TODAY.minusDays(1);
        UUID s1 = UUID.randomUUID();
        UUID s2 = UUID.randomUUID();
        for (UUID id : List.of(s1, s2)) {
            Map<String, Object> b = new LinkedHashMap<>();
            b.put("classId", ctx.cid().toString());
            b.put("subjectId", BuiltInSubjects.QURAN_ID.toString());
            b.put("date", d.toString());
            b.put("students", List.of(row(sid, "PRESENT", List.of())));
            var r = api.put(ctx.base() + "/sessions/" + id, ctx.admin().accessToken(), MAPPER.writeValueAsString(b));
            assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
            Thread.sleep(5);
        }
        // another subject and another date do not count
        session(ctx, ctx.cid(), BuiltInSubjects.LESSON_ID, d, List.of(row(sid, "PRESENT", List.of())));
        session(ctx, ctx.cid(), BuiltInSubjects.QURAN_ID, d.minusDays(1), List.of(row(sid, "PRESENT", List.of())));

        JsonNode t = template(ctx, ctx.cid(), BuiltInSubjects.QURAN_ID, d);
        assertThat(t.get("date").asText()).isEqualTo(d.toString());
        List<String> ids = new ArrayList<>();
        t.get("existingSessionIds").forEach(n -> ids.add(n.asText()));
        assertThat(ids).containsExactly(s1.toString(), s2.toString());
        assertThat(template(ctx, ctx.cid(), BuiltInSubjects.QURAN_ID, null).get("existingSessionIds")).isEmpty();
    }

    @Test
    void generalSubjectNoSuggestions() throws Exception {
        Ctx ctx = seed("cp-gen");
        UUID sid = student(ctx, ctx.cid(), "Amy", "Alaoui", null);
        baseline(ctx, sid, TODAY.minusDays(9), division(Riwaya.WARSH, DivisionKind.THUMN, 480));
        JsonNode t = template(ctx, ctx.cid(), BuiltInSubjects.LESSON_ID, null);
        assertThat(t.get("students")).hasSize(1);
        JsonNode s = t.get("students").get(0);
        assertThat(s.get("studentId").asText()).isEqualTo(sid.toString());
        assertThat(s.get("suggestedNew").isNull()).isTrue();
        assertThat(s.get("suggestedRevision").isNull()).isTrue();
    }

    @Test
    void mixedRiwayatClass() throws Exception {
        Ctx ctx = seed("cp-mixed");
        UUID warsh = student(ctx, ctx.cid(), "Wafa", "Alaoui", "WARSH");
        UUID hafs = student(ctx, ctx.cid(), "Hamza", "Bakri", "HAFS");
        Division w = division(Riwaya.WARSH, DivisionKind.THUMN, 480);
        Division h = division(Riwaya.HAFS, DivisionKind.RUB, 240);
        baseline(ctx, warsh, TODAY.minusDays(9), w);
        baseline(ctx, hafs, TODAY.minusDays(9), h);

        JsonNode students = template(ctx, ctx.cid(), BuiltInSubjects.QURAN_ID, null).get("students");
        JsonNode sw = byStudent(students, warsh);
        JsonNode sh = byStudent(students, hafs);
        assertThat(sw.get("riwaya").asText()).isEqualTo("WARSH");
        assertThat(sh.get("riwaya").asText()).isEqualTo("HAFS");
        Division w479 = division(Riwaya.WARSH, DivisionKind.THUMN, 479);
        Division h239 = division(Riwaya.HAFS, DivisionKind.RUB, 239);
        assertThat(sw.get("suggestedNew").get("fromIdx").asInt()).isEqualTo(w479.startIdx());
        assertThat(sw.get("suggestedNew").get("toIdx").asInt()).isEqualTo(w479.endIdx());
        assertThat(sh.get("suggestedNew").get("fromIdx").asInt()).isEqualTo(h239.startIdx());
        assertThat(sh.get("suggestedNew").get("toIdx").asInt()).isEqualTo(h239.endIdx());
        assertThat(sh.get("suggestedNew").get("label").asText())
            .isEqualTo(progress(ctx, hafs).get("nextNew").get("label").asText());

        JsonNode ov = overview(ctx, ctx.cid());
        assertThat(byStudent(ov, hafs).get("riwaya").asText()).isEqualTo("HAFS");
        assertThat(byStudent(ov, hafs).get("percent").asDouble())
            .isEqualTo(progress(ctx, hafs).get("percent").asDouble());
        assertThat(byStudent(ov, warsh).get("percent").asDouble())
            .isEqualTo(progress(ctx, warsh).get("percent").asDouble());
    }

    @Test
    void movedStudentAppearsOnlyInCurrentClass() throws Exception {
        Ctx ctx = seed("cp-move");
        UUID other = newClass(ctx.iid(), ctx.admin());
        UUID sid = student(ctx, ctx.cid(), "Amy", "Alaoui", null);
        var mv = api.post(ctx.base() + "/students/" + sid + "/move-class", ctx.admin().accessToken(),
            "{\"classId\":\"" + other + "\"}");
        assertThat(mv.statusCode()).as(mv.body()).isEqualTo(200);

        assertThat(template(ctx, ctx.cid(), BuiltInSubjects.QURAN_ID, null).get("students")).isEmpty();
        assertThat(template(ctx, other, BuiltInSubjects.QURAN_ID, null).get("students")).hasSize(1);
        assertThat(overview(ctx, ctx.cid())).isEmpty();
        assertThat(overview(ctx, other)).hasSize(1);
        // on an earlier date the student still belonged to the first class
        LocalDate before = TODAY.minusDays(5);
        assertThat(template(ctx, ctx.cid(), BuiltInSubjects.QURAN_ID, before).get("students")).hasSize(1);
        assertThat(template(ctx, other, BuiltInSubjects.QURAN_ID, before).get("students")).isEmpty();
    }

    @Test
    void overviewStreaks() throws Exception {
        Ctx ctx = seed("cp-streak");
        UUID a = student(ctx, ctx.cid(), "Aa", "Streak", null);
        UUID b = student(ctx, ctx.cid(), "Bb", "Streak", null);
        UUID c = student(ctx, ctx.cid(), "Cc", "Streak", null);
        UUID d = student(ctx, ctx.cid(), "Dd", "Streak", null);
        UUID e = student(ctx, ctx.cid(), "Ee", "Streak", null);
        UUID none = student(ctx, ctx.cid(), "Ff", "Streak", null);
        Division t480 = division(Riwaya.WARSH, DivisionKind.THUMN, 480);
        Division t479 = division(Riwaya.WARSH, DivisionKind.THUMN, 479);
        UUID quran = BuiltInSubjects.QURAN_ID;
        // oldest first: day-3, day-2, day-1
        session(ctx, ctx.cid(), quran, TODAY.minusDays(3), List.of(
            row(a, "PRESENT", List.of(entry(ctx, "NEW", t480.startIdx(), t480.endIdx(), 4))),
            row(b, "PRESENT", List.of()), row(c, "ABSENT", List.of()), row(d, "PRESENT", List.of()),
            row(e, "PRESENT", List.of())));
        session(ctx, ctx.cid(), quran, TODAY.minusDays(2), List.of(
            row(a, "LATE", List.of()), row(b, "ABSENT", List.of()), row(c, "LATE", List.of()),
            row(d, "PRESENT", List.of()), row(e, "PRESENT", List.of())));
        session(ctx, ctx.cid(), quran, TODAY.minusDays(1), List.of(
            row(a, "PRESENT", List.of(entry(ctx, "REVISION", t480.startIdx(), t480.endIdx(), 3))),
            row(b, "ABSENT", List.of()), row(c, "PRESENT", List.of()),
            row(e, "EXCUSED", List.of())));

        JsonNode ov = overview(ctx, ctx.cid());
        assertThat(ov).hasSize(6);
        JsonNode oa = byStudent(ov, a);
        assertThat(oa.get("attendanceStreak").asInt()).isEqualTo(3);
        assertThat(oa.get("absentStreak").asInt()).isZero();
        JsonNode ob = byStudent(ov, b);
        assertThat(ob.get("attendanceStreak").asInt()).isZero();
        assertThat(ob.get("absentStreak").asInt()).isEqualTo(2);
        JsonNode oc = byStudent(ov, c);
        assertThat(oc.get("attendanceStreak").asInt()).isEqualTo(2); // PRESENT, LATE, then ABSENT stops it
        assertThat(oc.get("absentStreak").asInt()).isZero();
        JsonNode od = byStudent(ov, d); // missing from the newest session
        assertThat(od.get("attendanceStreak").asInt()).isZero();
        assertThat(od.get("absentStreak").asInt()).isZero();
        JsonNode oe = byStudent(ov, e); // EXCUSED stops both
        assertThat(oe.get("attendanceStreak").asInt()).isZero();
        assertThat(oe.get("absentStreak").asInt()).isZero();

        // last result: A's newest NEW or REVISION entry
        assertThat(oa.get("lastResult").get("date").asText()).isEqualTo(TODAY.minusDays(1).toString());
        assertThat(oa.get("lastResult").get("kind").asText()).isEqualTo("REVISION");
        assertThat(oa.get("lastResult").get("ratingLabel").asText()).isEqualTo("متوسط");
        assertThat(ob.get("lastResult").isNull()).isTrue();
        JsonNode on = byStudent(ov, none);
        assertThat(on.get("lastResult").isNull()).isTrue();
        assertThat(on.get("reached").isNull()).isTrue();
        assertThat(on.get("percent").asDouble()).isZero();

        // progress fields
        assertThat(oa.get("reached").get("label").asText())
            .isEqualTo(progress(ctx, a).get("reached").get("label").asText());
        assertThat(oa.get("percent").asDouble()).isEqualTo(progress(ctx, a).get("percent").asDouble());
        assertThat(oa.get("needsRevisionCount").asInt()).isEqualTo(progress(ctx, a).get("needsRevision").size());
        // overview rows sorted like the template
        assertThat(ov.get(0).get("firstName").asText()).isEqualTo("Aa");
        assertThat(t479.startIdx()).isPositive();
    }

    @Test
    void overviewCountsLast30DaysExcludingExcused() throws Exception {
        Ctx ctx = seed("cp-30");
        UUID a = student(ctx, ctx.cid(), "Aa", "Count", null);
        UUID quran = BuiltInSubjects.QURAN_ID;
        String[] days = {"PRESENT", "PRESENT", "LATE", "ABSENT", "EXCUSED", "EXCUSED"};
        for (int i = 0; i < days.length; i++) {
            session(ctx, ctx.cid(), quran, TODAY.minusDays(i + 1), List.of(row(a, days[i], List.of())));
        }
        // just outside the [today-29, today] window
        session(ctx, ctx.cid(), quran, TODAY.minusDays(30), List.of(row(a, "ABSENT", List.of())));
        // today is inside it
        JsonNode oa = byStudent(overview(ctx, ctx.cid()), a);
        assertThat(oa.get("presentLast30").asInt()).isEqualTo(3);
        assertThat(oa.get("absentLast30").asInt()).isEqualTo(1);
    }

    @Test
    void overviewFlagsFollowUpLikeHome() throws Exception {
        Ctx ctx = seed("cp-fu");
        UUID absent = student(ctx, ctx.cid(), "Aa", "Flag", null);
        UUID fine = student(ctx, ctx.cid(), "Bb", "Flag", null);
        UUID quran = BuiltInSubjects.QURAN_ID;
        session(ctx, ctx.cid(), quran, TODAY.minusDays(2),
            List.of(row(absent, "ABSENT", List.of()), row(fine, "PRESENT", List.of())));
        session(ctx, ctx.cid(), quran, TODAY.minusDays(1),
            List.of(row(absent, "ABSENT", List.of()), row(fine, "PRESENT",
                List.of(entry(ctx, "NEW", 1, 1, 5)))));
        JsonNode ov = overview(ctx, ctx.cid());
        assertThat(byStudent(ov, absent).get("followUp").asText()).isEqualTo("ABSENT_TWICE");
        assertThat(byStudent(ov, fine).get("followUp").isNull()).isTrue();
    }

    @Test
    void unassignedTeacherTemplate403() throws Exception {
        Ctx ctx = seed("cp-403");
        TestUser stranger = TestUsers.register(api, "cp-403-teacher");
        TestTenants.addMember(memberships, ctx.iid(), stranger, Role.TEACHER);
        var r = api.get(ctx.base() + "/classes/" + ctx.cid() + "/session-template?subject="
            + BuiltInSubjects.QURAN_ID, stranger.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(403);
        // reads of the overview stay open to any member
        var ov = api.get(ctx.base() + "/classes/" + ctx.cid() + "/overview", stranger.accessToken());
        assertThat(ov.statusCode()).as(ov.body()).isEqualTo(200);
    }

    @Test
    void queryCountIndependentOfClassSize() throws Exception {
        Ctx ctx = seed("cp-count");
        UUID small = ctx.cid();
        UUID large = newClass(ctx.iid(), ctx.admin());
        fill(ctx, small, 5);
        fill(ctx, large, 40);

        SessionFactory sf = emf.unwrap(SessionFactory.class);
        // warm up (caches, first-use lookups)
        template(ctx, small, BuiltInSubjects.QURAN_ID, null);
        overview(ctx, small);

        long tSmall = count(sf, () -> template(ctx, small, BuiltInSubjects.QURAN_ID, null));
        long tLarge = count(sf, () -> template(ctx, large, BuiltInSubjects.QURAN_ID, null));
        long oSmall = count(sf, () -> overview(ctx, small));
        long oLarge = count(sf, () -> overview(ctx, large));
        System.out.println("QUERY-COUNT template 5=" + tSmall + " 40=" + tLarge + " overview 5=" + oSmall
            + " 40=" + oLarge);
        assertThat(tLarge).as("template statements, 40 vs 5 students").isEqualTo(tSmall);
        assertThat(oLarge).as("overview statements, 40 vs 5 students").isEqualTo(oSmall);

        long t0 = System.nanoTime();
        assertThat(template(ctx, large, BuiltInSubjects.QURAN_ID, null).get("students")).hasSize(40);
        long ms = (System.nanoTime() - t0) / 1_000_000;
        System.out.println("QUERY-COUNT template(40 students) took " + ms + " ms");
        assertThat(ms).as("template for 40 students, ms (generous regression bound)").isLessThan(2000);
        assertThat(overview(ctx, large)).hasSize(40);
    }

    @FunctionalInterface
    interface Call {
        void run() throws Exception;
    }

    private long count(SessionFactory sf, Call call) throws Exception {
        sf.getStatistics().clear();
        call.run();
        return sf.getStatistics().getPrepareStatementCount();
    }

    /** n students with 30 NEW entries each (3 sessions x 10 single-ayah entries) and a few attendance rows. */
    private void fill(Ctx ctx, UUID cid, int n) throws Exception {
        List<UUID> ids = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            ids.add(student(ctx, cid, "S" + String.format("%02d", i), "Count", null));
        }
        for (int k = 0; k < 3; k++) {
            List<Map<String, Object>> rows = new ArrayList<>();
            for (UUID id : ids) {
                List<Map<String, Object>> es = new ArrayList<>();
                for (int j = 0; j < 10; j++) {
                    int idx = k * 10 + j + 1;
                    es.add(entry(ctx, "NEW", idx, idx, 4));
                }
                rows.add(row(id, "PRESENT", es));
            }
            session(ctx, cid, BuiltInSubjects.QURAN_ID, TODAY.minusDays(3 - k), rows);
        }
    }

    @Test
    void outOfRangeTargetDoesNotBreakClassReads() throws Exception {
        Ctx ctx = seed("cp-bad-target");
        UUID ok = student(ctx, ctx.cid(), "Amy", "Alaoui", null);
        UUID bad = student(ctx, ctx.cid(), "Bob", "Bakri", null);
        // A Hafs-numbered target left behind on a Warsh student (6214 ayahs), as a past default switch could.
        jdbc.update("update student set target_from_idx = 5673, target_to_idx = 6236 where id = ?", bad);

        JsonNode ov = overview(ctx, ctx.cid());
        assertThat(ov).hasSize(2);
        assertThat(byStudent(ov, ok)).isNotNull();
        template(ctx, ctx.cid(), BuiltInSubjects.QURAN_ID, null);
        JsonNode p = progress(ctx, bad);
        assertThat(p.get("targetPercent").isNull()).isTrue();
    }
}
