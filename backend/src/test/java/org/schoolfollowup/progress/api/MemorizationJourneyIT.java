package org.schoolfollowup.progress.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.sessions.domain.BuiltInSubjects;
import org.schoolfollowup.support.Api;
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
import tools.jackson.databind.json.JsonMapper;

/**
 * One BACKWARD Warsh student, followed from a baseline through sessions, a weak revision, a failed NEW and a deleted
 * session. Every expected value is a literal worked out by hand from {@code quran/warsh/divisions.csv} and
 * {@code surah_ayahs.csv}:
 * <pre>
 *   thumn 473 (hizb 60, thumn 1) = 5924..5958     thumn 470 (hizb 59, thumn 6) = 5837..5874
 *   hizb 60 = thumns 473..480    = 5924..6214     thumn 471 (hizb 59, thumn 7) = 5875..5895
 *   thumn 469 (hizb 59, thumn 5) = 5805..5836     thumn 472 (hizb 59, thumn 8) = 5896..5923
 * </pre>
 * One thumn is 1/480 of the Quran, so the baseline hizb (8 thumns) is 0.0167 and each further thumn adds 1/480.
 */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class MemorizationJourneyIT {

    private static final JsonMapper MAPPER = new JsonMapper();
    /** The server's today: the institution's timezone (the default, Africa/Algiers), not UTC. */
    private static final LocalDate TODAY = LocalDate.now(ZoneId.of("Africa/Algiers"));

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    Api api;
    String base;
    String token;
    UUID cid;
    UUID sid;
    Map<Integer, UUID> levels = new HashMap<>();

    private void seed() throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, "journey");
        token = admin.accessToken();
        var inst = api.post("/api/v1/institutions", token,
            "{\"name\":\"Institution " + UUID.randomUUID() + "\",\"kind\":\"MOSQUE\",\"revisionIntervalDays\":30}");
        assertThat(inst.statusCode()).as(inst.body()).isEqualTo(201);
        UUID iid = UUID.fromString(api.json(inst).get("id").asText());
        base = "/api/v1/institutions/" + iid;
        var c = api.post(base + "/classes", token, "{\"name\":\"Class " + UUID.randomUUID() + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        cid = UUID.fromString(api.json(c).get("id").asText());
        for (JsonNode l : api.json(api.get(base + "/rating-scale", token))) {
            levels.put(l.get("rank").asInt(), UUID.fromString(l.get("id").asText()));
        }
        var s = api.post(base + "/students", token,
            "{\"firstName\":\"Amine\",\"lastName\":\"Bakri\",\"gender\":\"MALE\",\"riwaya\":\"WARSH\","
                + "\"direction\":\"BACKWARD\",\"trackingUnit\":\"SMALL\",\"classId\":\"" + cid + "\"}");
        assertThat(s.statusCode()).as(s.body()).isEqualTo(201);
        sid = UUID.fromString(api.json(s).get("id").asText());
        jdbc.update("update enrollment set start_date = start_date - 60 where student_id = ?", sid);
    }

    private UUID record(LocalDate date, String kind, int from, int to, int rank) throws Exception {
        Map<String, Object> e = new LinkedHashMap<>();
        e.put("id", UUID.randomUUID().toString());
        e.put("kind", kind);
        e.put("fromIdx", from);
        e.put("toIdx", to);
        e.put("ratingLevelId", levels.get(rank).toString());
        Map<String, Object> st = new LinkedHashMap<>();
        st.put("studentId", sid.toString());
        st.put("attendance", "PRESENT");
        st.put("entries", List.of(e));
        Map<String, Object> b = new LinkedHashMap<>();
        b.put("classId", cid.toString());
        b.put("subjectId", BuiltInSubjects.QURAN_ID.toString());
        b.put("date", date.toString());
        b.put("students", List.of(st));
        UUID sessionId = UUID.randomUUID();
        var r = api.put(base + "/sessions/" + sessionId, token, MAPPER.writeValueAsString(b));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return sessionId;
    }

    private JsonNode progress() throws Exception {
        var r = api.get(base + "/students/" + sid + "/progress", token);
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return api.json(r);
    }

    private JsonNode suggestedNew() throws Exception {
        var r = api.get(base + "/classes/" + cid + "/session-template?subject=" + BuiltInSubjects.QURAN_ID, token);
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        JsonNode students = api.json(r).get("students");
        assertThat(students).hasSize(1);
        assertThat(students.get(0).get("studentId").asText()).isEqualTo(sid.toString());
        return students.get(0).get("suggestedNew");
    }

    private void assertPercent(JsonNode p, String expected) {
        assertThat(p.get("percent").decimalValue()).isEqualByComparingTo(new BigDecimal(expected));
    }

    /** 9/480 = 0.01875 sits exactly on a rounding tie, so accept either neighbour at 4 places. */
    private void assertPercentTie(JsonNode p, String lower, String upper) {
        BigDecimal v = p.get("percent").decimalValue();
        assertThat(v.compareTo(new BigDecimal(lower)) == 0 || v.compareTo(new BigDecimal(upper)) == 0)
            .as("percent " + v).isTrue();
    }

    private void assertRange(JsonNode r, int from, int to, String label) {
        assertThat(r.get("fromIdx").asInt()).isEqualTo(from);
        assertThat(r.get("toIdx").asInt()).isEqualTo(to);
        assertThat(r.get("label").asText()).isEqualTo(label);
    }

    private void assertTemplateMatchesNext(JsonNode p) throws Exception {
        JsonNode suggested = suggestedNew();
        assertThat(suggested.get("fromIdx")).isEqualTo(p.get("nextNew").get("fromIdx"));
        assertThat(suggested.get("toIdx")).isEqualTo(p.get("nextNew").get("toIdx"));
        assertThat(suggested.get("label")).isEqualTo(p.get("nextNew").get("label"));
    }

    @Test
    void fullJourney() throws Exception {
        seed();

        // Baseline: hizb 60 (8 thumns) memorized six days ago.
        var bl = api.post(base + "/students/" + sid + "/baseline", token,
            "{\"date\":\"" + TODAY.minusDays(6) + "\",\"ranges\":[{\"fromIdx\":5924,\"toIdx\":6214}]}");
        assertThat(bl.statusCode()).as(bl.body()).isEqualTo(200);
        JsonNode p = progress();
        assertThat(p.get("riwaya").asText()).isEqualTo("WARSH");
        assertPercent(p, "0.0167");
        assertRange(p.get("nextNew"), 5896, 5923, "الحزب 59، الثمن 8");
        assertThat(p.get("needsRevision")).isEmpty();
        assertTemplateMatchesNext(p);

        // Step 1: three days of NEW on the suggested thumn, each rated ممتاز.
        record(TODAY.minusDays(5), "NEW", 5896, 5923, 5);
        p = progress();
        assertPercentTie(p, "0.0187", "0.0188"); // 9/480
        assertRange(p.get("reached"), 5896, 5923, "الحزب 59، الثمن 8");
        assertRange(p.get("nextNew"), 5875, 5895, "الحزب 59، الثمن 7");
        assertTemplateMatchesNext(p);

        UUID middle = record(TODAY.minusDays(4), "NEW", 5875, 5895, 5);
        p = progress();
        assertPercent(p, "0.0208"); // 10/480
        assertRange(p.get("reached"), 5875, 5895, "الحزب 59، الثمن 7");
        assertRange(p.get("nextNew"), 5837, 5874, "الحزب 59، الثمن 6");
        assertTemplateMatchesNext(p);

        record(TODAY.minusDays(3), "NEW", 5837, 5874, 5);
        p = progress();
        assertPercent(p, "0.0229"); // 11/480
        assertRange(p.get("reached"), 5837, 5874, "الحزب 59، الثمن 6");
        assertRange(p.get("nextNew"), 5805, 5836, "الحزب 59، الثمن 5");
        assertThat(p.get("needsRevision")).isEmpty();
        assertTemplateMatchesNext(p);

        // Step 2: a weak REVISION of the first new thumn keeps it memorized but flags it.
        record(TODAY.minusDays(2), "REVISION", 5896, 5923, 2);
        p = progress();
        assertPercent(p, "0.0229");
        assertRange(p.get("reached"), 5837, 5874, "الحزب 59، الثمن 6");
        assertRange(p.get("nextNew"), 5805, 5836, "الحزب 59، الثمن 5");
        assertThat(p.get("needsRevision")).hasSize(1);
        assertRange(p.get("needsRevision").get(0), 5896, 5923, "الحزب 59، الثمن 8");
        assertThat(p.get("needsRevision").get(0).get("weak").asBoolean()).isTrue();
        assertThat(p.get("needsRevision").get(0).get("since").asText()).isEqualTo(TODAY.minusDays(2).toString());
        assertTemplateMatchesNext(p);

        // Step 3: a NEW rated لم يحفظ is not memorization.
        record(TODAY.minusDays(1), "NEW", 5805, 5836, 1);
        p = progress();
        assertPercent(p, "0.0229");
        assertRange(p.get("reached"), 5837, 5874, "الحزب 59، الثمن 6");
        assertRange(p.get("nextNew"), 5805, 5836, "الحزب 59، الثمن 5");
        assertThat(p.get("needsRevision")).hasSize(1);
        assertTemplateMatchesNext(p);

        // Step 4: deleting the middle session drops one thumn, which becomes the next NEW again.
        assertThat(api.delete(base + "/sessions/" + middle, token).statusCode()).isEqualTo(204);
        p = progress();
        assertPercent(p, "0.0208"); // 10/480
        assertRange(p.get("reached"), 5837, 5874, "الحزب 59، الثمن 6");
        assertRange(p.get("nextNew"), 5875, 5895, "الحزب 59، الثمن 7");
        assertThat(p.get("needsRevision")).hasSize(1);
        assertRange(p.get("needsRevision").get(0), 5896, 5923, "الحزب 59، الثمن 8");
        assertTemplateMatchesNext(p);
    }
}
