package org.schoolfollowup.home.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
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
class HomeIT {

    private static final JsonMapper MAPPER = new JsonMapper();
    /** The server's today: the institution's timezone (the default, Africa/Algiers), not UTC. */
    private static final LocalDate TODAY = LocalDate.now(ZoneId.of("Africa/Algiers"));
    private static final UUID QURAN = BuiltInSubjects.QURAN_ID;

    @LocalServerPort
    int port;

    @Autowired
    QuranReference quran;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    MembershipRepository memberships;

    Api api;

    record Ctx(UUID iid, TestUser admin, Map<Integer, UUID> levels) {
        String base() {
            return "/api/v1/institutions/" + iid;
        }
    }

    private Ctx seed(String prefix) throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, prefix + "-admin");
        return ctx(TestTenants.institution(api, admin), admin);
    }

    private Ctx ctx(UUID iid, TestUser admin) throws Exception {
        Map<Integer, UUID> levels = new HashMap<>();
        for (JsonNode l : api.json(api.get("/api/v1/institutions/" + iid + "/rating-scale", admin.accessToken()))) {
            levels.put(l.get("rank").asInt(), UUID.fromString(l.get("id").asText()));
        }
        return new Ctx(iid, admin, levels);
    }

    private UUID newClass(Ctx ctx, String name) throws Exception {
        var c = api.post(ctx.base() + "/classes", ctx.admin().accessToken(), "{\"name\":\"" + name + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        return UUID.fromString(api.json(c).get("id").asText());
    }

    private void teachers(Ctx ctx, UUID cid, UUID... userIds) throws Exception {
        List<String> ids = new ArrayList<>();
        for (UUID u : userIds) {
            ids.add("\"" + u + "\"");
        }
        var r = api.put(ctx.base() + "/classes/" + cid + "/teachers", ctx.admin().accessToken(),
            "{\"userIds\":[" + String.join(",", ids) + "]}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    /** A student in the class, enrolled 60 days ago. */
    private UUID student(Ctx ctx, UUID cid, String first, String last) throws Exception {
        var s = api.post(ctx.base() + "/students", ctx.admin().accessToken(),
            "{\"firstName\":\"" + first + "\",\"lastName\":\"" + last + "\",\"gender\":\"MALE\","
                + "\"direction\":\"BACKWARD\",\"trackingUnit\":\"SMALL\",\"classId\":\"" + cid + "\"}");
        assertThat(s.statusCode()).as(s.body()).isEqualTo(201);
        UUID id = UUID.fromString(api.json(s).get("id").asText());
        jdbc.update("update enrollment set start_date = start_date - 60 where student_id = ?", id);
        return id;
    }

    private Division division(DivisionKind kind, int number) {
        return quran.structure(Riwaya.WARSH).divisions(kind).get(number - 1);
    }

    private Map<String, Object> entry(Ctx ctx, String kind, Division d, int rank) {
        Map<String, Object> e = new LinkedHashMap<>();
        e.put("id", UUID.randomUUID().toString());
        e.put("kind", kind);
        e.put("fromIdx", d.startIdx());
        e.put("toIdx", d.endIdx());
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

    private Map<String, Object> row(UUID studentId, String attendance) {
        return row(studentId, attendance, List.of());
    }

    private void session(Ctx ctx, UUID cid, LocalDate date, List<Map<String, Object>> rows) throws Exception {
        Map<String, Object> b = new LinkedHashMap<>();
        b.put("classId", cid.toString());
        b.put("subjectId", QURAN.toString());
        b.put("date", date.toString());
        b.put("students", rows);
        var r = api.put(ctx.base() + "/sessions/" + UUID.randomUUID(), ctx.admin().accessToken(),
            MAPPER.writeValueAsString(b));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    private String homeBody(UUID iid, TestUser user) throws Exception {
        var r = api.get("/api/v1/institutions/" + iid + "/home", user.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return r.body();
    }

    private JsonNode home(UUID iid, TestUser user) throws Exception {
        return MAPPER.readTree(homeBody(iid, user));
    }

    private JsonNode byClass(JsonNode classes, UUID cid) {
        for (JsonNode c : classes) {
            if (c.get("classId").asText().equals(cid.toString())) {
                return c;
            }
        }
        throw new AssertionError("class " + cid + " not listed in " + classes);
    }

    private TestUser member(Ctx ctx, String prefix, Role... roles) throws Exception {
        TestUser u = TestUsers.register(api, prefix);
        TestTenants.addMember(memberships, ctx.iid(), u, roles);
        return u;
    }

    // --- sections by role ---

    @Test
    void teacherGetsTeacherSectionOnly() throws Exception {
        Ctx ctx = seed("home-teacher");
        TestUser teacher = member(ctx, "home-teacher-t", Role.TEACHER);
        UUID a = newClass(ctx, "Alpha");
        UUID b = newClass(ctx, "Beta");
        newClass(ctx, "Gamma"); // not theirs
        teachers(ctx, a, teacher.id());
        teachers(ctx, b, teacher.id());

        JsonNode h = home(ctx.iid(), teacher);
        assertThat(h.get("institutionId").asText()).isEqualTo(ctx.iid().toString());
        assertThat(h.get("institutionName").asText()).startsWith("Institution ");
        assertThat(h.get("today").asText()).isEqualTo(TODAY.toString());
        assertThat(h.get("admin").isNull()).isTrue();
        assertThat(h.get("teacher").get("classCount").asInt()).isEqualTo(2);
        JsonNode classes = h.get("teacher").get("classes");
        assertThat(classes).hasSize(2);
        assertThat(classes.get(0).get("name").asText()).isEqualTo("Alpha");
        assertThat(classes.get(1).get("name").asText()).isEqualTo("Beta");
        assertThat(h.get("unreadNotifications").asInt()).isZero();
    }

    @Test
    void adminOnlyGetsAdminSectionOnly() throws Exception {
        Ctx ctx = seed("home-admin");
        TestUser admin = member(ctx, "home-admin-a", Role.ADMIN);
        newClass(ctx, "Alpha");

        JsonNode h = home(ctx.iid(), admin);
        assertThat(h.get("teacher").isNull()).isTrue();
        assertThat(h.get("admin").isNull()).isFalse();
        assertThat(h.get("admin").get("classCount").asInt()).isEqualTo(1);
    }

    @Test
    void adminTeacherGetsBoth() throws Exception {
        Ctx ctx = seed("home-both");
        UUID a = newClass(ctx, "Alpha");
        newClass(ctx, "Beta");
        teachers(ctx, a, ctx.admin().id());

        JsonNode h = home(ctx.iid(), ctx.admin());
        assertThat(h.get("teacher").isNull()).isFalse();
        assertThat(h.get("admin").isNull()).isFalse();
        assertThat(h.get("teacher").get("classCount").asInt()).isEqualTo(1);
        assertThat(h.get("admin").get("classCount").asInt()).isEqualTo(2);
    }

    // --- today and last session ---

    @Test
    void recordedTodayAndLastSession() throws Exception {
        Ctx ctx = seed("home-today");
        UUID a = newClass(ctx, "Alpha");
        UUID b = newClass(ctx, "Beta");
        teachers(ctx, a, ctx.admin().id());
        teachers(ctx, b, ctx.admin().id());
        UUID sa = student(ctx, a, "Amy", "Alaoui");
        UUID sb = student(ctx, b, "Bob", "Bakri");
        session(ctx, a, TODAY.minusDays(2), List.of(row(sa, "PRESENT")));
        session(ctx, a, TODAY, List.of(row(sa, "PRESENT")));
        session(ctx, b, TODAY.minusDays(5), List.of(row(sb, "PRESENT")));
        session(ctx, b, TODAY.minusDays(3), List.of(row(sb, "PRESENT")));

        JsonNode t = home(ctx.iid(), ctx.admin()).get("teacher");
        JsonNode ca = byClass(t.get("classes"), a);
        JsonNode cb = byClass(t.get("classes"), b);
        assertThat(ca.get("recordedToday").asBoolean()).isTrue();
        assertThat(ca.get("lastSessionDate").asText()).isEqualTo(TODAY.toString());
        assertThat(ca.get("studentCount").asInt()).isEqualTo(1);
        assertThat(cb.get("recordedToday").asBoolean()).isFalse();
        assertThat(cb.get("lastSessionDate").asText()).isEqualTo(TODAY.minusDays(3).toString());
        assertThat(t.get("recordedTodayCount").asInt()).isEqualTo(1);
    }

    // --- attendance ---

    @Test
    void attendanceExcludesExcusedAndCountsLate() throws Exception {
        Ctx ctx = seed("home-att");
        UUID a = newClass(ctx, "Alpha");
        teachers(ctx, a, ctx.admin().id());
        List<UUID> s = new ArrayList<>();
        for (int i = 0; i < 5; i++) {
            s.add(student(ctx, a, "S" + i, "Att"));
        }
        // PRESENT 6, LATE 2, ABSENT 2, EXCUSED 5 -> 8 / 10
        session(ctx, a, TODAY.minusDays(6), s.stream().map(id -> row(id, "PRESENT")).toList());
        session(ctx, a, TODAY.minusDays(3), List.of(row(s.get(0), "PRESENT"), row(s.get(1), "LATE"),
            row(s.get(2), "LATE"), row(s.get(3), "ABSENT"), row(s.get(4), "ABSENT")));
        session(ctx, a, TODAY, s.stream().map(id -> row(id, "EXCUSED")).toList());

        String body = homeBody(ctx.iid(), ctx.admin());
        JsonNode h = MAPPER.readTree(body);
        assertThat(h.get("teacher").get("attendanceRate7d").asDouble()).isEqualTo(0.8);
        assertThat(body).contains("\"attendanceRate7d\":0.8000");
        assertThat(h.get("teacher").get("attendanceRatePrevious7d").isNull()).isTrue();
        assertThat(h.get("admin").get("attendanceRate7d").asDouble()).isEqualTo(0.8);
    }

    @Test
    void previousWeekIsDays8To14() throws Exception {
        Ctx ctx = seed("home-prev");
        UUID a = newClass(ctx, "Alpha");
        teachers(ctx, a, ctx.admin().id());
        UUID s = student(ctx, a, "Amy", "Alaoui");
        session(ctx, a, TODAY.minusDays(7), List.of(row(s, "PRESENT")));
        session(ctx, a, TODAY.minusDays(13), List.of(row(s, "ABSENT")));
        session(ctx, a, TODAY.minusDays(14), List.of(row(s, "PRESENT")));

        JsonNode t = home(ctx.iid(), ctx.admin()).get("teacher");
        assertThat(t.get("attendanceRate7d").isNull()).isTrue();
        assertThat(t.get("attendanceRatePrevious7d").asDouble()).isEqualTo(0.5);
    }

    // --- new hizb ---

    @Test
    void newHizbCountsThisMonthOnlyAndSkipsBaseline() throws Exception {
        Ctx ctx = seed("home-hizb");
        UUID a = newClass(ctx, "Alpha");
        teachers(ctx, a, ctx.admin().id());
        UUID s = student(ctx, a, "Amy", "Alaoui");
        Division h60 = division(DivisionKind.HIZB, 60);
        Division h50 = division(DivisionKind.HIZB, 50);
        LocalDate monthStart = TODAY.withDayOfMonth(1);
        // a baseline this month adds nothing
        var bl = api.post(ctx.base() + "/students/" + s + "/baseline", ctx.admin().accessToken(),
            "{\"date\":\"" + monthStart + "\",\"ranges\":[{\"fromIdx\":" + h50.startIdx() + ",\"toIdx\":"
                + h50.endIdx() + "}]}");
        assertThat(bl.statusCode()).as(bl.body()).isEqualTo(200);
        // a whole hizb memorized this month counts once, even when memorized again later in the month
        session(ctx, a, monthStart, List.of(row(s, "PRESENT", List.of(entry(ctx, "NEW", h60, 4)))));
        session(ctx, a, TODAY, List.of(row(s, "PRESENT", List.of(entry(ctx, "NEW", h60, 5)))));

        String body = homeBody(ctx.iid(), ctx.admin());
        assertThat(MAPPER.readTree(body).get("teacher").get("newHizbThisMonth").asDouble()).isEqualTo(1.0);
        assertThat(body).contains("\"newHizbThisMonth\":1.0");
    }

    // --- follow-up ---

    @Test
    void followUpListsReasonsInPriorityOrder() throws Exception {
        Ctx ctx = seed("home-fu");
        UUID a = newClass(ctx, "Alpha");
        teachers(ctx, a, ctx.admin().id());
        UUID noNew = student(ctx, a, "Aa", "NoNew");
        UUID weak = student(ctx, a, "Bb", "Weak");
        UUID absent = student(ctx, a, "Cc", "Absent");
        UUID ok = student(ctx, a, "Dd", "Fine");
        Division t480 = division(DivisionKind.THUMN, 480);
        Division t479 = division(DivisionKind.THUMN, 479);
        var bl = api.post(ctx.base() + "/students/" + weak + "/baseline", ctx.admin().accessToken(),
            "{\"date\":\"" + TODAY.minusDays(9) + "\",\"ranges\":[{\"fromIdx\":" + t480.startIdx() + ",\"toIdx\":"
                + t480.endIdx() + "}]}");
        assertThat(bl.statusCode()).as(bl.body()).isEqualTo(200);
        session(ctx, a, TODAY.minusDays(2), List.of(
            row(noNew, "PRESENT"),
            row(weak, "PRESENT", List.of(entry(ctx, "REVISION", t480, 2))),
            row(absent, "ABSENT"),
            row(ok, "PRESENT", List.of(entry(ctx, "NEW", t479, 5)))));
        session(ctx, a, TODAY.minusDays(1), List.of(
            row(noNew, "LATE"), row(weak, "PRESENT"), row(absent, "ABSENT"), row(ok, "PRESENT")));

        JsonNode t = home(ctx.iid(), ctx.admin()).get("teacher");
        JsonNode fu = t.get("followUp");
        assertThat(fu).hasSize(3);
        assertThat(t.get("followUpCount").asInt()).isEqualTo(3);
        assertThat(fu.get(0).get("studentId").asText()).isEqualTo(absent.toString());
        assertThat(fu.get(0).get("reason").asText()).isEqualTo("ABSENT_TWICE");
        assertThat(fu.get(1).get("studentId").asText()).isEqualTo(weak.toString());
        assertThat(fu.get(1).get("reason").asText()).isEqualTo("WEAK_REVISION");
        assertThat(fu.get(2).get("studentId").asText()).isEqualTo(noNew.toString());
        assertThat(fu.get(2).get("reason").asText()).isEqualTo("NO_NEW_MEMORIZATION");
        assertThat(fu.get(2).get("firstName").asText()).isEqualTo("Aa");
        assertThat(fu.get(2).get("lastName").asText()).isEqualTo("NoNew");
        assertThat(fu.get(2).get("classId").asText()).isEqualTo(a.toString());
        assertThat(fu.get(2).get("className").asText()).isEqualTo("Alpha");
    }

    @Test
    void movedStudentJudgedInCurrentClassOnly() throws Exception {
        Ctx ctx = seed("home-move");
        UUID old = newClass(ctx, "Old");
        UUID now = newClass(ctx, "New");
        teachers(ctx, old, ctx.admin().id());
        teachers(ctx, now, ctx.admin().id());
        UUID s = student(ctx, old, "Amy", "Alaoui");
        session(ctx, old, TODAY.minusDays(8), List.of(row(s, "ABSENT")));
        session(ctx, old, TODAY.minusDays(7), List.of(row(s, "ABSENT")));
        var mv = api.post(ctx.base() + "/students/" + s + "/move-class", ctx.admin().accessToken(),
            "{\"classId\":\"" + now + "\",\"date\":\"" + TODAY.minusDays(5) + "\"}");
        assertThat(mv.statusCode()).as(mv.body()).isEqualTo(200);
        session(ctx, now, TODAY.minusDays(2), List.of(row(s, "PRESENT")));

        JsonNode t = home(ctx.iid(), ctx.admin()).get("teacher");
        assertThat(t.get("followUp")).isEmpty();
        assertThat(t.get("followUpCount").asInt()).isZero();
    }

    // --- admin ---

    @Test
    void staleClassesSevenDaysOrMore() throws Exception {
        Ctx ctx = seed("home-stale");
        UUID seven = newClass(ctx, "Seven");
        UUID six = newClass(ctx, "Six");
        UUID never = newClass(ctx, "Zz Never");
        UUID s7 = student(ctx, seven, "Amy", "Alaoui");
        UUID s6 = student(ctx, six, "Bob", "Bakri");
        session(ctx, seven, TODAY.minusDays(7), List.of(row(s7, "PRESENT")));
        session(ctx, six, TODAY.minusDays(6), List.of(row(s6, "PRESENT")));

        JsonNode stale = home(ctx.iid(), ctx.admin()).get("admin").get("staleClasses");
        assertThat(stale).hasSize(2);
        assertThat(stale.get(0).get("classId").asText()).isEqualTo(never.toString());
        assertThat(stale.get(0).get("name").asText()).isEqualTo("Zz Never");
        assertThat(stale.get(0).get("lastSessionDate").isNull()).isTrue();
        assertThat(stale.get(1).get("classId").asText()).isEqualTo(seven.toString());
        assertThat(stale.get(1).get("lastSessionDate").asText()).isEqualTo(TODAY.minusDays(7).toString());
    }

    @Test
    void adminTotals() throws Exception {
        Ctx ctx = seed("home-totals");
        UUID a = newClass(ctx, "Alpha");
        UUID archived = newClass(ctx, "Archived");
        var del = api.delete(ctx.base() + "/classes/" + archived, ctx.admin().accessToken());
        assertThat(del.statusCode()).as(del.body()).isIn(200, 204);
        UUID s1 = student(ctx, a, "Amy", "Alaoui");
        UUID s2 = student(ctx, a, "Bob", "Bakri");
        UUID gone = student(ctx, a, "Cid", "Gone");
        var off = api.delete(ctx.base() + "/students/" + gone, ctx.admin().accessToken());
        assertThat(off.statusCode()).as(off.body()).isIn(200, 204);
        session(ctx, a, TODAY.minusDays(7), List.of(row(s1, "PRESENT")));
        session(ctx, a, TODAY.minusDays(6), List.of(row(s1, "PRESENT"), row(s2, "ABSENT")));
        session(ctx, a, TODAY, List.of(row(s1, "PRESENT"), row(s2, "PRESENT")));
        var inv = api.post(ctx.base() + "/invitations", ctx.admin().accessToken(),
            "{\"email\":\"home-inv-" + UUID.randomUUID() + "@example.com\",\"role\":\"TEACHER\"}");
        assertThat(inv.statusCode()).as(inv.body()).isEqualTo(201);
        var parent = api.post(ctx.base() + "/students/" + s1 + "/parents", ctx.admin().accessToken(),
            "{\"email\":\"home-pinv-" + UUID.randomUUID() + "@example.com\",\"relation\":\"FATHER\"}");
        assertThat(parent.statusCode()).as(parent.body()).isEqualTo(200);
        assertThat(api.json(parent).get("status").asText()).isEqualTo("INVITED");

        JsonNode ad = home(ctx.iid(), ctx.admin()).get("admin");
        assertThat(ad.get("studentCount").asInt()).isEqualTo(2);
        assertThat(ad.get("classCount").asInt()).isEqualTo(1);
        assertThat(ad.get("sessionsLast7Days").asInt()).isEqualTo(2);
        assertThat(ad.get("pendingInvitations").asInt()).isEqualTo(1);
        assertThat(ad.get("attendanceRate7d").asDouble()).isEqualTo(0.75);
    }

    @Test
    void adminWeekTotalsLeaveArchivedClassesOut() throws Exception {
        Ctx ctx = seed("home-archived-week");
        UUID kept = newClass(ctx, "Kept");
        UUID old = newClass(ctx, "Old");
        UUID k1 = student(ctx, kept, "Amy", "Alaoui");
        UUID o1 = student(ctx, old, "Omar", "Ouali");
        session(ctx, kept, TODAY.minusDays(1), List.of(row(k1, "PRESENT")));
        session(ctx, old, TODAY.minusDays(2), List.of(row(o1, "ABSENT")));
        session(ctx, old, TODAY, List.of(row(o1, "ABSENT")));
        // A class is archived once empty.
        var off = api.delete(ctx.base() + "/students/" + o1, ctx.admin().accessToken());
        assertThat(off.statusCode()).as(off.body()).isIn(200, 204);
        var del = api.delete(ctx.base() + "/classes/" + old, ctx.admin().accessToken());
        assertThat(del.statusCode()).as(del.body()).isIn(200, 204);

        JsonNode ad = home(ctx.iid(), ctx.admin()).get("admin");
        assertThat(ad.get("classCount").asInt()).isEqualTo(1);
        assertThat(ad.get("sessionsLast7Days").asInt()).isEqualTo(1);
        assertThat(ad.get("attendanceRate7d").asDouble()).isEqualTo(1.0);
    }

    // --- empty and unread ---

    @Test
    void emptyInstitutionHasNullRates() throws Exception {
        Ctx ctx = seed("home-empty");
        String body = homeBody(ctx.iid(), ctx.admin());
        JsonNode h = MAPPER.readTree(body);
        JsonNode t = h.get("teacher");
        assertThat(t.get("attendanceRate7d").isNull()).isTrue();
        assertThat(t.get("attendanceRatePrevious7d").isNull()).isTrue();
        assertThat(t.get("newHizbThisMonth").asDouble()).isZero();
        assertThat(body).contains("\"newHizbThisMonth\":0.0");
        assertThat(t.get("classCount").asInt()).isZero();
        assertThat(t.get("classes")).isEmpty();
        assertThat(t.get("followUp")).isEmpty();
        JsonNode ad = h.get("admin");
        assertThat(ad.get("attendanceRate7d").isNull()).isTrue();
        assertThat(ad.get("studentCount").asInt()).isZero();
        assertThat(ad.get("classCount").asInt()).isZero();
        assertThat(ad.get("sessionsLast7Days").asInt()).isZero();
        assertThat(ad.get("staleClasses")).isEmpty();
        assertThat(ad.get("pendingInvitations").asInt()).isZero();
    }

    @Test
    void unreadCountIncluded() throws Exception {
        Ctx ctx = seed("home-unread");
        UUID a = newClass(ctx, "Alpha");
        UUID s = student(ctx, a, "Amy", "Alaoui");
        for (boolean read : List.of(false, false, true)) {
            jdbc.update("insert into notification (id, user_id, type, student_id, session_id, institution_id,"
                    + " title_ar, body_ar, read_at, created_at) values (?, ?, 'SESSION_RECORDED', ?, ?, ?, 't', 'b', ?, ?)",
                UUID.randomUUID(), ctx.admin().id(), s, UUID.randomUUID(), ctx.iid(),
                read ? java.sql.Timestamp.from(Instant.now()) : null, java.sql.Timestamp.from(Instant.now()));
        }
        assertThat(home(ctx.iid(), ctx.admin()).get("unreadNotifications").asInt()).isEqualTo(2);
    }

    // --- tenancy isolation ---

    @Test
    void otherInstitutionsDataNeverCounted() throws Exception {
        Ctx a = seed("home-iso-a");
        TestUser user = a.admin();
        UUID ca = newClass(a, "Alpha");
        teachers(a, ca, user.id());
        UUID sa = student(a, ca, "Amy", "Alaoui");
        session(a, ca, TODAY.minusDays(1), List.of(row(sa, "PRESENT")));
        String before = homeBody(a.iid(), user);

        TestUser adminB = TestUsers.register(api, "home-iso-b");
        Ctx b = ctx(TestTenants.institution(api, adminB), adminB);
        TestTenants.addMember(memberships, b.iid(), user, Role.ADMIN, Role.TEACHER);
        UUID cb = newClass(b, "Alpha");
        UUID cb2 = newClass(b, "Beta");
        teachers(b, cb, user.id());
        UUID sb1 = student(b, cb, "Bob", "Bakri");
        UUID sb2 = student(b, cb, "Cid", "Cherif");
        session(b, cb, TODAY.minusDays(2), List.of(row(sb1, "ABSENT"), row(sb2, "PRESENT",
            List.of(entry(b, "NEW", division(DivisionKind.HIZB, 60), 5)))));
        session(b, cb, TODAY, List.of(row(sb1, "ABSENT"), row(sb2, "LATE")));
        var inv = api.post(b.base() + "/invitations", adminB.accessToken(),
            "{\"email\":\"home-iso-" + UUID.randomUUID() + "@example.com\",\"role\":\"TEACHER\"}");
        assertThat(inv.statusCode()).as(inv.body()).isEqualTo(201);

        assertThat(homeBody(a.iid(), user)).as("A's home after B changed").isEqualTo(before);
        JsonNode hb = home(b.iid(), user);
        assertThat(hb.get("teacher").get("classCount").asInt()).isEqualTo(1);
        assertThat(hb.get("teacher").get("followUpCount").asInt()).isEqualTo(1);
        assertThat(hb.get("admin").get("classCount").asInt()).isEqualTo(2);
        assertThat(hb.get("admin").get("pendingInvitations").asInt()).isEqualTo(1);
        assertThat(cb2).isNotNull();
    }

    @Test
    void nonMember404() throws Exception {
        Ctx ctx = seed("home-404");
        TestUser stranger = TestUsers.register(api, "home-404-x");
        var r = api.get(ctx.base() + "/home", stranger.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(404);
        var unknown = api.get("/api/v1/institutions/" + UUID.randomUUID() + "/home", ctx.admin().accessToken());
        assertThat(unknown.statusCode()).as(unknown.body()).isEqualTo(404);
    }

    @Test
    void disabledMember404() throws Exception {
        Ctx ctx = seed("home-disabled");
        TestUser teacher = TestUsers.register(api, "home-disabled-t");
        UUID mid = TestTenants.addMember(memberships, ctx.iid(), teacher, Role.TEACHER).getId();
        assertThat(api.get(ctx.base() + "/home", teacher.accessToken()).statusCode()).isEqualTo(200);
        var d = api.put(ctx.base() + "/members/" + mid, ctx.admin().accessToken(),
            "{\"roles\":[\"TEACHER\"],\"status\":\"DISABLED\"}");
        assertThat(d.statusCode()).as(d.body()).isEqualTo(200);
        var r = api.get(ctx.base() + "/home", teacher.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(404);
    }

    @Test
    void parentWithoutMembership404() throws Exception {
        Ctx ctx = seed("home-parent");
        UUID a = newClass(ctx, "Alpha");
        UUID s = student(ctx, a, "Amy", "Alaoui");
        TestUser parent = TestUsers.register(api, "home-parent-p");
        jdbc.update("update app_user set email_verified = true where id = ?", parent.id());
        var link = api.post(ctx.base() + "/students/" + s + "/parents", ctx.admin().accessToken(),
            "{\"email\":\"" + parent.email() + "\",\"relation\":\"MOTHER\"}");
        assertThat(link.statusCode()).as(link.body()).isEqualTo(200);
        assertThat(api.json(link).get("status").asText()).isEqualTo("LINKED");

        var r = api.get(ctx.base() + "/home", parent.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(404);
    }
}
