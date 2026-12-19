package org.schoolfollowup.parents.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.sessions.domain.BuiltInSubjects;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestParents;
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

/** The parent read API: only linked, active students, and never a private note. */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class MyChildrenIT {

    private static final JsonMapper MAPPER = new JsonMapper();
    private static final LocalDate TODAY = LocalDate.now(ZoneId.of("Africa/Algiers"));

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    private Api api;

    private record School(TestUser admin, UUID iid, String name, UUID cid, String className, UUID level) {
        String base() {
            return "/api/v1/institutions/" + iid;
        }
    }

    private School school(String prefix) throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, prefix + "-admin");
        String name = "Institution " + UUID.randomUUID();
        var inst = api.post("/api/v1/institutions", admin.accessToken(),
            "{\"name\":\"" + name + "\",\"kind\":\"MOSQUE\"}");
        assertThat(inst.statusCode()).as(inst.body()).isEqualTo(201);
        UUID iid = UUID.fromString(api.json(inst).get("id").asText());
        String className = "Class " + UUID.randomUUID();
        var c = api.post("/api/v1/institutions/" + iid + "/classes", admin.accessToken(),
            "{\"name\":\"" + className + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        JsonNode levels = api.json(api.get("/api/v1/institutions/" + iid + "/rating-scale", admin.accessToken()));
        UUID top = UUID.fromString(levels.get(0).get("id").asText());
        return new School(admin, iid, name, UUID.fromString(api.json(c).get("id").asText()), className, top);
    }

    private UUID student(School s, String firstName) throws Exception {
        var r = api.post(s.base() + "/students", s.admin().accessToken(),
            "{\"firstName\":\"" + firstName + "\",\"lastName\":\"Bakri\",\"gender\":\"MALE\",\"classId\":\""
                + s.cid() + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(201);
        UUID id = UUID.fromString(api.json(r).get("id").asText());
        jdbc.update("update enrollment set start_date = start_date - 30 where student_id = ?", id);
        return id;
    }

    private TestUser verifiedParent(String prefix) throws Exception {
        TestUser u = TestUsers.register(api, prefix);
        jdbc.update("update app_user set email_verified = true where id = ?", u.id());
        return u;
    }

    private void link(School s, UUID sid, TestUser parent, String relation) throws Exception {
        assertThat(TestParents.add(api, s.admin().accessToken(), s.iid(), sid, parent.email(), relation))
            .isEqualTo("LINKED");
    }

    /** One session today: a NEW entry (mistakes and private note) plus the teacher's and the private session note. */
    private void record(School s, UUID sid) throws Exception {
        Map<String, Object> e = new LinkedHashMap<>();
        e.put("id", UUID.randomUUID().toString());
        e.put("kind", "NEW");
        e.put("fromIdx", 6200);
        e.put("toIdx", 6214);
        e.put("ratingLevelId", s.level().toString());
        e.put("mistakesNote", "mistakes-visible");
        e.put("privateNote", "entry-secret");
        Map<String, Object> st = new LinkedHashMap<>();
        st.put("studentId", sid.toString());
        st.put("attendance", "PRESENT");
        st.put("teacherNote", "teacher-visible");
        st.put("privateNote", "session-secret");
        st.put("entries", List.of(e));
        Map<String, Object> b = new LinkedHashMap<>();
        b.put("classId", s.cid().toString());
        b.put("subjectId", BuiltInSubjects.QURAN_ID.toString());
        b.put("date", TODAY.toString());
        b.put("students", List.of(st));
        var r = api.put(s.base() + "/sessions/" + UUID.randomUUID(), s.admin().accessToken(),
            MAPPER.writeValueAsString(b));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    private JsonNode children(TestUser parent) throws Exception {
        var r = api.get("/api/v1/me/children", parent.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return api.json(r);
    }

    private int status(TestUser parent, UUID sid, String what) throws Exception {
        return api.get("/api/v1/me/children/" + sid + "/" + what, parent.accessToken()).statusCode();
    }

    @Test
    void listsOnlyOwnChildren() throws Exception {
        School a = school("kids-own-a");
        UUID zaid = student(a, "Zaid");
        UUID other = student(a, "Omar");
        record(a, zaid);
        School b = school("kids-own-b");
        UUID amina = student(b, "Amina");
        TestUser parent = verifiedParent("kids-own-p");
        TestUser otherParent = verifiedParent("kids-own-q");
        link(a, zaid, parent, "FATHER");
        link(b, amina, parent, "GUARDIAN");
        link(a, other, otherParent, "MOTHER");

        JsonNode list = children(parent);
        assertThat(list).hasSize(2);
        JsonNode first = list.get(0);
        assertThat(first.get("studentId").asText()).as("ordered by first name").isEqualTo(amina.toString());
        assertThat(first.get("institutionId").asText()).isEqualTo(b.iid().toString());
        assertThat(first.get("institutionName").asText()).isEqualTo(b.name());
        assertThat(first.get("relation").asText()).isEqualTo("GUARDIAN");
        assertThat(first.get("percent").asDouble()).isZero();
        assertThat(first.get("reached").isNull()).isTrue();
        JsonNode second = list.get(1);
        assertThat(second.get("studentId").asText()).isEqualTo(zaid.toString());
        assertThat(second.get("firstName").asText()).isEqualTo("Zaid");
        assertThat(second.get("lastName").asText()).isEqualTo("Bakri");
        assertThat(second.get("className").asText()).isEqualTo(a.className());
        assertThat(second.get("riwaya").asText()).isEqualTo("WARSH");
        assertThat(second.get("relation").asText()).isEqualTo("FATHER");
        assertThat(second.get("percent").asDouble()).isPositive();
        assertThat(second.get("reached").get("label").asText()).isNotBlank();

        // The child's progress is the staff progress, read through the link.
        var progress = api.get("/api/v1/me/children/" + zaid + "/progress", parent.accessToken());
        assertThat(progress.statusCode()).as(progress.body()).isEqualTo(200);
        var staff = api.get(a.base() + "/students/" + zaid + "/progress", a.admin().accessToken());
        assertThat(progress.body()).isEqualTo(staff.body());
    }

    @Test
    void otherChild404() throws Exception {
        School a = school("kids-404");
        UUID mine = student(a, "Yusuf");
        UUID notMine = student(a, "Bilal");
        TestUser parent = verifiedParent("kids-404-p");
        link(a, mine, parent, "FATHER");

        for (String what : List.of("progress", "history", "attendance")) {
            assertThat(status(parent, notMine, what)).as(what).isEqualTo(404);
            assertThat(status(parent, UUID.randomUUID(), what)).as(what).isEqualTo(404);
            assertThat(status(parent, mine, what)).as(what).isEqualTo(200);
        }
    }

    @Test
    void afterUnlink404() throws Exception {
        School a = school("kids-unlink");
        UUID sid = student(a, "Hamza");
        TestUser parent = verifiedParent("kids-unlink-p");
        link(a, sid, parent, "MOTHER");
        assertThat(status(parent, sid, "progress")).isEqualTo(200);

        var r = api.delete(a.base() + "/students/" + sid + "/parents/" + parent.id(), a.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(204);

        assertThat(children(parent)).isEmpty();
        for (String what : List.of("progress", "history", "attendance")) {
            assertThat(status(parent, sid, what)).as(what).isEqualTo(404);
        }
    }

    @Test
    void historyHasNoPrivateNoteKey() throws Exception {
        School a = school("kids-hist");
        UUID sid = student(a, "Anas");
        record(a, sid);
        TestUser parent = verifiedParent("kids-hist-p");
        link(a, sid, parent, "FATHER");

        var r = api.get("/api/v1/me/children/" + sid + "/history?from=" + TODAY.minusDays(1) + "&to=" + TODAY,
            parent.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        assertThat(r.body()).doesNotContain("privateNote").doesNotContain("secret").contains("mistakes-visible");
        JsonNode entries = api.json(r).get("entries");
        assertThat(entries).hasSize(1);
        assertThat(entries.get(0).get("kind").asText()).isEqualTo("NEW");
        assertThat(entries.get(0).get("label").asText()).isNotBlank();
        assertThat(entries.get(0).get("ratingLabel").asText()).isNotBlank();
        assertThat(entries.get(0).has("privateNote")).isFalse();

        var empty = api.get("/api/v1/me/children/" + sid + "/history?to=" + TODAY.minusDays(1),
            parent.accessToken());
        assertThat(api.json(empty).get("entries")).isEmpty();
    }

    @Test
    void attendanceHasTeacherNoteNotPrivateNote() throws Exception {
        School a = school("kids-att");
        UUID sid = student(a, "Saad");
        record(a, sid);
        TestUser parent = verifiedParent("kids-att-p");
        link(a, sid, parent, "FATHER");

        var r = api.get("/api/v1/me/children/" + sid + "/attendance", parent.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        assertThat(r.body()).doesNotContain("privateNote").doesNotContain("secret");
        JsonNode rows = api.json(r);
        assertThat(rows).hasSize(1);
        assertThat(rows.get(0).get("date").asText()).isEqualTo(TODAY.toString());
        assertThat(rows.get(0).get("attendance").asText()).isEqualTo("PRESENT");
        assertThat(rows.get(0).get("teacherNote").asText()).isEqualTo("teacher-visible");
        assertThat(rows.get(0).get("subjectName").asText()).isNotBlank();
        assertThat(rows.get(0).get("sessionId").asText()).isNotBlank();
        assertThat(rows.get(0).has("privateNote")).isFalse();

        var bad = api.get("/api/v1/me/children/" + sid + "/attendance?from=yesterday", parent.accessToken());
        assertThat(bad.statusCode()).isEqualTo(400);
    }

    @Test
    void inactiveStudentHidden() throws Exception {
        School a = school("kids-inact");
        UUID active = student(a, "Idris");
        UUID gone = student(a, "Nuh");
        TestUser parent = verifiedParent("kids-inact-p");
        link(a, active, parent, "FATHER");
        link(a, gone, parent, "FATHER");
        var d = api.delete(a.base() + "/students/" + gone, a.admin().accessToken());
        assertThat(d.statusCode()).as(d.body()).isEqualTo(204);

        JsonNode list = children(parent);
        assertThat(list).hasSize(1);
        assertThat(list.get(0).get("studentId").asText()).isEqualTo(active.toString());
        assertThat(status(parent, gone, "progress")).isEqualTo(404);
    }

    @Test
    void staffMembershipNotNeeded() throws Exception {
        School a = school("kids-nomember");
        UUID sid = student(a, "Khalid");
        TestUser parent = verifiedParent("kids-nomember-p");
        link(a, sid, parent, "MOTHER");
        assertThat(api.json(api.get("/api/v1/institutions", parent.accessToken()))).isEmpty();

        assertThat(children(parent)).hasSize(1);
        assertThat(status(parent, sid, "progress")).isEqualTo(200);
        assertThat(status(parent, sid, "history")).isEqualTo(200);
        assertThat(status(parent, sid, "attendance")).isEqualTo(200);
        // And the parent still cannot use the staff path.
        assertThat(api.get(a.base() + "/students/" + sid + "/progress", parent.accessToken()).statusCode())
            .isEqualTo(404);
        assertThat(api.get("/api/v1/me/children", null).statusCode()).isEqualTo(401);
    }
}
