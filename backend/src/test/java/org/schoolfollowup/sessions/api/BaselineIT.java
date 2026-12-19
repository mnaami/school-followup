package org.schoolfollowup.sessions.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.progress.domain.StudentQuranSegment;
import org.schoolfollowup.progress.infra.SegmentRepository;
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

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class BaselineIT {

    @LocalServerPort
    int port;

    @Autowired
    SegmentRepository segments;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    MembershipRepository memberships;

    Api api;

    record Ctx(UUID iid, TestUser admin, UUID sid) {
        String url() {
            return "/api/v1/institutions/" + iid + "/students/" + sid + "/baseline";
        }
    }

    private Ctx seed(String prefix) throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, prefix);
        UUID iid = TestTenants.institution(api, admin);
        var s = api.post("/api/v1/institutions/" + iid + "/students", admin.accessToken(),
            "{\"firstName\":\"Amine\",\"lastName\":\"Bakri\",\"gender\":\"MALE\"}");
        assertThat(s.statusCode()).as(s.body()).isEqualTo(201);
        return new Ctx(iid, admin, UUID.fromString(api.json(s).get("id").asText()));
    }

    private String body(String date, int... pairs) {
        StringBuilder sb = new StringBuilder("{");
        if (date != null) {
            sb.append("\"date\":\"").append(date).append("\",");
        }
        sb.append("\"ranges\":[");
        for (int i = 0; i < pairs.length; i += 2) {
            sb.append(i == 0 ? "" : ",").append("{\"fromIdx\":").append(pairs[i]).append(",\"toIdx\":")
                .append(pairs[i + 1]).append('}');
        }
        return sb.append("]}").toString();
    }

    private List<int[]> segmentsOf(UUID sid) {
        return segments.findByStudentIdOrderByFromIdxAsc(sid).stream()
            .map((StudentQuranSegment s) -> new int[] {s.getFromIdx(), s.getToIdx()}).toList();
    }

    private int baselineRows(UUID sid) {
        return jdbc.queryForObject("select count(*) from quran_entry where student_id = ? and kind = 'BASELINE'",
            Integer.class, sid);
    }

    @Test
    void baselineMarksMemorized() throws Exception {
        Ctx c = seed("bl-mark");
        String date = LocalDate.now(ZoneOffset.UTC).minusDays(5).toString();
        var r = api.post(c.url(), c.admin().accessToken(), body(date, 20, 30, 1, 10));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        JsonNode json = api.json(r);
        assertThat(json.get("studentId").asText()).isEqualTo(c.sid().toString());
        assertThat(json.get("date").asText()).isEqualTo(date);
        assertThat(json.get("ranges").size()).isEqualTo(2);
        assertThat(json.get("ranges").get(0).get("fromIdx").asInt()).isEqualTo(1);
        assertThat(json.get("ranges").get(0).get("toIdx").asInt()).isEqualTo(10);
        assertThat(json.get("ranges").get(1).get("fromIdx").asInt()).isEqualTo(20);
        assertThat(json.get("ranges").get(1).get("toIdx").asInt()).isEqualTo(30);

        assertThat(segmentsOf(c.sid())).containsExactly(new int[] {1, 10}, new int[] {20, 30});
        assertThat(baselineRows(c.sid())).isEqualTo(2);
        assertThat(jdbc.queryForObject("select count(*) from quran_entry where student_id = ? and session_id is null"
            + " and rating_level_id is null and entry_date = ?::date and riwaya = 'WARSH'", Integer.class, c.sid(),
            date)).isEqualTo(2);
    }

    @Test
    void replaceNotAppend() throws Exception {
        Ctx c = seed("bl-replace");
        assertThat(api.post(c.url(), c.admin().accessToken(), body(null, 1, 10)).statusCode()).isEqualTo(200);
        var r = api.post(c.url(), c.admin().accessToken(), body(null, 50, 60));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        assertThat(baselineRows(c.sid())).isEqualTo(1);
        assertThat(segmentsOf(c.sid())).containsExactly(new int[] {50, 60});
    }

    @Test
    void emptyClears() throws Exception {
        Ctx c = seed("bl-empty");
        assertThat(api.post(c.url(), c.admin().accessToken(), body(null, 1, 10)).statusCode()).isEqualTo(200);
        var r = api.post(c.url(), c.admin().accessToken(), body(null));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        assertThat(api.json(r).get("ranges").size()).isZero();
        assertThat(baselineRows(c.sid())).isZero();
        assertThat(segmentsOf(c.sid())).isEmpty();
        assertThat(api.post(c.url(), c.admin().accessToken(), "{}").statusCode()).as("ranges required").isEqualTo(400);
    }

    @Test
    void futureDate400() throws Exception {
        Ctx c = seed("bl-future");
        String tomorrow = LocalDate.now(ZoneOffset.UTC).plusDays(3).toString();
        assertThat(api.post(c.url(), c.admin().accessToken(), body(tomorrow, 1, 10)).statusCode()).isEqualTo(400);
        assertThat(baselineRows(c.sid())).isZero();
        assertThat(api.post(c.url(), c.admin().accessToken(), body("not-a-date", 1, 10)).statusCode()).isEqualTo(400);
        assertThat(api.post(c.url(), c.admin().accessToken(), body(null, 0, 5)).statusCode()).isEqualTo(400);
        assertThat(api.post(c.url(), c.admin().accessToken(), body(null, 1, 7000)).statusCode()).isEqualTo(400);
        assertThat(api.post(c.url(), c.admin().accessToken(), body(null, 9, 3)).statusCode()).isEqualTo(400);
    }

    @Test
    void inactiveStudent400() throws Exception {
        Ctx c = seed("bl-inactive");
        var d = api.delete("/api/v1/institutions/" + c.iid() + "/students/" + c.sid(), c.admin().accessToken());
        assertThat(d.statusCode()).isEqualTo(204);
        var r = api.post(c.url(), c.admin().accessToken(), body(null, 1, 10));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(400);
        assertThat(baselineRows(c.sid())).isZero();
    }

    @Test
    void foreignStudent404() throws Exception {
        Ctx a = seed("bl-foreign-a");
        Ctx b = seed("bl-foreign-b");
        var r = api.post("/api/v1/institutions/" + a.iid() + "/students/" + b.sid() + "/baseline",
            a.admin().accessToken(), body(null, 1, 10));
        assertThat(r.statusCode()).isEqualTo(404);
        assertThat(api.post(b.url(), a.admin().accessToken(), body(null, 1, 10)).statusCode()).isEqualTo(404);
        assertThat(baselineRows(b.sid())).isZero();
    }

    private UUID classWithTeacher(Ctx c, TestUser teacher) throws Exception {
        var k = api.post("/api/v1/institutions/" + c.iid() + "/classes", c.admin().accessToken(),
            "{\"name\":\"Class " + UUID.randomUUID() + "\"}");
        assertThat(k.statusCode()).as(k.body()).isEqualTo(201);
        UUID cid = UUID.fromString(api.json(k).get("id").asText());
        var t = api.put("/api/v1/institutions/" + c.iid() + "/classes/" + cid + "/teachers", c.admin().accessToken(),
            "{\"userIds\":[\"" + teacher.id() + "\"]}");
        assertThat(t.statusCode()).as(t.body()).isEqualTo(200);
        return cid;
    }

    @Test
    void onlyAdminsAndTheStudentsClassTeacherEditTheBaseline() throws Exception {
        Ctx c = seed("bl-auth");
        TestUser own = TestUsers.register(api, "bl-auth-own");
        TestUser other = TestUsers.register(api, "bl-auth-other");
        TestTenants.addMember(memberships, c.iid(), own, Role.TEACHER);
        TestTenants.addMember(memberships, c.iid(), other, Role.TEACHER);
        UUID ownClass = classWithTeacher(c, own);
        classWithTeacher(c, other);

        // No class yet: admins only.
        var noClass = api.post(c.url(), own.accessToken(), body(null, 1, 10));
        assertThat(noClass.statusCode()).as(noClass.body()).isEqualTo(403);
        assertThat(baselineRows(c.sid())).isZero();

        var move = api.post("/api/v1/institutions/" + c.iid() + "/students/" + c.sid() + "/move-class",
            c.admin().accessToken(), "{\"classId\":\"" + ownClass + "\"}");
        assertThat(move.statusCode()).as(move.body()).isEqualTo(200);

        var mine = api.post(c.url(), own.accessToken(), body(null, 1, 10));
        assertThat(mine.statusCode()).as(mine.body()).isEqualTo(200);
        var foreign = api.post(c.url(), other.accessToken(), body(null));
        assertThat(foreign.statusCode()).as(foreign.body()).isEqualTo(403);
        assertThat(baselineRows(c.sid())).isEqualTo(1);
        var admin = api.post(c.url(), c.admin().accessToken(), body(null, 20, 30));
        assertThat(admin.statusCode()).as(admin.body()).isEqualTo(200);
        assertThat(segmentsOf(c.sid())).containsExactly(new int[] {20, 30});
    }
}
