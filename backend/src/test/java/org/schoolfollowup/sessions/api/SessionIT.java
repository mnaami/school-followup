package org.schoolfollowup.sessions.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.http.HttpResponse;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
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
import org.schoolfollowup.tenancy.domain.Membership;
import org.schoolfollowup.tenancy.domain.MembershipStatus;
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
class SessionIT {

    private static final JsonMapper MAPPER = new JsonMapper();
    /** Comfortably in the past in every timezone, and after the back-dated enrollments. */
    private static final LocalDate D = LocalDate.now(ZoneOffset.UTC).minusDays(10);

    @LocalServerPort
    int port;

    @Autowired
    MembershipRepository memberships;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    QuranReference quran;

    Api api;

    /** One institution with a class, its assigned teacher and two Warsh students enrolled since two months ago. */
    record Ctx(UUID iid, TestUser admin, TestUser teacher, UUID membershipId, UUID cid, UUID s1, UUID s2,
               Map<Integer, UUID> levels) {
        String base() {
            return "/api/v1/institutions/" + iid + "/sessions";
        }
    }

    private Ctx seed(String prefix) throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, prefix + "-admin");
        UUID iid = TestTenants.institution(api, admin);
        TestUser teacher = TestUsers.register(api, prefix + "-teacher");
        UUID mid = TestTenants.addMember(memberships, iid, teacher, Role.TEACHER).getId();
        UUID cid = createClass(iid, admin);
        var t = api.put("/api/v1/institutions/" + iid + "/classes/" + cid + "/teachers", admin.accessToken(),
            "{\"userIds\":[\"" + teacher.id() + "\"]}");
        assertThat(t.statusCode()).as(t.body()).isEqualTo(200);
        UUID s1 = createStudent(iid, admin, cid, "Amine", "Bakri");
        UUID s2 = createStudent(iid, admin, cid, "Bilal", "Zerrouki");
        Map<Integer, UUID> levels = new HashMap<>();
        for (JsonNode l : api.json(api.get("/api/v1/institutions/" + iid + "/rating-scale", admin.accessToken()))) {
            levels.put(l.get("rank").asInt(), UUID.fromString(l.get("id").asText()));
        }
        return new Ctx(iid, admin, teacher, mid, cid, s1, s2, levels);
    }

    private UUID createClass(UUID iid, TestUser admin) throws Exception {
        var c = api.post("/api/v1/institutions/" + iid + "/classes", admin.accessToken(),
            "{\"name\":\"Class " + UUID.randomUUID() + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        return UUID.fromString(api.json(c).get("id").asText());
    }

    private UUID createStudent(UUID iid, TestUser admin, UUID cid, String first, String last) throws Exception {
        var s = api.post("/api/v1/institutions/" + iid + "/students", admin.accessToken(),
            "{\"firstName\":\"" + first + "\",\"lastName\":\"" + last + "\",\"gender\":\"MALE\",\"riwaya\":\"WARSH\","
                + "\"classId\":\"" + cid + "\"}");
        assertThat(s.statusCode()).as(s.body()).isEqualTo(201);
        UUID id = UUID.fromString(api.json(s).get("id").asText());
        // The API enrolls from today; move the start back so past sessions fall inside the enrollment.
        jdbc.update("update enrollment set start_date = start_date - 60 where student_id = ?", id);
        return id;
    }

    private Division thumn(int number) {
        return quran.structure(Riwaya.WARSH).divisions(DivisionKind.THUMN).get(number - 1);
    }

    // ---- body builders ----

    private static Map<String, Object> entry(UUID id, String kind, int from, int to, UUID level) {
        Map<String, Object> e = new LinkedHashMap<>();
        e.put("id", id.toString());
        e.put("kind", kind);
        e.put("fromIdx", from);
        e.put("toIdx", to);
        e.put("ratingLevelId", level == null ? null : level.toString());
        e.put("mistakesNote", "note");
        e.put("privateNote", "private");
        return e;
    }

    private static Map<String, Object> student(UUID studentId, String attendance, Map<String, Object>... entries) {
        Map<String, Object> s = new LinkedHashMap<>();
        s.put("studentId", studentId.toString());
        s.put("attendance", attendance);
        s.put("teacherNote", "good");
        s.put("privateNote", "secret");
        s.put("entries", List.of(entries));
        return s;
    }

    private static String body(UUID classId, UUID subjectId, Object date, Map<String, Object>... students) {
        Map<String, Object> b = new LinkedHashMap<>();
        b.put("classId", classId.toString());
        b.put("subjectId", subjectId.toString());
        b.put("date", date.toString());
        b.put("note", "session note");
        b.put("students", List.of(students));
        return MAPPER.writeValueAsString(b);
    }

    private HttpResponse<String> put(Ctx ctx, UUID sessionId, String body, TestUser as) throws Exception {
        return api.put(ctx.base() + "/" + sessionId, as.accessToken(), body);
    }

    private HttpResponse<String> putOk(Ctx ctx, UUID sessionId, String body) throws Exception {
        var r = put(ctx, sessionId, body, ctx.teacher());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return r;
    }

    // ---- DB probes ----

    private List<String> segments(UUID studentId) {
        return jdbc.query("select riwaya, from_idx, to_idx, memorized_on, last_revised_on, last_rating_level_id,"
                + " last_flags_revision from student_quran_segment where student_id = ? order by from_idx",
            (rs, i) -> rs.getString(1) + " " + rs.getInt(2) + ".." + rs.getInt(3) + " m=" + rs.getObject(4)
                + " r=" + rs.getObject(5) + " lvl=" + rs.getObject(6) + " flag=" + rs.getBoolean(7),
            studentId);
    }

    private List<int[]> segmentRanges(UUID studentId) {
        return jdbc.query("select from_idx, to_idx from student_quran_segment where student_id = ? order by from_idx",
            (rs, i) -> new int[] {rs.getInt(1), rs.getInt(2)}, studentId);
    }

    private int count(String sql, Object... args) {
        return jdbc.queryForObject(sql, Integer.class, args);
    }

    private void assertNothingWritten(UUID sessionId, UUID... studentIds) {
        assertThat(count("select count(*) from session where id = ?", sessionId)).isZero();
        assertThat(count("select count(*) from quran_entry where session_id = ?", sessionId)).isZero();
        for (UUID s : studentIds) {
            assertThat(count("select count(*) from student_quran_segment where student_id = ?", s)).isZero();
        }
    }

    // ---- tests ----

    @Test
    void recordNewRaisesProgress() throws Exception {
        Ctx ctx = seed("ses-new");
        Division t1 = thumn(1);
        UUID sid = UUID.randomUUID();
        UUID eid = UUID.randomUUID();
        var r = putOk(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(eid, "NEW", t1.startIdx(), t1.endIdx(), ctx.levels().get(5))),
            student(ctx.s2(), "ABSENT")));

        JsonNode json = api.json(r);
        assertThat(json.get("id").asText()).isEqualTo(sid.toString());
        assertThat(json.get("classId").asText()).isEqualTo(ctx.cid().toString());
        assertThat(json.get("teacherId").asText()).isEqualTo(ctx.teacher().id().toString());
        assertThat(json.get("date").asText()).isEqualTo(D.toString());
        assertThat(json.get("note").asText()).isEqualTo("session note");
        assertThat(json.get("students")).hasSize(2);
        JsonNode first = json.get("students").get(0);
        assertThat(first.get("studentId").asText()).isEqualTo(ctx.s1().toString());
        assertThat(first.get("attendance").asText()).isEqualTo("PRESENT");
        assertThat(first.get("privateNote").asText()).isEqualTo("secret");
        JsonNode e = first.get("entries").get(0);
        assertThat(e.get("id").asText()).isEqualTo(eid.toString());
        assertThat(e.get("kind").asText()).isEqualTo("NEW");
        assertThat(e.get("recordedBy").asText()).isEqualTo(ctx.teacher().id().toString());
        assertThat(e.get("privateNote").asText()).isEqualTo("private");
        assertThat(json.get("students").get(1).get("entries")).isEmpty();

        assertThat(segments(ctx.s1())).containsExactly("WARSH " + t1.startIdx() + ".." + t1.endIdx() + " m=" + D
            + " r=null lvl=" + ctx.levels().get(5) + " flag=false");
        assertThat(segments(ctx.s2())).isEmpty();
        assertThat(jdbc.queryForObject("select entry_date from quran_entry where id = ?", LocalDate.class, eid))
            .isEqualTo(D);

        var get = api.get(ctx.base() + "/" + sid, ctx.admin().accessToken());
        assertThat(get.statusCode()).as(get.body()).isEqualTo(200);
        assertThat(api.json(get)).isEqualTo(json);
    }

    @Test
    void putIsIdempotent() throws Exception {
        Ctx ctx = seed("ses-idem");
        Division t1 = thumn(1);
        UUID sid = UUID.randomUUID();
        String body = body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "NEW", t1.startIdx(), t1.endIdx(), ctx.levels().get(4))),
            student(ctx.s2(), "LATE", entry(UUID.randomUUID(), "NEW", 1, 5, ctx.levels().get(5))));

        JsonNode first = api.json(putOk(ctx, sid, body));
        List<String> segs1 = segments(ctx.s1());
        List<String> segs2 = segments(ctx.s2());
        JsonNode second = api.json(putOk(ctx, sid, body));

        assertThat(count("select count(*) from session where id = ?", sid)).isEqualTo(1);
        assertThat(count("select count(*) from quran_entry where session_id = ?", sid)).isEqualTo(2);
        assertThat(count("select count(*) from session_student where session_id = ?", sid)).isEqualTo(2);
        for (int i = 0; i < 2; i++) {
            assertThat(second.get("students").get(i).get("entries").get(0).get("recordedAt").asText())
                .isEqualTo(first.get("students").get(i).get("entries").get(0).get("recordedAt").asText());
        }
        assertThat(second.get("createdAt").asText()).isEqualTo(first.get("createdAt").asText());
        assertThat(segments(ctx.s1())).isEqualTo(segs1).isNotEmpty();
        assertThat(segments(ctx.s2())).isEqualTo(segs2).isNotEmpty();
        var list = api.json(api.get(ctx.base() + "?classId=" + ctx.cid(), ctx.teacher().accessToken()));
        assertThat(list).hasSize(1);
    }

    @Test
    void editReplacesEntries() throws Exception {
        Ctx ctx = seed("ses-edit");
        Division t1 = thumn(1);
        Division t2 = thumn(2);
        UUID sid = UUID.randomUUID();
        UUID e1 = UUID.randomUUID();
        UUID e2 = UUID.randomUUID();
        UUID lvl = ctx.levels().get(5);
        putOk(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(e1, "NEW", t1.startIdx(), t1.endIdx(), lvl),
                entry(e2, "NEW", t2.startIdx(), t2.endIdx(), lvl))));
        assertThat(segmentRanges(ctx.s1()).getLast()[1]).isEqualTo(t2.endIdx());

        // An admin edits the teacher's session and drops the second entry.
        var r = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(e1, "NEW", t1.startIdx(), t1.endIdx(), lvl))), ctx.admin());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        assertThat(api.json(r).get("teacherId").asText()).isEqualTo(ctx.teacher().id().toString());

        assertThat(count("select count(*) from quran_entry where session_id = ?", sid)).isEqualTo(1);
        assertThat(count("select count(*) from quran_entry where id = ?", e2)).isZero();
        List<int[]> ranges = segmentRanges(ctx.s1());
        assertThat(ranges).hasSize(1);
        assertThat(ranges.getFirst()).containsExactly(t1.startIdx(), t1.endIdx());

        // Dropping a student from the roster rebuilds them too.
        putOk(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D, student(ctx.s2(), "PRESENT")));
        assertThat(segments(ctx.s1())).isEmpty();
        assertThat(count("select count(*) from session_student where session_id = ?", sid)).isEqualTo(1);
    }

    @Test
    void lateUploadReplaysInDateOrder() throws Exception {
        Ctx ctx = seed("ses-late");
        Division t1 = thumn(1);
        UUID good = ctx.levels().get(5);
        UUID weak = ctx.levels().get(2);
        LocalDate day1 = D.minusDays(1);
        LocalDate day2 = D;

        // s1: day 2 uploaded before day 1.
        putOk(ctx, UUID.randomUUID(), body(ctx.cid(), BuiltInSubjects.QURAN_ID, day2,
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "REVISION", t1.startIdx(), t1.endIdx(), weak))));
        putOk(ctx, UUID.randomUUID(), body(ctx.cid(), BuiltInSubjects.QURAN_ID, day1,
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "NEW", t1.startIdx(), t1.endIdx(), good))));
        // s2: same history uploaded in date order.
        putOk(ctx, UUID.randomUUID(), body(ctx.cid(), BuiltInSubjects.QURAN_ID, day1,
            student(ctx.s2(), "PRESENT", entry(UUID.randomUUID(), "NEW", t1.startIdx(), t1.endIdx(), good))));
        putOk(ctx, UUID.randomUUID(), body(ctx.cid(), BuiltInSubjects.QURAN_ID, day2,
            student(ctx.s2(), "PRESENT", entry(UUID.randomUUID(), "REVISION", t1.startIdx(), t1.endIdx(), weak))));

        String expected = "WARSH " + t1.startIdx() + ".." + t1.endIdx() + " m=" + day1 + " r=" + day2
            + " lvl=" + weak + " flag=true";
        assertThat(segments(ctx.s2())).containsExactly(expected);
        assertThat(segments(ctx.s1())).isEqualTo(segments(ctx.s2()));
    }

    @Test
    void absentWithEntries400() throws Exception {
        Ctx ctx = seed("ses-absent");
        UUID sid = UUID.randomUUID();
        for (String attendance : List.of("ABSENT", "EXCUSED")) {
            var r = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
                student(ctx.s1(), attendance, entry(UUID.randomUUID(), "NEW", 1, 5, ctx.levels().get(5)))),
                ctx.teacher());
            assertThat(r.statusCode()).as(r.body()).isEqualTo(400);
            assertThat(r.headers().firstValue("Content-Type").orElse("")).contains("problem+json");
        }
        assertNothingWritten(sid, ctx.s1());
    }

    @Test
    void studentNotInClass400() throws Exception {
        Ctx ctx = seed("ses-notin");
        UUID otherClass = createClass(ctx.iid(), ctx.admin());
        UUID outsider = createStudent(ctx.iid(), ctx.admin(), otherClass, "Omar", "Outsider");
        UUID sid = UUID.randomUUID();
        var r = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT"), student(outsider, "PRESENT")), ctx.teacher());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(400);

        // Enrolled in the class, but only from after the session date.
        jdbc.update("update enrollment set start_date = ? where student_id = ?", D.plusDays(1), ctx.s2());
        var late = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D, student(ctx.s2(), "PRESENT")),
            ctx.teacher());
        assertThat(late.statusCode()).as(late.body()).isEqualTo(400);

        // Duplicate student in the body.
        var dup = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT"), student(ctx.s1(), "ABSENT")), ctx.teacher());
        assertThat(dup.statusCode()).as(dup.body()).isEqualTo(400);
        assertNothingWritten(sid, ctx.s1(), ctx.s2(), outsider);
    }

    @Test
    void foreignStudent404() throws Exception {
        Ctx ctx = seed("ses-fstud");
        Ctx other = seed("ses-fstud-b");
        api = new Api(port);
        UUID sid = UUID.randomUUID();
        var r = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT"), student(other.s1(), "PRESENT")), ctx.teacher());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(404);
        assertNothingWritten(sid, ctx.s1(), other.s1());
        assertThat(count("select count(*) from session_student where student_id = ?", other.s1())).isZero();
    }

    @Test
    void foreignRatingLevel404() throws Exception {
        Ctx ctx = seed("ses-flvl");
        Ctx other = seed("ses-flvl-b");
        UUID sid = UUID.randomUUID();
        var r = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "NEW", 1, 5, other.levels().get(5)))),
            ctx.teacher());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(404);
        assertNothingWritten(sid, ctx.s1());

        // Missing rating and BASELINE kind are 400s.
        var missing = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "NEW", 1, 5, null))), ctx.teacher());
        assertThat(missing.statusCode()).as(missing.body()).isEqualTo(400);
        var baseline = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "BASELINE", 1, 5, ctx.levels().get(5)))),
            ctx.teacher());
        assertThat(baseline.statusCode()).as(baseline.body()).isEqualTo(400);
        assertNothingWritten(sid, ctx.s1());
    }

    @Test
    void generalSubjectRejectsEntries400() throws Exception {
        Ctx ctx = seed("ses-general");
        UUID sid = UUID.randomUUID();
        var r = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.LESSON_ID, D,
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "NEW", 1, 5, ctx.levels().get(5)))),
            ctx.teacher());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(400);
        assertNothingWritten(sid, ctx.s1());

        // Attendance-only sessions of a GENERAL subject are fine.
        var ok = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.LESSON_ID, D, student(ctx.s1(), "PRESENT")),
            ctx.teacher());
        assertThat(ok.statusCode()).as(ok.body()).isEqualTo(200);
    }

    @Test
    void futureDate400() throws Exception {
        Ctx ctx = seed("ses-future");
        UUID sid = UUID.randomUUID();
        LocalDate future = LocalDate.now(ZoneOffset.UTC).plusDays(2);
        var r = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, future, student(ctx.s1(), "PRESENT")),
            ctx.teacher());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(400);
        var bad = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, "19-12-2026", student(ctx.s1(), "PRESENT")),
            ctx.teacher());
        assertThat(bad.statusCode()).as(bad.body()).isEqualTo(400);
        assertNothingWritten(sid, ctx.s1());
    }

    @Test
    void rangeOutOfBounds400() throws Exception {
        Ctx ctx = seed("ses-range");
        UUID sid = UUID.randomUUID();
        UUID lvl = ctx.levels().get(5);
        var r = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "NEW", 6200, 6215, lvl))), ctx.teacher());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(400);
        var reversed = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "NEW", 10, 5, lvl))), ctx.teacher());
        assertThat(reversed.statusCode()).as(reversed.body()).isEqualTo(400);
        var zero = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "NEW", 0, 5, lvl))), ctx.teacher());
        assertThat(zero.statusCode()).as(zero.body()).isEqualTo(400);
        assertNothingWritten(sid, ctx.s1());

        // The last Warsh ayah is in bounds.
        var ok = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "NEW", 6200, 6214, lvl))), ctx.teacher());
        assertThat(ok.statusCode()).as(ok.body()).isEqualTo(200);
    }

    @Test
    void entryIdUsedElsewhere409() throws Exception {
        Ctx ctx = seed("ses-eid");
        UUID lvl = ctx.levels().get(5);
        UUID eid = UUID.randomUUID();
        UUID first = UUID.randomUUID();
        putOk(ctx, first, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(eid, "NEW", 1, 5, lvl)), student(ctx.s2(), "PRESENT")));

        UUID second = UUID.randomUUID();
        var other = put(ctx, second, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(eid, "NEW", 1, 5, lvl))), ctx.teacher());
        assertThat(other.statusCode()).as(other.body()).isEqualTo(409);
        assertThat(count("select count(*) from session where id = ?", second)).isZero();

        // Same session, but the entry moves to another student.
        var moved = put(ctx, first, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT"), student(ctx.s2(), "PRESENT", entry(eid, "NEW", 1, 5, lvl))), ctx.teacher());
        assertThat(moved.statusCode()).as(moved.body()).isEqualTo(409);
        assertThat(jdbc.queryForObject("select student_id from quran_entry where id = ?", UUID.class, eid))
            .isEqualTo(ctx.s1());

        // A duplicate entry id inside one body is a 400.
        var dup = put(ctx, second, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(UUID.fromString("00000000-0000-4000-8000-0000000000aa"), "NEW", 1, 5, lvl)),
            student(ctx.s2(), "PRESENT", entry(UUID.fromString("00000000-0000-4000-8000-0000000000aa"), "NEW", 1, 5, lvl))),
            ctx.teacher());
        assertThat(dup.statusCode()).as(dup.body()).isEqualTo(400);
    }

    @Test
    void unassignedTeacher403() throws Exception {
        Ctx ctx = seed("ses-unassigned");
        TestUser stranger = TestUsers.register(api, "ses-unassigned-t2");
        TestTenants.addMember(memberships, ctx.iid(), stranger, Role.TEACHER);
        UUID sid = UUID.randomUUID();
        var r = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D, student(ctx.s1(), "PRESENT")), stranger);
        assertThat(r.statusCode()).as(r.body()).isEqualTo(403);
        assertNothingWritten(sid, ctx.s1());

        // Nor can they edit or delete the assigned teacher's session.
        putOk(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D, student(ctx.s1(), "PRESENT")));
        var edit = put(ctx, sid, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D, student(ctx.s1(), "ABSENT")), stranger);
        assertThat(edit.statusCode()).as(edit.body()).isEqualTo(403);
        var del = api.delete(ctx.base() + "/" + sid, stranger.accessToken());
        assertThat(del.statusCode()).as(del.body()).isEqualTo(403);
        // Reads are open to any member.
        assertThat(api.get(ctx.base() + "/" + sid, stranger.accessToken()).statusCode()).isEqualTo(200);
        assertThat(count("select count(*) from session where id = ?", sid)).isEqualTo(1);

        // An assigned teacher cannot move a session into a class they do not teach.
        UUID foreignClass = createClass(ctx.iid(), ctx.admin());
        var move = put(ctx, sid, body(foreignClass, BuiltInSubjects.QURAN_ID, D), ctx.teacher());
        assertThat(move.statusCode()).as(move.body()).isEqualTo(403);
    }

    @Test
    void disabledTeacherWithStaleAssignment403() throws Exception {
        Ctx ctx = seed("ses-stale");
        UUID sid = UUID.randomUUID();
        String body = body(ctx.cid(), BuiltInSubjects.QURAN_ID, D, student(ctx.s1(), "PRESENT"));

        // Demoted: still an ACTIVE member and still in class_teacher, but without the TEACHER role.
        Membership m = memberships.findById(ctx.membershipId()).orElseThrow();
        m.change(Set.of(), MembershipStatus.ACTIVE);
        memberships.save(m);
        assertThat(count("select count(*) from class_teacher where class_id = ? and user_id = ?",
            ctx.cid(), ctx.teacher().id())).isEqualTo(1);
        var demoted = put(ctx, sid, body, ctx.teacher());
        assertThat(demoted.statusCode()).as(demoted.body()).isEqualTo(403);
        assertNothingWritten(sid, ctx.s1());

        // Disabled through the API: no ACTIVE membership, so the institution itself is hidden (404, never 403).
        var disable = api.put("/api/v1/institutions/" + ctx.iid() + "/members/" + ctx.membershipId(),
            ctx.admin().accessToken(), "{\"roles\":[\"TEACHER\"],\"status\":\"DISABLED\"}");
        assertThat(disable.statusCode()).as(disable.body()).isEqualTo(200);
        var disabled = put(ctx, sid, body, ctx.teacher());
        assertThat(disabled.statusCode()).as(disabled.body()).isEqualTo(404);
        assertNothingWritten(sid, ctx.s1());
    }

    @Test
    void deleteRebuilds() throws Exception {
        Ctx ctx = seed("ses-del");
        Division t1 = thumn(1);
        UUID keep = UUID.randomUUID();
        UUID drop = UUID.randomUUID();
        putOk(ctx, keep, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D.minusDays(1),
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "NEW", 1, 3, ctx.levels().get(5)))));
        putOk(ctx, drop, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D,
            student(ctx.s1(), "PRESENT", entry(UUID.randomUUID(), "NEW", t1.startIdx(), t1.endIdx(), ctx.levels().get(5)))));
        assertThat(segmentRanges(ctx.s1()).getLast()[1]).isEqualTo(t1.endIdx());

        var d = api.delete(ctx.base() + "/" + drop, ctx.teacher().accessToken());
        assertThat(d.statusCode()).as(d.body()).isEqualTo(204);

        List<int[]> ranges = segmentRanges(ctx.s1());
        assertThat(ranges).hasSize(1);
        assertThat(ranges.getFirst()).containsExactly(1, 3);
        assertThat(count("select count(*) from quran_entry where session_id = ?", drop)).isZero();
        assertThat(count("select count(*) from session_student where session_id = ?", drop)).isZero();
        assertThat(api.get(ctx.base() + "/" + drop, ctx.admin().accessToken()).statusCode()).isEqualTo(404);
        assertThat(api.delete(ctx.base() + "/" + drop, ctx.admin().accessToken()).statusCode()).isEqualTo(404);

        var d2 = api.delete(ctx.base() + "/" + keep, ctx.admin().accessToken());
        assertThat(d2.statusCode()).as(d2.body()).isEqualTo(204);
        assertThat(segments(ctx.s1())).isEmpty();
    }

    @Test
    void listFiltersByClassAndDates() throws Exception {
        Ctx ctx = seed("ses-list");
        UUID otherClass = createClass(ctx.iid(), ctx.admin());
        UUID a = UUID.randomUUID();
        UUID b = UUID.randomUUID();
        UUID c = UUID.randomUUID();
        UUID other = UUID.randomUUID();
        putOk(ctx, a, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D.minusDays(3), student(ctx.s1(), "PRESENT")));
        putOk(ctx, b, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D.minusDays(2),
            student(ctx.s1(), "LATE", entry(UUID.randomUUID(), "NEW", 1, 3, ctx.levels().get(5)),
                entry(UUID.randomUUID(), "REVISION", 1, 3, ctx.levels().get(4))),
            student(ctx.s2(), "EXCUSED")));
        putOk(ctx, c, body(ctx.cid(), BuiltInSubjects.QURAN_ID, D.minusDays(1), student(ctx.s2(), "ABSENT")));
        var o = put(ctx, other, body(otherClass, BuiltInSubjects.LESSON_ID, D.minusDays(2)), ctx.admin());
        assertThat(o.statusCode()).as(o.body()).isEqualTo(200);

        var all = api.json(api.get(ctx.base() + "?classId=" + ctx.cid(), ctx.teacher().accessToken()));
        assertThat(ids(all)).containsExactly(c.toString(), b.toString(), a.toString());

        JsonNode itemB = all.get(1);
        assertThat(itemB.get("classId").asText()).isEqualTo(ctx.cid().toString());
        assertThat(itemB.get("subjectId").asText()).isEqualTo(BuiltInSubjects.QURAN_ID.toString());
        assertThat(itemB.get("teacherId").asText()).isEqualTo(ctx.teacher().id().toString());
        assertThat(itemB.get("date").asText()).isEqualTo(D.minusDays(2).toString());
        assertThat(itemB.get("note").asText()).isEqualTo("session note");
        assertThat(itemB.get("presentCount").asInt()).isEqualTo(1);
        assertThat(itemB.get("absentCount").asInt()).isEqualTo(1);
        assertThat(itemB.get("entryCount").asInt()).isEqualTo(2);
        assertThat(itemB.has("students")).isFalse();

        String day = D.minusDays(2).toString();
        var oneDay = api.json(api.get(ctx.base() + "?classId=" + ctx.cid() + "&from=" + day + "&to=" + day,
            ctx.teacher().accessToken()));
        assertThat(ids(oneDay)).containsExactly(b.toString());
        var allClasses = api.json(api.get(ctx.base() + "?from=" + day + "&to=" + day, ctx.teacher().accessToken()));
        assertThat(ids(allClasses)).containsExactlyInAnyOrder(b.toString(), other.toString());
        var since = api.json(api.get(ctx.base() + "?classId=" + ctx.cid() + "&from=" + day, ctx.admin().accessToken()));
        assertThat(ids(since)).containsExactly(c.toString(), b.toString());
        var until = api.json(api.get(ctx.base() + "?classId=" + ctx.cid() + "&to=" + day, ctx.admin().accessToken()));
        assertThat(ids(until)).containsExactly(b.toString(), a.toString());
    }

    private static List<String> ids(JsonNode list) {
        List<String> ids = new ArrayList<>();
        list.forEach(n -> ids.add(n.get("id").asText()));
        return ids;
    }

    @Test
    void sessionIdOfOtherInstitution404() throws Exception {
        Ctx a = seed("ses-iso-a");
        Ctx b = seed("ses-iso-b");
        UUID sid = UUID.randomUUID();
        putOk(b, sid, body(b.cid(), BuiltInSubjects.QURAN_ID, D,
            student(b.s1(), "PRESENT", entry(UUID.randomUUID(), "NEW", 1, 5, b.levels().get(5)))));
        String before = api.get(b.base() + "/" + sid, b.admin().accessToken()).body();
        List<String> segsBefore = segments(b.s1());

        var r = put(a, sid, body(a.cid(), BuiltInSubjects.QURAN_ID, D, student(a.s1(), "PRESENT")), a.admin());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(404);
        assertThat(api.get(a.base() + "/" + sid, a.admin().accessToken()).statusCode()).isEqualTo(404);
        assertThat(api.delete(a.base() + "/" + sid, a.admin().accessToken()).statusCode()).isEqualTo(404);

        assertThat(api.get(b.base() + "/" + sid, b.admin().accessToken()).body()).isEqualTo(before);
        assertThat(segments(b.s1())).isEqualTo(segsBefore);
        assertThat(count("select count(*) from session_student where session_id = ? and student_id = ?", sid, a.s1()))
            .isZero();
    }

    /**
     * Two uploads of different sessions reusing one new entry id: exactly one wins, the other gets 409, never 500.
     * Run for the same student (serialised by the student lock, caught by the pre-check) and for two students (no
     * shared lock, so the loser may only find out from the primary key).
     */
    @Test
    void concurrentSessionsReusingAnEntryIdGetOne409() throws Exception {
        Ctx ctx = seed("ses-race");
        ExecutorService pool = Executors.newFixedThreadPool(2);
        try {
            for (int round = 0; round < 6; round++) {
                UUID entryId = UUID.randomUUID();
                UUID other = round % 2 == 0 ? ctx.s1() : ctx.s2();
                String first = body(ctx.cid(), BuiltInSubjects.QURAN_ID, D.minusDays(round),
                    student(ctx.s1(), "PRESENT", entry(entryId, "NEW", 1, 5, ctx.levels().get(5))));
                String second = body(ctx.cid(), BuiltInSubjects.QURAN_ID, D.minusDays(round),
                    student(other, "PRESENT", entry(entryId, "NEW", 1, 5, ctx.levels().get(5))));
                CountDownLatch go = new CountDownLatch(1);
                Callable<HttpResponse<String>> a = () -> {
                    go.await();
                    return put(ctx, UUID.randomUUID(), first, ctx.teacher());
                };
                Callable<HttpResponse<String>> b = () -> {
                    go.await();
                    return put(ctx, UUID.randomUUID(), second, ctx.teacher());
                };
                Future<HttpResponse<String>> fa = pool.submit(a);
                Future<HttpResponse<String>> fb = pool.submit(b);
                go.countDown();
                HttpResponse<String> ra = fa.get(30, TimeUnit.SECONDS);
                HttpResponse<String> rb = fb.get(30, TimeUnit.SECONDS);
                List<Integer> codes = new ArrayList<>(List.of(ra.statusCode(), rb.statusCode()));
                codes.sort(null);
                assertThat(codes).as("round " + round + ": " + ra.body() + " / " + rb.body()).containsExactly(200, 409);
                HttpResponse<String> lost = ra.statusCode() == 409 ? ra : rb;
                assertThat(lost.body()).contains("Entry id already used");
                assertThat(count("select count(*) from quran_entry where id = ?", entryId)).isEqualTo(1);
            }
        } finally {
            pool.shutdownNow();
        }
    }
}
