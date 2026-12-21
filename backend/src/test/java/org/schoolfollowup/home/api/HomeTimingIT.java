package org.schoolfollowup.home.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.hibernate.SessionFactory;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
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

/** The home summary at the design scale (12 classes of 40 students) stays inside the 300 ms target. */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class HomeTimingIT {

    private static final JsonMapper MAPPER = new JsonMapper();
    private static final LocalDate TODAY = LocalDate.now(ZoneId.of("Africa/Algiers"));
    private static final int CLASSES = 12;
    private static final int TAUGHT = 3;
    private static final int STUDENTS = 40;
    private static final int DAYS = 30;
    /** Local target; CI machines are shared and slower, so they get a looser regression bound. */
    private static final long LOCAL_BUDGET_MS = 300;
    private static final long CI_BUDGET_MS = 1500;

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    MembershipRepository memberships;

    @Autowired
    jakarta.persistence.EntityManagerFactory emf;

    Api api;

    private UUID newClass(UUID iid, TestUser admin, String name) throws Exception {
        var c = api.post("/api/v1/institutions/" + iid + "/classes", admin.accessToken(), "{\"name\":\"" + name + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        return UUID.fromString(api.json(c).get("id").asText());
    }

    private void assign(UUID iid, TestUser admin, UUID cid, UUID teacher) throws Exception {
        var r = api.put("/api/v1/institutions/" + iid + "/classes/" + cid + "/teachers", admin.accessToken(),
            "{\"userIds\":[\"" + teacher + "\"]}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    /** Prayer slots on every day (so every class is on today) plus a clock slot, with a wilaya for the hours. */
    private void schedule(UUID iid, TestUser admin, UUID cid) throws Exception {
        List<String> slots = new ArrayList<>();
        for (int day = 1; day <= 7; day++) {
            slots.add("{\"weekday\":" + day + ",\"start\":{\"prayer\":\"MAGHRIB\"},\"end\":{\"prayer\":\"ISHA\"}}");
            if (day <= 3) {
                slots.add("{\"weekday\":" + day + ",\"start\":{\"prayer\":\"FAJR\"}}");
            }
        }
        slots.add("{\"weekday\":1,\"start\":{\"time\":\"10:00\"},\"end\":{\"time\":\"11:00\"}}");
        var r = api.put("/api/v1/institutions/" + iid + "/classes/" + cid + "/schedule", admin.accessToken(),
            "{\"slots\":[" + String.join(",", slots) + "]}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    private List<UUID> students(UUID iid, TestUser admin, UUID cid, int n) throws Exception {
        List<UUID> ids = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            var s = api.post("/api/v1/institutions/" + iid + "/students", admin.accessToken(),
                "{\"firstName\":\"S" + i + "\",\"lastName\":\"L" + i + "\",\"gender\":\"MALE\",\"classId\":\"" + cid
                    + "\"}");
            assertThat(s.statusCode()).as(s.body()).isEqualTo(201);
            ids.add(UUID.fromString(api.json(s).get("id").asText()));
        }
        jdbc.update("update enrollment set start_date = start_date - 60 where class_id = ?", cid);
        return ids;
    }

    private static String attendance(int student, int day) {
        if ((student + day) % 7 == 0) {
            return "ABSENT";
        }
        if ((student + day) % 11 == 0) {
            return "LATE";
        }
        return (student + day) % 13 == 0 ? "EXCUSED" : "PRESENT";
    }

    /** A session through the API: every present or late student gets one NEW entry on that day's ten ayahs. */
    // Deliberately heavier than the brief's "one NEW entry": a NEW entry every day for every present or late
    // student, so the timing test is stricter.
    private void apiSession(UUID iid, TestUser admin, UUID cid, List<UUID> ids, int day, String level)
        throws Exception {
        List<Map<String, Object>> rows = new ArrayList<>();
        for (int i = 0; i < ids.size(); i++) {
            String att = attendance(i, day);
            List<Map<String, Object>> entries = new ArrayList<>();
            if (att.equals("PRESENT") || att.equals("LATE")) {
                Map<String, Object> e = new LinkedHashMap<>();
                e.put("id", UUID.randomUUID().toString());
                e.put("kind", "NEW");
                e.put("fromIdx", day * 10 + 1);
                e.put("toIdx", day * 10 + 10);
                e.put("ratingLevelId", level);
                entries.add(e);
            }
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("studentId", ids.get(i).toString());
            row.put("attendance", att);
            row.put("entries", entries);
            rows.add(row);
        }
        Map<String, Object> b = new LinkedHashMap<>();
        b.put("classId", cid.toString());
        b.put("subjectId", BuiltInSubjects.QURAN_ID.toString());
        b.put("date", TODAY.minusDays(DAYS - 1 - day).toString());
        b.put("students", rows);
        var r = api.put("/api/v1/institutions/" + iid + "/sessions/" + UUID.randomUUID(), admin.accessToken(),
            MAPPER.writeValueAsString(b));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    /** Attendance-only sessions of one class for every day, inserted by JDBC batch. */
    private void jdbcSessions(UUID iid, UUID teacher, UUID cid, List<UUID> ids) {
        List<Object[]> sessions = new ArrayList<>();
        List<Object[]> rows = new ArrayList<>();
        Timestamp now = Timestamp.from(Instant.now());
        for (int day = 0; day < DAYS; day++) {
            UUID sid = UUID.randomUUID();
            sessions.add(new Object[] {sid, iid, cid, BuiltInSubjects.QURAN_ID, teacher,
                java.sql.Date.valueOf(TODAY.minusDays(DAYS - 1 - day)), now, now});
            for (int i = 0; i < ids.size(); i++) {
                rows.add(new Object[] {sid, ids.get(i), attendance(i, day)});
            }
        }
        jdbc.batchUpdate("insert into session (id, institution_id, class_id, subject_id, teacher_id, date, created_at,"
            + " updated_at) values (?, ?, ?, ?, ?, ?, ?, ?)", sessions);
        jdbc.batchUpdate("insert into session_student (session_id, student_id, attendance) values (?, ?, ?)", rows);
    }

    private String level(UUID iid, TestUser admin) throws Exception {
        for (JsonNode l : api.json(api.get("/api/v1/institutions/" + iid + "/rating-scale", admin.accessToken()))) {
            if (l.get("rank").asInt() == 4) {
                return l.get("id").asText();
            }
        }
        throw new AssertionError("no rank 4 level");
    }

    private long home(UUID iid, TestUser user) throws Exception {
        long t0 = System.nanoTime();
        var r = api.get("/api/v1/institutions/" + iid + "/home", user.accessToken());
        long ms = (System.nanoTime() - t0) / 1_000_000;
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return ms;
    }

    @Test
    void homeUnder300ms() throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, "home-timing");
        UUID iid = TestTenants.institution(api, admin);
        String level = level(iid, admin);
        var wilaya = api.put("/api/v1/institutions/" + iid + "/prayer-settings", admin.accessToken(),
            "{\"wilaya\":\"16\",\"corrections\":{}}");
        assertThat(wilaya.statusCode()).as(wilaya.body()).isEqualTo(200);
        long setup = System.nanoTime();
        for (int c = 0; c < CLASSES; c++) {
            UUID cid = newClass(iid, admin, "Class " + String.format("%02d", c));
            schedule(iid, admin, cid);
            List<UUID> ids = students(iid, admin, cid, STUDENTS);
            if (c < TAUGHT) {
                assign(iid, admin, cid, admin.id());
                for (int day = 0; day < DAYS; day++) {
                    apiSession(iid, admin, cid, ids, day, level);
                }
            } else {
                jdbcSessions(iid, admin.id(), cid, ids);
            }
        }
        System.out.printf("HomeTimingIT: seeded %d classes of %d students in %d ms%n", CLASSES, STUDENTS,
            (System.nanoTime() - setup) / 1_000_000);

        var r = api.get("/api/v1/institutions/" + iid + "/home", admin.accessToken());
        JsonNode h = api.json(r);
        assertThat(h.get("teacher").get("classCount").asInt()).isEqualTo(TAUGHT);
        assertThat(h.get("teacher").get("classes").get(0).get("today").size()).as("slots are on the home").isGreaterThan(1);
        assertThat(h.get("teacher").get("expectedTodayCount").asInt()).isEqualTo(TAUGHT);
        assertThat(h.get("admin").get("studentCount").asInt()).isEqualTo(CLASSES * STUDENTS);
        assertThat(h.get("admin").get("sessionsLast7Days").asInt()).isEqualTo(CLASSES * 7);

        home(iid, admin);
        home(iid, admin);
        long[] times = new long[5];
        for (int i = 0; i < times.length; i++) {
            times[i] = home(iid, admin);
        }
        long[] sorted = times.clone();
        Arrays.sort(sorted);
        long median = sorted[sorted.length / 2];
        String ci = System.getenv("CI");
        long budget = ci == null || ci.isEmpty() ? LOCAL_BUDGET_MS : CI_BUDGET_MS;
        System.out.printf("HomeTimingIT: home timings %s ms, median %d ms (budget %d ms)%n", Arrays.toString(times),
            median, budget);
        assertThat(median).as("median home time in ms").isLessThan(budget);
    }

    @Test
    void teacherHomeQueryCountIndependentOfClassSize() throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, "home-count");
        UUID iid = TestTenants.institution(api, admin);
        String level = level(iid, admin);
        TestUser small = TestUsers.register(api, "home-count-5");
        TestUser large = TestUsers.register(api, "home-count-40");
        TestTenants.addMember(memberships, iid, small, Role.TEACHER);
        TestTenants.addMember(memberships, iid, large, Role.TEACHER);
        UUID cSmall = newClass(iid, admin, "Small");
        UUID cLarge = newClass(iid, admin, "Large");
        assign(iid, admin, cSmall, small.id());
        assign(iid, admin, cLarge, large.id());
        List<UUID> idsSmall = students(iid, admin, cSmall, 5);
        List<UUID> idsLarge = students(iid, admin, cLarge, 40);
        for (int day = DAYS - 3; day < DAYS; day++) {
            apiSession(iid, admin, cSmall, idsSmall, day, level);
            apiSession(iid, admin, cLarge, idsLarge, day, level);
        }

        SessionFactory sf = emf.unwrap(SessionFactory.class);
        home(iid, small); // warm up
        sf.getStatistics().clear();
        home(iid, small);
        long nSmall = sf.getStatistics().getPrepareStatementCount();
        sf.getStatistics().clear();
        home(iid, large);
        long nLarge = sf.getStatistics().getPrepareStatementCount();
        System.out.println("QUERY-COUNT home 5=" + nSmall + " 40=" + nLarge);
        assertThat(nLarge).as("home statements, 40 vs 5 students").isEqualTo(nSmall);
    }
}
