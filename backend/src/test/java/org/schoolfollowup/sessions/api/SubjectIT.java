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
class SubjectIT {

    @LocalServerPort
    int port;

    @Autowired
    MembershipRepository memberships;

    private String base(UUID iid) {
        return "/api/v1/institutions/" + iid + "/subjects";
    }

    @Test
    void builtInsListedFirst() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "sub-admin");
        UUID iid = TestTenants.institution(api, admin);
        api.post(base(iid), admin.accessToken(), "{\"nameAr\":\"نحو\",\"kind\":\"GENERAL\"}");

        JsonNode list = api.json(api.get(base(iid), admin.accessToken()));
        assertThat(list).hasSize(4);
        assertThat(list.get(0).get("code").asText()).isEqualTo("QURAN");
        assertThat(list.get(0).get("kind").asText()).isEqualTo("QURAN");
        assertThat(list.get(0).get("nameAr").asText()).isEqualTo("تحفيظ");
        assertThat(list.get(0).get("builtIn").asBoolean()).isTrue();
        assertThat(list.get(1).get("code").asText()).isEqualTo("LESSON");
        assertThat(list.get(1).get("kind").asText()).isEqualTo("GENERAL");
        assertThat(list.get(2).get("code").asText()).isEqualTo("SIRA");
        assertThat(list.get(3).get("code").asText()).isEqualTo("CUSTOM_1");
        assertThat(list.get(3).get("builtIn").asBoolean()).isFalse();
    }

    @Test
    void customSubjectCrud() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "sub-crud");
        UUID iid = TestTenants.institution(api, admin);
        String t = admin.accessToken();

        var c = api.post(base(iid), t, "{\"nameAr\":\"  فقه  \",\"kind\":\"GENERAL\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        JsonNode created = api.json(c);
        assertThat(created.get("code").asText()).isEqualTo("CUSTOM_1");
        assertThat(created.get("nameAr").asText()).isEqualTo("فقه");
        String id = created.get("id").asText();

        var u = api.put(base(iid) + "/" + id, t, "{\"nameAr\":\"فقه ميسر\"}");
        assertThat(u.statusCode()).as(u.body()).isEqualTo(200);
        assertThat(api.json(u).get("nameAr").asText()).isEqualTo("فقه ميسر");

        assertThat(api.delete(base(iid) + "/" + id, t).statusCode()).isEqualTo(204);
        assertThat(api.json(api.get(base(iid), t))).hasSize(3);

        // archived subjects still count towards the code sequence
        var c2 = api.post(base(iid), t, "{\"nameAr\":\"أدب\",\"kind\":\"GENERAL\"}");
        assertThat(api.json(c2).get("code").asText()).isEqualTo("CUSTOM_2");
    }

    @Test
    void validation400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "sub-val");
        UUID iid = TestTenants.institution(api, admin);
        String t = admin.accessToken();

        assertThat(api.post(base(iid), t, "{\"nameAr\":\"  \",\"kind\":\"GENERAL\"}").statusCode()).isEqualTo(400);
        assertThat(api.post(base(iid), t, "{\"nameAr\":\"" + "x".repeat(101) + "\",\"kind\":\"GENERAL\"}").statusCode()).isEqualTo(400);
        assertThat(api.post(base(iid), t, "{\"nameAr\":\"x\",\"kind\":\"OTHER\"}").statusCode()).isEqualTo(400);
        assertThat(api.post(base(iid), t, "{\"nameAr\":\"x\"}").statusCode()).isEqualTo(400);
    }

    @Test
    void builtInImmutable400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "sub-imm");
        UUID iid = TestTenants.institution(api, admin);
        String quranId = api.json(api.get(base(iid), admin.accessToken())).get(0).get("id").asText();

        var u = api.put(base(iid) + "/" + quranId, admin.accessToken(), "{\"nameAr\":\"x\"}");
        assertThat(u.statusCode()).isEqualTo(400);
        assertThat(api.json(u).get("detail").asText()).isEqualTo("Built-in subjects cannot be changed");
        assertThat(api.delete(base(iid) + "/" + quranId, admin.accessToken()).statusCode()).isEqualTo(400);
    }

    @Test
    void foreignSubject404() throws Exception {
        var api = new Api(port);
        var a = TestUsers.register(api, "sub-fa");
        var b = TestUsers.register(api, "sub-fb");
        UUID iidA = TestTenants.institution(api, a);
        UUID iidB = TestTenants.institution(api, b);
        var c = api.post(base(iidB), b.accessToken(), "{\"nameAr\":\"سرية\",\"kind\":\"GENERAL\"}");
        String idB = api.json(c).get("id").asText();

        assertThat(api.put(base(iidA) + "/" + idB, a.accessToken(), "{\"nameAr\":\"x\"}").statusCode()).isEqualTo(404);
        assertThat(api.delete(base(iidA) + "/" + idB, a.accessToken()).statusCode()).isEqualTo(404);
        assertThat(api.json(api.get(base(iidA), a.accessToken()))).hasSize(3);
    }

    @Test
    void teacherCanListButNotEdit() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "sub-adm2");
        var teacher = TestUsers.register(api, "sub-tch");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);

        assertThat(api.get(base(iid), teacher.accessToken()).statusCode()).isEqualTo(200);
        assertThat(api.post(base(iid), teacher.accessToken(), "{\"nameAr\":\"x\",\"kind\":\"GENERAL\"}").statusCode()).isEqualTo(403);
    }
}
