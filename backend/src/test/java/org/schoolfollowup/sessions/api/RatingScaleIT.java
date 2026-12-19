package org.schoolfollowup.sessions.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import tools.jackson.databind.JsonNode;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class RatingScaleIT {

    @LocalServerPort
    int port;

    @Autowired
    MembershipRepository memberships;

    private String base(UUID iid) {
        return "/api/v1/institutions/" + iid + "/rating-scale";
    }

    private String level(int rank, String label) {
        return "{\"rank\":" + rank + ",\"labelAr\":\"" + label
            + "\",\"countsAsMemorized\":true,\"flagsRevision\":false,\"color\":\"#112233\"}";
    }

    @Test
    void newInstitutionGetsDefaultScale() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "rs-admin");
        UUID iid = TestTenants.institution(api, admin);

        var r = api.get(base(iid), admin.accessToken());
        assertThat(r.statusCode()).isEqualTo(200);
        JsonNode levels = api.json(r);
        assertThat(levels).hasSize(5);
        String[] labels = {"ممتاز", "جيد", "متوسط", "ضعيف", "لم يحفظ"};
        String[] colors = {"#2E7D32", "#558B2F", "#F9A825", "#EF6C00", "#C62828"};
        for (int i = 0; i < 5; i++) {
            JsonNode l = levels.get(i);
            int rank = 5 - i;
            assertThat(l.get("rank").asInt()).isEqualTo(rank);
            assertThat(l.get("labelAr").asText()).isEqualTo(labels[i]);
            assertThat(l.get("color").asText()).isEqualTo(colors[i]);
            assertThat(l.get("countsAsMemorized").asBoolean()).isEqualTo(rank != 1);
            assertThat(l.get("flagsRevision").asBoolean()).isEqualTo(rank == 2);
            assertThat(l.get("archived").asBoolean()).isFalse();
        }
    }

    @Test
    void archiveHidesFromDefaultList() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "rs-arch");
        UUID iid = TestTenants.institution(api, admin);
        String id = api.json(api.get(base(iid), admin.accessToken())).get(0).get("id").asText();

        var d = api.delete(base(iid) + "/" + id, admin.accessToken());
        assertThat(d.statusCode()).isEqualTo(204);

        assertThat(api.json(api.get(base(iid), admin.accessToken()))).hasSize(4);
        JsonNode archived = api.json(api.get(base(iid) + "?archived=true", admin.accessToken()));
        assertThat(archived).hasSize(1);
        assertThat(archived.get(0).get("id").asText()).isEqualTo(id);
        assertThat(archived.get(0).get("archived").asBoolean()).isTrue();

        // the freed rank can be reused
        var again = api.post(base(iid), admin.accessToken(), level(5, "ممتاز جدا"));
        assertThat(again.statusCode()).as(again.body()).isEqualTo(201);
    }

    @Test
    void createAndUpdate() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "rs-crud");
        UUID iid = TestTenants.institution(api, admin);

        var c = api.post(base(iid), admin.accessToken(), level(7, "  رائع  "));
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        JsonNode created = api.json(c);
        assertThat(created.get("labelAr").asText()).isEqualTo("رائع");
        String id = created.get("id").asText();

        var u = api.put(base(iid) + "/" + id, admin.accessToken(), level(8, "رائع جدا"));
        assertThat(u.statusCode()).as(u.body()).isEqualTo(200);
        assertThat(api.json(u).get("rank").asInt()).isEqualTo(8);

        // updating without changing the rank is not a duplicate of itself
        var same = api.put(base(iid) + "/" + id, admin.accessToken(), level(8, "رائع"));
        assertThat(same.statusCode()).as(same.body()).isEqualTo(200);
    }

    @Test
    void duplicateRank409() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "rs-dup");
        UUID iid = TestTenants.institution(api, admin);

        var r = api.post(base(iid), admin.accessToken(), level(5, "آخر"));
        assertThat(r.statusCode()).isEqualTo(409);

        var c = api.post(base(iid), admin.accessToken(), level(9, "تسعة"));
        String id = api.json(c).get("id").asText();
        var u = api.put(base(iid) + "/" + id, admin.accessToken(), level(4, "تسعة"));
        assertThat(u.statusCode()).isEqualTo(409);
    }

    @Test
    void validation400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "rs-val");
        UUID iid = TestTenants.institution(api, admin);
        String t = admin.accessToken();

        assertThat(api.post(base(iid), t, level(0, "x")).statusCode()).isEqualTo(400);
        assertThat(api.post(base(iid), t, level(11, "x")).statusCode()).isEqualTo(400);
        assertThat(api.post(base(iid), t, level(6, "   ")).statusCode()).isEqualTo(400);
        assertThat(api.post(base(iid), t, level(6, "x".repeat(101))).statusCode()).isEqualTo(400);
        assertThat(api.post(base(iid), t, level(6, "x").replace("#112233", "red")).statusCode()).isEqualTo(400);
        assertThat(api.post(base(iid), t, "{\"labelAr\":\"x\",\"color\":\"#112233\"}").statusCode()).isEqualTo(400);
    }

    @Test
    void teacherCannotEdit403() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "rs-adm2");
        var teacher = TestUsers.register(api, "rs-tch");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);
        String id = api.json(api.get(base(iid), admin.accessToken())).get(0).get("id").asText();

        assertThat(api.get(base(iid), teacher.accessToken()).statusCode()).isEqualTo(200);
        assertThat(api.post(base(iid), teacher.accessToken(), level(9, "x")).statusCode()).isEqualTo(403);
        assertThat(api.put(base(iid) + "/" + id, teacher.accessToken(), level(5, "x")).statusCode()).isEqualTo(403);
        assertThat(api.delete(base(iid) + "/" + id, teacher.accessToken()).statusCode()).isEqualTo(403);
    }

    @Test
    void foreignLevel404() throws Exception {
        var api = new Api(port);
        var a = TestUsers.register(api, "rs-fa");
        var b = TestUsers.register(api, "rs-fb");
        UUID iidA = TestTenants.institution(api, a);
        UUID iidB = TestTenants.institution(api, b);
        String idB = api.json(api.get(base(iidB), b.accessToken())).get(0).get("id").asText();

        assertThat(api.put(base(iidA) + "/" + idB, a.accessToken(), level(5, "x")).statusCode()).isEqualTo(404);
        assertThat(api.delete(base(iidA) + "/" + idB, a.accessToken()).statusCode()).isEqualTo(404);
    }
}
