package org.schoolfollowup.sessions.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.http.HttpResponse;
import java.time.LocalDate;
import java.time.ZoneOffset;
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

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class SessionTombstoneIT {

    private static final LocalDate D = LocalDate.now(ZoneOffset.UTC).minusDays(10);

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    Api api;

    record Ctx(UUID iid, TestUser admin, UUID cid, UUID student) {
        String base() {
            return "/api/v1/institutions/" + iid + "/sessions/";
        }

        String body() {
            return "{\"classId\":\"" + cid + "\",\"subjectId\":\"" + BuiltInSubjects.QURAN_ID + "\",\"date\":\"" + D
                + "\",\"note\":\"n\",\"students\":[{\"studentId\":\"" + student + "\",\"attendance\":\"ABSENT\","
                + "\"entries\":[]}]}";
        }
    }

    private Ctx seed(String prefix) throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, prefix + "-admin");
        UUID iid = TestTenants.institution(api, admin);
        var c = api.post("/api/v1/institutions/" + iid + "/classes", admin.accessToken(),
            "{\"name\":\"Class " + UUID.randomUUID() + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        UUID cid = UUID.fromString(api.json(c).get("id").asText());
        var s = api.post("/api/v1/institutions/" + iid + "/students", admin.accessToken(),
            "{\"firstName\":\"A\",\"lastName\":\"B\",\"gender\":\"MALE\",\"riwaya\":\"WARSH\",\"classId\":\"" + cid + "\"}");
        assertThat(s.statusCode()).as(s.body()).isEqualTo(201);
        UUID sid = UUID.fromString(api.json(s).get("id").asText());
        jdbc.update("update enrollment set start_date = start_date - 60 where student_id = ?", sid);
        return new Ctx(iid, admin, cid, sid);
    }

    @Test
    void putAfterDeleteIs410() throws Exception {
        Ctx a = seed("tomb-a");
        UUID id = UUID.randomUUID();
        String token = a.admin().accessToken();
        assertThat(api.put(a.base() + id, token, a.body()).statusCode()).isEqualTo(200);
        assertThat(api.delete(a.base() + id, token).statusCode()).isEqualTo(204);

        HttpResponse<String> retry = api.put(a.base() + id, token, a.body());
        assertThat(retry.statusCode()).as(retry.body()).isEqualTo(410);
        assertThat(api.json(retry).get("detail").asText()).isEqualTo("Session was deleted");
        assertThat(jdbc.queryForObject("select count(*) from session where id = ?", Integer.class, id)).isZero();
        // deleting again stays 404
        assertThat(api.delete(a.base() + id, token).statusCode()).isEqualTo(404);
    }

    @Test
    void tombstoneIsScopedToItsInstitution() throws Exception {
        Ctx a = seed("tomb-s1");
        Ctx b = seed("tomb-s2");
        UUID id = UUID.randomUUID();
        assertThat(api.put(a.base() + id, a.admin().accessToken(), a.body()).statusCode()).isEqualTo(200);
        assertThat(api.delete(a.base() + id, a.admin().accessToken()).statusCode()).isEqualTo(204);

        // Institution B never sees A's tombstone: the id is simply free for B, as before this change.
        var other = api.put(b.base() + id, b.admin().accessToken(), b.body());
        assertThat(other.statusCode()).as(other.body()).isEqualTo(200);
        // A foreign live session is still a 404 (not 410) for an institution without a tombstone for it.
        UUID live = UUID.randomUUID();
        assertThat(api.put(b.base() + live, b.admin().accessToken(), b.body()).statusCode()).isEqualTo(200);
        assertThat(api.put(a.base() + live, a.admin().accessToken(), a.body()).statusCode()).isEqualTo(404);
    }
}
