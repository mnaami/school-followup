package org.schoolfollowup.home.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.ArrayList;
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
import org.schoolfollowup.support.TestParents;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.jdbc.core.JdbcTemplate;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/**
 * The parent home. The clock is pinned to 12:00 UTC: Kiritimati (UTC+14) is then on the next calendar day while the
 * default Africa/Algiers (UTC+1) and UTC share one, so {@code TODAY} is both.
 */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import({TestcontainersConfiguration.class, ParentHomeIT.FixedClock.class})
class ParentHomeIT {

    private static final JsonMapper MAPPER = new JsonMapper();
    private static final Instant NOON_UTC = LocalDate.now(ZoneOffset.UTC).atTime(12, 0).toInstant(ZoneOffset.UTC);
    private static final LocalDate TODAY = LocalDate.ofInstant(NOON_UTC, ZoneId.of("Africa/Algiers"));
    private static final LocalDate KIRITIMATI_TODAY = LocalDate.ofInstant(NOON_UTC, ZoneId.of("Pacific/Kiritimati"));

    @TestConfiguration
    static class FixedClock {
        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(NOON_UTC, ZoneOffset.UTC);
        }
    }

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    QuranReference quran;

    private Api api;

    private record School(TestUser admin, UUID iid, String name, UUID cid, UUID topLevel) {
        String base() {
            return "/api/v1/institutions/" + iid;
        }
    }

    private School school(String prefix, String timezone) throws Exception {
        api = api == null ? new Api(port) : api;
        TestUser admin = TestUsers.register(api, prefix + "-admin");
        String name = "Institution " + UUID.randomUUID();
        String tz = timezone == null ? "" : ",\"timezone\":\"" + timezone + "\"";
        var inst = api.post("/api/v1/institutions", admin.accessToken(),
            "{\"name\":\"" + name + "\",\"kind\":\"MOSQUE\"" + tz + "}");
        assertThat(inst.statusCode()).as(inst.body()).isEqualTo(201);
        UUID iid = UUID.fromString(api.json(inst).get("id").asText());
        var c = api.post("/api/v1/institutions/" + iid + "/classes", admin.accessToken(),
            "{\"name\":\"Class " + UUID.randomUUID() + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        JsonNode levels = api.json(api.get("/api/v1/institutions/" + iid + "/rating-scale", admin.accessToken()));
        return new School(admin, iid, name, UUID.fromString(api.json(c).get("id").asText()),
            UUID.fromString(levels.get(0).get("id").asText()));
    }

    private UUID student(School s, String firstName) throws Exception {
        var r = api.post(s.base() + "/students", s.admin().accessToken(),
            "{\"firstName\":\"" + firstName + "\",\"lastName\":\"Bakri\",\"gender\":\"MALE\",\"classId\":\""
                + s.cid() + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(201);
        UUID id = UUID.fromString(api.json(r).get("id").asText());
        jdbc.update("update enrollment set start_date = start_date - 90 where student_id = ?", id);
        return id;
    }

    private TestUser parent(String prefix) throws Exception {
        TestUser u = TestUsers.register(api, prefix);
        jdbc.update("update app_user set email_verified = true where id = ?", u.id());
        return u;
    }

    private void link(School s, UUID sid, TestUser parent) throws Exception {
        assertThat(TestParents.add(api, s.admin().accessToken(), s.iid(), sid, parent.email(), "FATHER"))
            .isEqualTo("LINKED");
    }

    private Map<String, Object> newEntry(School s, int fromIdx, int toIdx) {
        Map<String, Object> e = new LinkedHashMap<>();
        e.put("id", UUID.randomUUID().toString());
        e.put("kind", "NEW");
        e.put("fromIdx", fromIdx);
        e.put("toIdx", toIdx);
        e.put("ratingLevelId", s.topLevel().toString());
        e.put("privateNote", "entry-secret");
        return e;
    }

    private void session(School s, UUID sid, LocalDate date, String attendance, List<Map<String, Object>> entries)
        throws Exception {
        Map<String, Object> st = new LinkedHashMap<>();
        st.put("studentId", sid.toString());
        st.put("attendance", attendance);
        st.put("privateNote", "session-secret");
        st.put("entries", entries);
        Map<String, Object> b = new LinkedHashMap<>();
        b.put("classId", s.cid().toString());
        b.put("subjectId", BuiltInSubjects.QURAN_ID.toString());
        b.put("date", date.toString());
        b.put("students", List.of(st));
        var r = api.put(s.base() + "/sessions/" + UUID.randomUUID(), s.admin().accessToken(),
            MAPPER.writeValueAsString(b));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    private String homeBody(TestUser parent) throws Exception {
        var r = api.get("/api/v1/me/home", parent.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return r.body();
    }

    private JsonNode home(TestUser parent) throws Exception {
        return MAPPER.readTree(homeBody(parent));
    }

    private JsonNode card(JsonNode home, UUID sid) {
        for (JsonNode c : home.get("children")) {
            if (c.get("studentId").asText().equals(sid.toString())) {
                return c;
            }
        }
        throw new AssertionError("child " + sid + " not listed in " + home);
    }

    @Test
    void childrenAcrossInstitutions() throws Exception {
        School a = school("ph-across-a", null);
        School b = school("ph-across-b", null);
        UUID zaid = student(a, "Zaid");
        UUID amina = student(b, "Amina");
        TestUser p = parent("ph-across-p");
        link(a, zaid, p);
        link(b, amina, p);

        JsonNode h = home(p);
        assertThat(h.get("children")).hasSize(2);
        assertThat(h.get("children").get(0).get("studentId").asText()).as("ordered by first name")
            .isEqualTo(amina.toString());
        assertThat(card(h, amina).get("institutionName").asText()).isEqualTo(b.name());
        assertThat(card(h, amina).get("institutionId").asText()).isEqualTo(b.iid().toString());
        assertThat(card(h, zaid).get("institutionName").asText()).isEqualTo(a.name());
        assertThat(card(h, zaid).get("riwaya").asText()).isEqualTo("WARSH");
        assertThat(card(h, zaid).get("className").isNull()).isFalse();
    }

    @Test
    void cardNumbers() throws Exception {
        School s = school("ph-numbers", null);
        UUID sid = student(s, "Zaid");
        TestUser p = parent("ph-numbers-p");
        link(s, sid, p);
        Division hizb1 = quran.structure(Riwaya.WARSH).divisions(DivisionKind.HIZB).get(0);
        session(s, sid, TODAY.minusDays(40), "PRESENT", List.of(newEntry(s, hizb1.startIdx(), hizb1.endIdx())));
        // PRESENT 3, LATE 1, ABSENT 1, EXCUSED 4 inside the window; one ABSENT on TODAY-30, just outside.
        List<String> inWindow = List.of("PRESENT", "PRESENT", "PRESENT", "LATE", "ABSENT", "EXCUSED", "EXCUSED",
            "EXCUSED", "EXCUSED");
        for (int i = 0; i < inWindow.size(); i++) {
            session(s, sid, TODAY.minusDays(i + 1L), inWindow.get(i), List.of());
        }
        session(s, sid, TODAY.minusDays(30), "ABSENT", List.of());

        JsonNode c = card(home(p), sid);
        assertThat(c.get("hizbTotal").asInt()).isEqualTo(60);
        assertThat(c.get("hizbMemorized").decimalValue()).isEqualByComparingTo(new BigDecimal("1.0"));
        assertThat(c.get("hizbMemorized").asText()).isEqualTo("1.0");
        assertThat(c.get("lastSessionDate").asText()).isEqualTo(TODAY.minusDays(1).toString());
        assertThat(c.get("attendanceRate30d").decimalValue()).isEqualByComparingTo(new BigDecimal("0.8000"));
        assertThat(c.get("lastNew").get("date").asText()).isEqualTo(TODAY.minusDays(40).toString());

        JsonNode history = api.json(api.get("/api/v1/me/children/" + sid + "/history", p.accessToken()));
        assertThat(history.get("entries")).hasSize(1);
        assertThat(c.get("lastNew").get("label").asText()).isEqualTo(history.get("entries").get(0).get("label").asText());
    }

    @Test
    void noSessionsMeansNullsNotZeros() throws Exception {
        School s = school("ph-empty", null);
        UUID sid = student(s, "Zaid");
        TestUser p = parent("ph-empty-p");
        link(s, sid, p);

        JsonNode c = card(home(p), sid);
        assertThat(c.get("lastSessionDate").isNull()).isTrue();
        assertThat(c.get("lastNew").isNull()).isTrue();
        assertThat(c.get("attendanceRate30d").isNull()).isTrue();
        assertThat(c.get("hizbMemorized").asText()).isEqualTo("0.0");
    }

    @Test
    void eachChildUsesItsInstitutionTimezone() throws Exception {
        assertThat(KIRITIMATI_TODAY).as("the pinned instant must split the dates").isNotEqualTo(TODAY);
        School kiri = school("ph-tz-k", "Pacific/Kiritimati");
        School algiers = school("ph-tz-a", null);
        UUID k = student(kiri, "Kai");
        UUID a = student(algiers, "Adam");
        TestUser p = parent("ph-tz-p");
        link(kiri, k, p);
        link(algiers, a, p);
        // Kiritimati: local today-29 and local today count, local today-30 (the server's today-29) does not.
        session(kiri, k, KIRITIMATI_TODAY.minusDays(29), "PRESENT", List.of());
        session(kiri, k, KIRITIMATI_TODAY, "PRESENT", List.of());
        session(kiri, k, KIRITIMATI_TODAY.minusDays(30), "ABSENT", List.of());
        session(algiers, a, TODAY.minusDays(30), "PRESENT", List.of());

        JsonNode h = home(p);
        assertThat(card(h, k).get("attendanceRate30d").decimalValue()).as("local today-29 is inside")
            .isEqualByComparingTo(BigDecimal.ONE);
        assertThat(card(h, a).get("attendanceRate30d").isNull()).as("Algiers today-30 is outside its own window").isTrue();
    }

    @Test
    void latestThreeNotificationsAndUnread() throws Exception {
        School s = school("ph-notes", null);
        UUID sid = student(s, "Zaid");
        TestUser p = parent("ph-notes-p");
        link(s, sid, p);
        for (int i = 0; i < 5; i++) {
            jdbc.update("insert into notification (id, user_id, type, student_id, session_id, institution_id,"
                    + " title_ar, body_ar, read_at, created_at) values (?, ?, 'SESSION_RECORDED', ?, ?, ?, ?, 'b', null, ?)",
                UUID.randomUUID(), p.id(), sid, UUID.randomUUID(), s.iid(), "n" + i,
                Timestamp.from(NOON_UTC.minusSeconds(100 - i)));
        }

        JsonNode h = home(p);
        assertThat(h.get("unreadNotifications").asInt()).isEqualTo(5);
        List<String> titles = new ArrayList<>();
        h.get("latestNotifications").forEach(n -> titles.add(n.get("title").asText()));
        assertThat(titles).containsExactly("n4", "n3", "n2");
    }

    @Test
    void unlinkedOrInactiveChildNotListed() throws Exception {
        School s = school("ph-hidden", null);
        UUID kept = student(s, "Amina");
        UUID inactive = student(s, "Nuh");
        UUID unlinked = student(s, "Omar");
        UUID neverLinked = student(s, "Yusuf");
        TestUser p = parent("ph-hidden-p");
        link(s, kept, p);
        link(s, inactive, p);
        link(s, unlinked, p);
        assertThat(api.delete(s.base() + "/students/" + inactive, s.admin().accessToken()).statusCode())
            .isEqualTo(204);
        jdbc.update("delete from parent_student where parent_user_id = ? and student_id = ?", p.id(), unlinked);

        JsonNode h = home(p);
        assertThat(h.get("children")).hasSize(1);
        assertThat(h.get("children").get(0).get("studentId").asText()).isEqualTo(kept.toString());
        assertThat(h.toString()).doesNotContain(neverLinked.toString());
    }

    @Test
    void noPrivateNoteKeys() throws Exception {
        School s = school("ph-private", null);
        UUID sid = student(s, "Zaid");
        TestUser p = parent("ph-private-p");
        link(s, sid, p);
        Division hizb1 = quran.structure(Riwaya.WARSH).divisions(DivisionKind.HIZB).get(0);
        session(s, sid, TODAY.minusDays(1), "PRESENT", List.of(newEntry(s, hizb1.startIdx(), hizb1.endIdx())));

        String body = homeBody(p);
        assertThat(body).doesNotContain("privateNote").doesNotContain("entry-secret").doesNotContain("session-secret");
    }

    @Test
    void userWithoutChildrenGetsEmptyList() throws Exception {
        api = new Api(port);
        TestUser nobody = TestUsers.register(api, "ph-none");

        JsonNode h = home(nobody);
        assertThat(h.get("children")).isEmpty();
        assertThat(h.get("latestNotifications")).isEmpty();
        assertThat(h.get("unreadNotifications").asInt()).isZero();
    }

    @Test
    void requiresSignIn() throws Exception {
        assertThat(new Api(port).get("/api/v1/me/home", null).statusCode()).isEqualTo(401);
    }
}
