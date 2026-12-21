package org.schoolfollowup.home.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import org.hibernate.SessionFactory;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.schedule.domain.Prayer;
import org.schoolfollowup.schedule.domain.PrayerHours;
import org.schoolfollowup.schedule.domain.PrayerSettings;
import org.schoolfollowup.sessions.domain.BuiltInSubjects;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestParents;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import tools.jackson.databind.JsonNode;

/** Today's and next occurrences on the homes and the class responses, with the real clock (Africa/Algiers). */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class HomeScheduleIT {

    private static final ZoneId ALGIERS = ZoneId.of("Africa/Algiers");
    private static final LocalDate TODAY = LocalDate.now(ALGIERS);
    private static final int DOW = TODAY.getDayOfWeek().getValue();
    private static final int OTHER_DAY = DOW % 7 + 1;
    private static final DateTimeFormatter HHMM = DateTimeFormatter.ofPattern("HH:mm");

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    jakarta.persistence.EntityManagerFactory emf;

    Api api;

    private static String hhmm(PrayerSettings s, LocalDate d, Prayer p) {
        return PrayerHours.at(s, ALGIERS, d, p).orElseThrow().format(HHMM);
    }

    private static final PrayerSettings ALGER = new PrayerSettings("16", java.util.Map.of());

    private static String clock(int weekday, String start, String end) {
        return "{\"weekday\":" + weekday + ",\"start\":{\"time\":\"" + start + "\"}"
            + (end == null ? "" : ",\"end\":{\"time\":\"" + end + "\"}") + "}";
    }

    private static String prayer(int weekday, String start, String end) {
        return "{\"weekday\":" + weekday + ",\"start\":{\"prayer\":\"" + start + "\"}"
            + (end == null ? "" : ",\"end\":{\"prayer\":\"" + end + "\"}") + "}";
    }

    private String base(UUID iid) {
        return "/api/v1/institutions/" + iid;
    }

    private UUID newClass(UUID iid, TestUser admin, String name) throws Exception {
        var c = api.post(base(iid) + "/classes", admin.accessToken(), "{\"name\":\"" + name + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        return UUID.fromString(api.json(c).get("id").asText());
    }

    private void teach(UUID iid, TestUser admin, UUID cid) throws Exception {
        var r = api.put(base(iid) + "/classes/" + cid + "/teachers", admin.accessToken(),
            "{\"userIds\":[\"" + admin.id() + "\"]}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    private void schedule(UUID iid, TestUser admin, UUID cid, String... slots) throws Exception {
        var r = api.put(base(iid) + "/classes/" + cid + "/schedule", admin.accessToken(),
            "{\"slots\":[" + String.join(",", slots) + "]}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    private void wilaya(UUID iid, TestUser admin, String code) throws Exception {
        var r = api.put(base(iid) + "/prayer-settings", admin.accessToken(),
            "{\"wilaya\":\"" + code + "\",\"corrections\":{}}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    private UUID student(UUID iid, TestUser admin, UUID cid, String name) throws Exception {
        var s = api.post(base(iid) + "/students", admin.accessToken(),
            "{\"firstName\":\"" + name + "\",\"lastName\":\"Bakri\",\"gender\":\"MALE\",\"classId\":\"" + cid + "\"}");
        assertThat(s.statusCode()).as(s.body()).isEqualTo(201);
        UUID id = UUID.fromString(api.json(s).get("id").asText());
        jdbc.update("update enrollment set start_date = start_date - 60 where student_id = ?", id);
        return id;
    }

    private void recordToday(UUID iid, TestUser admin, UUID cid, UUID sid) throws Exception {
        var r = api.put(base(iid) + "/sessions/" + UUID.randomUUID(), admin.accessToken(),
            "{\"classId\":\"" + cid + "\",\"subjectId\":\"" + BuiltInSubjects.QURAN_ID + "\",\"date\":\"" + TODAY
                + "\",\"students\":[{\"studentId\":\"" + sid + "\",\"attendance\":\"PRESENT\",\"entries\":[]}]}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    private JsonNode teacherHome(UUID iid, TestUser admin) throws Exception {
        var r = api.get(base(iid) + "/home", admin.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return api.json(r).get("teacher");
    }

    private static List<String> names(JsonNode classes) {
        List<String> out = new ArrayList<>();
        classes.forEach(c -> out.add(c.get("name").asText()));
        return out;
    }

    @Test
    void teacherHomeOrdersTodayFirstAndCountsExpected() throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, "hs-teacher");
        UUID iid = TestTenants.institution(api, admin);
        wilaya(iid, admin, "16");
        UUID none = newClass(iid, admin, "A none");
        UUID late = newClass(iid, admin, "B late");
        UUID early = newClass(iid, admin, "C early");
        UUID other = newClass(iid, admin, "D other day");
        UUID recorded = newClass(iid, admin, "E other day recorded");
        for (UUID c : List.of(none, late, early, other, recorded)) {
            teach(iid, admin, c);
        }
        schedule(iid, admin, late, prayer(DOW, "ISHA", null), clock(OTHER_DAY, "08:00", null));
        schedule(iid, admin, early, clock(DOW, "16:00", "17:00"), prayer(DOW, "FAJR", "DHUHR"));
        schedule(iid, admin, other, clock(OTHER_DAY, "10:00", "11:00"));
        schedule(iid, admin, recorded, clock(OTHER_DAY, "10:00", null));
        UUID sid = student(iid, admin, recorded, "Zaid");
        recordToday(iid, admin, recorded, sid);

        JsonNode t = teacherHome(iid, admin);
        JsonNode classes = t.get("classes");
        // on today by first start (C: Fajr; B: Isha), then the rest by name
        assertThat(names(classes)).containsExactly("C early", "B late", "A none", "D other day",
            "E other day recorded");
        assertThat(t.get("recordedTodayCount").asInt()).isEqualTo(1);
        // C, B on today; A without schedule; E recorded anyway; D is not expected
        assertThat(t.get("expectedTodayCount").asInt()).isEqualTo(4);

        JsonNode c = classes.get(0);
        assertThat(c.get("today")).hasSize(2);
        assertThat(c.get("today").get(0).get("start").get("prayer").asText()).isEqualTo("FAJR");
        assertThat(c.get("today").get(0).get("startsAt").asText()).isEqualTo(hhmm(ALGER, TODAY, Prayer.FAJR));
        assertThat(c.get("today").get(0).get("endsAt").asText()).isEqualTo(hhmm(ALGER, TODAY, Prayer.DHUHR));
        assertThat(c.get("today").get(0).get("date").asText()).isEqualTo(TODAY.toString());
        assertThat(c.get("today").get(0).get("weekday").asInt()).isEqualTo(DOW);
        assertThat(c.get("today").get(1).get("startsAt").asText()).isEqualTo("16:00");
        assertThat(c.get("next").get("start").get("prayer").asText()).isEqualTo("FAJR");

        JsonNode d = classes.get(3);
        assertThat(d.get("today").isArray()).isTrue();
        assertThat(d.get("today")).isEmpty();
        assertThat(d.get("next").get("date").asText()).isEqualTo(TODAY.plusDays(1).toString());
        assertThat(d.get("next").get("startsAt").asText()).isEqualTo("10:00");
        assertThat(classes.get(2).get("next").isNull()).isTrue();
        assertThat(classes.get(2).get("today")).isEmpty();
    }

    @Test
    void noSlotsKeepsOrderAndExistingFields() throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, "hs-noslots");
        UUID iid = TestTenants.institution(api, admin);
        for (String n : List.of("Beta", "Alpha", "Gamma")) {
            teach(iid, admin, newClass(iid, admin, n));
        }
        JsonNode t = teacherHome(iid, admin);
        assertThat(names(t.get("classes"))).containsExactly("Alpha", "Beta", "Gamma");
        assertThat(t.get("expectedTodayCount").asInt()).isEqualTo(3);
        assertThat(t.get("recordedTodayCount").asInt()).isZero();
        t.get("classes").forEach(c -> {
            assertThat(c.get("today")).isEmpty();
            assertThat(c.get("next").isNull()).isTrue();
        });
    }

    @Test
    void withoutAWilayaHoursAreNullAndOrderUsesNominalHours() throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, "hs-nowilaya");
        UUID iid = TestTenants.institution(api, admin);
        UUID a = newClass(iid, admin, "A");
        UUID b = newClass(iid, admin, "B");
        teach(iid, admin, a);
        teach(iid, admin, b);
        schedule(iid, admin, a, prayer(DOW, "ISHA", null));
        schedule(iid, admin, b, prayer(DOW, "ASR", "MAGHRIB"));
        JsonNode classes = teacherHome(iid, admin).get("classes");
        assertThat(names(classes)).containsExactly("B", "A");
        JsonNode first = classes.get(0).get("today").get(0);
        assertThat(first.get("startsAt").isNull()).isTrue();
        assertThat(first.get("endsAt").isNull()).isTrue();
        assertThat(first.get("start").get("prayer").asText()).isEqualTo("ASR");
    }

    @Test
    void classResponsesCarryEachSlotsNextDateAndHours() throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, "hs-class");
        UUID iid = TestTenants.institution(api, admin);
        wilaya(iid, admin, "16");
        UUID cid = newClass(iid, admin, "A");
        schedule(iid, admin, cid, prayer(OTHER_DAY, "MAGHRIB", "ISHA"), clock(DOW, "09:00", null));
        JsonNode s = api.json(api.get(base(iid) + "/classes/" + cid, admin.accessToken())).get("schedule");
        LocalDate next = TODAY.plusDays(1);
        for (JsonNode slot : s) {
            if (slot.get("weekday").asInt() == DOW) {
                assertThat(slot.get("nextDate").asText()).isEqualTo(TODAY.toString());
                assertThat(slot.get("startsAt").asText()).isEqualTo("09:00");
                assertThat(slot.get("endsAt").isNull()).isTrue();
            } else {
                assertThat(slot.get("nextDate").asText()).isEqualTo(next.toString());
                assertThat(slot.get("startsAt").asText()).isEqualTo(hhmm(ALGER, next, Prayer.MAGHRIB));
                assertThat(slot.get("endsAt").asText()).isEqualTo(hhmm(ALGER, next, Prayer.ISHA));
            }
        }
        // the list and the PUT response read the same
        assertThat(api.json(api.get(base(iid) + "/classes", admin.accessToken())).get(0).get("schedule")).isEqualTo(s);
    }

    @Test
    void parentCardsUseTheirOwnInstitutionAndSkipArchivedClasses() throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, "hs-parent-a");
        TestUser admin2 = TestUsers.register(api, "hs-parent-b");
        UUID a = TestTenants.institution(api, admin);
        UUID b = TestTenants.institution(api, admin2);
        wilaya(a, admin, "16");
        wilaya(b, admin2, "11");
        UUID ca = newClass(a, admin, "A");
        UUID cb = newClass(b, admin2, "B");
        UUID archived = newClass(b, admin2, "Old");
        UUID unscheduled = newClass(a, admin, "Plain");
        schedule(a, admin, ca, prayer(DOW, "MAGHRIB", "ISHA"), clock(OTHER_DAY, "10:00", null));
        schedule(b, admin2, cb, prayer(DOW, "MAGHRIB", null));
        schedule(b, admin2, archived, prayer(DOW, "FAJR", null));
        UUID zaid = student(a, admin, ca, "Zaid");
        UUID amina = student(b, admin2, cb, "Amina");
        UUID omar = student(b, admin2, archived, "Omar");
        UUID plain = student(a, admin, unscheduled, "Plain");
        jdbc.update("update class_group set archived = true where id = ?", archived);

        TestUser parent = TestUsers.register(api, "hs-parent-p");
        jdbc.update("update app_user set email_verified = true where id = ?", parent.id());
        for (var link : List.of(List.of(a, admin, zaid), List.of(b, admin2, amina), List.of(b, admin2, omar),
            List.of(a, admin, plain))) {
            assertThat(TestParents.add(api, ((TestUser) link.get(1)).accessToken(), (UUID) link.get(0),
                (UUID) link.get(2), parent.email(), "FATHER")).isEqualTo("LINKED");
        }
        JsonNode children = api.json(api.get("/api/v1/me/home", parent.accessToken())).get("children");
        PrayerSettings tamanrasset = new PrayerSettings("11", java.util.Map.of());
        for (JsonNode c : children) {
            String id = c.get("studentId").asText();
            if (id.equals(zaid.toString())) {
                JsonNode n = c.get("nextClass");
                assertThat(n.get("date").asText()).isEqualTo(TODAY.toString());
                assertThat(n.get("startsAt").asText()).isEqualTo(hhmm(ALGER, TODAY, Prayer.MAGHRIB));
                assertThat(n.get("endsAt").asText()).isEqualTo(hhmm(ALGER, TODAY, Prayer.ISHA));
            } else if (id.equals(amina.toString())) {
                assertThat(c.get("nextClass").get("startsAt").asText())
                    .isEqualTo(hhmm(tamanrasset, TODAY, Prayer.MAGHRIB));
                assertThat(c.get("nextClass").get("endsAt").isNull()).isTrue();
            } else {
                assertThat(c.get("nextClass").isNull()).as(c.get("firstName").asText()).isTrue();
            }
        }
        assertThat(children).hasSize(4);
    }

    @Test
    void concurrentPutsEndWithExactlyOneOfTheTwoSchedules() throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, "hs-race");
        UUID iid = TestTenants.institution(api, admin);
        UUID cid = newClass(iid, admin, "A");
        String one = "{\"slots\":[" + clock(1, "08:00", null) + "," + clock(2, "08:00", null) + ","
            + clock(3, "08:00", null) + "]}";
        String two = "{\"slots\":[" + prayer(4, "FAJR", null) + "," + prayer(5, "ASR", "ISHA") + "]}";
        var pool = Executors.newFixedThreadPool(2);
        try {
            for (int round = 0; round < 15; round++) {
                var start = new CountDownLatch(1);
                List<Callable<Integer>> jobs = List.of(() -> put(start, iid, admin, cid, one),
                    () -> put(start, iid, admin, cid, two));
                var futures = jobs.stream().map(pool::submit).toList();
                start.countDown();
                for (var f : futures) {
                    assertThat(f.get()).isEqualTo(200);
                }
                JsonNode s = api.json(api.get(base(iid) + "/classes/" + cid, admin.accessToken())).get("schedule");
                List<Integer> days = new ArrayList<>();
                s.forEach(x -> days.add(x.get("weekday").asInt()));
                assertThat(days).as("round " + round).isIn(List.of(1, 2, 3), List.of(4, 5));
            }
        } finally {
            pool.shutdownNow();
        }
    }

    private int put(CountDownLatch start, UUID iid, TestUser admin, UUID cid, String body) throws Exception {
        start.await();
        return api.put(base(iid) + "/classes/" + cid + "/schedule", admin.accessToken(), body).statusCode();
    }

    @Test
    void listClassesReadsSlotsWithOneQueryHoweverManyClasses() throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, "hs-list");
        UUID few = TestTenants.institution(api, admin);
        UUID many = TestTenants.institution(api, admin);
        wilaya(few, admin, "16");
        wilaya(many, admin, "16");
        fill(few, admin, 2);
        fill(many, admin, 12);
        SessionFactory sf = emf.unwrap(SessionFactory.class);
        api.get(base(few) + "/classes", admin.accessToken()); // warm up
        long small = statements(sf, () -> api.get(base(few) + "/classes", admin.accessToken()));
        long large = statements(sf, () -> api.get(base(many) + "/classes", admin.accessToken()));
        JsonNode list = api.json(api.get(base(many) + "/classes", admin.accessToken()));
        assertThat(list).hasSize(12);
        list.forEach(c -> assertThat(c.get("schedule")).hasSize(2));
        assertThat(large).as("statements for 12 classes with slots vs 2").isEqualTo(small);
    }

    private void fill(UUID iid, TestUser admin, int n) throws Exception {
        for (int i = 0; i < n; i++) {
            schedule(iid, admin, newClass(iid, admin, "Q" + i), prayer(DOW, "MAGHRIB", null), clock(OTHER_DAY, "10:00", null));
        }
    }

    private interface Call {
        void run() throws Exception;
    }

    private long statements(SessionFactory sf, Call call) throws Exception {
        sf.getStatistics().clear();
        call.run();
        return sf.getStatistics().getPrepareStatementCount();
    }

    @Test
    void homesAddOnlyAConstantNumberOfStatementsWhateverTheClassCount() throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, "hs-count");
        long[] added = new long[2];
        int[] sizes = {2, 6};
        SessionFactory sf = emf.unwrap(SessionFactory.class);
        for (int k = 0; k < sizes.length; k++) {
            UUID iid = TestTenants.institution(api, admin);
            wilaya(iid, admin, "16");
            List<UUID> cs = new ArrayList<>();
            for (int i = 0; i < sizes[k]; i++) {
                UUID c = newClass(iid, admin, "C" + i);
                teach(iid, admin, c);
                cs.add(c);
            }
            api.get(base(iid) + "/home", admin.accessToken()); // warm up
            long without = statements(sf, () -> api.get(base(iid) + "/home", admin.accessToken()));
            for (UUID c : cs) {
                schedule(iid, admin, c, prayer(DOW, "MAGHRIB", "ISHA"), clock(OTHER_DAY, "10:00", null));
            }
            long with = statements(sf, () -> api.get(base(iid) + "/home", admin.accessToken()));
            added[k] = with - without;
        }
        assertThat(added[1]).as("extra statements for 6 classes vs 2").isEqualTo(added[0]);
        assertThat(added[0]).isLessThanOrEqualTo(1);
    }

    @Test
    void parentHomeStatementsDoNotGrowWithTheChildren() throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, "hs-pcount");
        UUID iid = TestTenants.institution(api, admin);
        wilaya(iid, admin, "16");
        UUID cid = newClass(iid, admin, "A");
        schedule(iid, admin, cid, prayer(DOW, "MAGHRIB", "ISHA"));
        TestUser parent = TestUsers.register(api, "hs-pcount-p");
        jdbc.update("update app_user set email_verified = true where id = ?", parent.id());
        SessionFactory sf = emf.unwrap(SessionFactory.class);
        long[] counts = new long[2];
        int[] sizes = {1, 4};
        int linked = 0;
        for (int k = 0; k < sizes.length; k++) {
            for (; linked < sizes[k]; linked++) {
                UUID sid = student(iid, admin, cid, "Kid" + linked);
                assertThat(TestParents.add(api, admin.accessToken(), iid, sid, parent.email(), "FATHER"))
                    .isEqualTo("LINKED");
            }
            api.get("/api/v1/me/home", parent.accessToken());
            counts[k] = statements(sf, () -> api.get("/api/v1/me/home", parent.accessToken()));
        }
        assertThat(counts[1]).as("parent home statements, 4 children vs 1").isEqualTo(counts[0]);
        JsonNode children = api.json(api.get("/api/v1/me/home", parent.accessToken())).get("children");
        assertThat(children).hasSize(4);
        children.forEach(c -> assertThat(c.get("nextClass").get("date").asText()).isEqualTo(TODAY.toString()));
    }
}
