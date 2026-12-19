package org.schoolfollowup.sessions.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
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

/** A full class session saved on top of a realistic history stays well inside an interactive budget. */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class SessionWriteTimingIT {

    private static final JsonMapper MAPPER = new JsonMapper();
    private static final int STUDENTS = 40;
    private static final int SESSIONS = 10;
    private static final int ENTRIES = 20; // per student per session, the maximum: 200 entries per student
    private static final long BUDGET_MS = 3000;

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    @Test
    void resavingAFullClassSessionIsFast() throws Exception {
        Api api = new Api(port);
        TestUser admin = TestUsers.register(api, "ses-timing");
        String t = admin.accessToken();
        UUID iid = TestTenants.institution(api, admin);
        String base = "/api/v1/institutions/" + iid;
        var c = api.post(base + "/classes", t, "{\"name\":\"Timing\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        String cid = api.json(c).get("id").asText();
        String level = api.json(api.get(base + "/rating-scale", t)).get(0).get("id").asText();
        List<String> students = new ArrayList<>();
        for (int i = 0; i < STUDENTS; i++) {
            var s = api.post(base + "/students", t, "{\"firstName\":\"S" + i + "\",\"lastName\":\"L" + i
                + "\",\"gender\":\"MALE\",\"riwaya\":\"WARSH\",\"classId\":\"" + cid + "\"}");
            assertThat(s.statusCode()).as(s.body()).isEqualTo(201);
            students.add(api.json(s).get("id").asText());
        }
        jdbc.update("update enrollment set start_date = start_date - 60 where class_id = ?", UUID.fromString(cid));

        LocalDate today = LocalDate.now(ZoneId.of("Africa/Algiers"));
        List<UUID> ids = new ArrayList<>();
        List<String> bodies = new ArrayList<>();
        long setup = System.nanoTime();
        for (int k = 0; k < SESSIONS; k++) {
            UUID id = UUID.randomUUID();
            String body = body(cid, today.minusDays(SESSIONS - k), students, k, level);
            var r = api.put(base + "/sessions/" + id, t, body);
            assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
            ids.add(id);
            bodies.add(body);
        }
        System.out.printf("SessionWriteTimingIT: %d sessions of %d entries saved in %d ms%n", SESSIONS,
            STUDENTS * ENTRIES, (System.nanoTime() - setup) / 1_000_000);
        assertThat(jdbc.queryForObject("select count(*) from quran_entry where institution_id = ?", Integer.class, iid))
            .isEqualTo(STUDENTS * SESSIONS * ENTRIES);

        // Re-save the first session with the same body: delete and re-insert 800 entries, rebuild 40 students.
        UUID target = ids.getFirst();
        String body = bodies.getFirst();
        for (int warm = 0; warm < 2; warm++) {
            assertThat(api.put(base + "/sessions/" + target, t, body).statusCode()).isEqualTo(200);
        }
        long start = System.nanoTime();
        var r = api.put(base + "/sessions/" + target, t, body);
        long ms = (System.nanoTime() - start) / 1_000_000;
        System.out.printf("SessionWriteTimingIT: re-saving a %d-student session over %d entries each took %d ms%n",
            STUDENTS, SESSIONS * ENTRIES, ms);
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        JsonNode saved = api.json(r);
        assertThat(saved.get("students")).hasSize(STUDENTS);
        assertThat(ms).as("re-save time in ms").isLessThan(BUDGET_MS);
    }

    /** Session {@code k}: every student gets {@value #ENTRIES} NEW entries on ayah ranges no other session uses. */
    private static String body(String cid, LocalDate date, List<String> students, int k, String level) {
        List<Map<String, Object>> rows = new ArrayList<>();
        for (String sid : students) {
            List<Map<String, Object>> entries = new ArrayList<>();
            for (int e = 0; e < ENTRIES; e++) {
                int from = (k * ENTRIES + e) * 30 + 1;
                Map<String, Object> en = new LinkedHashMap<>();
                en.put("id", UUID.randomUUID().toString());
                en.put("kind", "NEW");
                en.put("fromIdx", from);
                en.put("toIdx", from + 5);
                en.put("ratingLevelId", level);
                entries.add(en);
            }
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("studentId", sid);
            row.put("attendance", "PRESENT");
            row.put("entries", entries);
            rows.add(row);
        }
        Map<String, Object> b = new LinkedHashMap<>();
        b.put("classId", cid);
        b.put("subjectId", BuiltInSubjects.QURAN_ID.toString());
        b.put("date", date.toString());
        b.put("students", rows);
        return MAPPER.writeValueAsString(b);
    }
}
