package org.schoolfollowup.tenancy.api;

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
class MemberIT {

    @LocalServerPort
    int port;

    @Autowired
    MembershipRepository memberships;

    private JsonNode memberOf(Api api, String token, UUID iid, UUID userId) throws Exception {
        for (JsonNode m : api.json(api.get("/api/v1/institutions/" + iid + "/members", token))) {
            if (m.get("userId").asText().equals(userId.toString())) {
                return m;
            }
        }
        throw new AssertionError("member not listed");
    }

    @Test
    void membersListShowsDetails() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "mem-admin");
        var teacher = TestUsers.register(api, "mem-teacher");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);

        var m = memberOf(api, teacher.accessToken(), iid, teacher.id());
        assertThat(m.get("email").asText()).isEqualTo(teacher.email());
        assertThat(m.get("displayName").asText()).isEqualTo("Test User");
        assertThat(m.get("status").asText()).isEqualTo("ACTIVE");
        assertThat(m.get("roles").toString()).contains("TEACHER").doesNotContain("ADMIN");
        assertThat(api.json(api.get("/api/v1/institutions/" + iid + "/members", admin.accessToken())).size()).isEqualTo(2);
    }

    @Test
    void lastAdminProtected() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "last-admin");
        UUID iid = TestTenants.institution(api, admin);
        String mid = memberOf(api, admin.accessToken(), iid, admin.id()).get("membershipId").asText();
        String url = "/api/v1/institutions/" + iid + "/members/" + mid;

        assertThat(api.put(url, admin.accessToken(), "{\"roles\":[\"TEACHER\"],\"status\":\"ACTIVE\"}").statusCode()).isEqualTo(400);
        var disable = api.put(url, admin.accessToken(), "{\"roles\":[\"ADMIN\"],\"status\":\"DISABLED\"}");
        assertThat(disable.statusCode()).isEqualTo(400);
        assertThat(api.json(disable).get("detail").asText()).isEqualTo("An institution needs at least one active admin");
        assertThat(api.put(url, admin.accessToken(), "{\"roles\":[],\"status\":\"ACTIVE\"}").statusCode()).isEqualTo(400);

        // a second active admin makes the change legal
        var second = TestUsers.register(api, "second-admin");
        TestTenants.addMember(memberships, iid, second, Role.ADMIN);
        assertThat(api.put(url, admin.accessToken(), "{\"roles\":[\"TEACHER\"],\"status\":\"ACTIVE\"}").statusCode()).isEqualTo(200);
        // ...but now the second one is the last
        String secondMid = memberOf(api, second.accessToken(), iid, second.id()).get("membershipId").asText();
        assertThat(api.put("/api/v1/institutions/" + iid + "/members/" + secondMid, second.accessToken(),
            "{\"roles\":[\"ADMIN\"],\"status\":\"DISABLED\"}").statusCode()).isEqualTo(400);
    }

    @Test
    void disabledAdminDoesNotCountAsActiveAdmin() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "dis-admin");
        var other = TestUsers.register(api, "dis-other");
        UUID iid = TestTenants.institution(api, admin);
        var otherMembership = TestTenants.addMember(memberships, iid, other, Role.ADMIN);
        String adminMid = memberOf(api, admin.accessToken(), iid, admin.id()).get("membershipId").asText();

        assertThat(api.put("/api/v1/institutions/" + iid + "/members/" + otherMembership.getId(), admin.accessToken(),
            "{\"roles\":[\"ADMIN\"],\"status\":\"DISABLED\"}").statusCode()).isEqualTo(200);
        assertThat(api.put("/api/v1/institutions/" + iid + "/members/" + adminMid, admin.accessToken(),
            "{\"roles\":[\"TEACHER\"],\"status\":\"ACTIVE\"}").statusCode()).isEqualTo(400);
    }

    @Test
    void disabledMemberLosesAccess() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "dm-admin");
        var member = TestUsers.register(api, "dm-member");
        UUID iid = TestTenants.institution(api, admin);
        var membership = TestTenants.addMember(memberships, iid, member, Role.TEACHER);
        assertThat(api.get("/api/v1/institutions/" + iid, member.accessToken()).statusCode()).isEqualTo(200);

        var response = api.put("/api/v1/institutions/" + iid + "/members/" + membership.getId(), admin.accessToken(),
            "{\"roles\":[\"TEACHER\"],\"status\":\"DISABLED\"}");
        assertThat(response.statusCode()).isEqualTo(200);

        assertThat(api.get("/api/v1/institutions/" + iid, member.accessToken()).statusCode()).isEqualTo(404);
        assertThat(api.json(api.get("/api/v1/institutions", member.accessToken())).size()).isZero();
        // admins still see the disabled membership so it can be re-enabled
        assertThat(memberOf(api, admin.accessToken(), iid, member.id()).get("status").asText()).isEqualTo("DISABLED");

        var reenable = api.put("/api/v1/institutions/" + iid + "/members/" + membership.getId(), admin.accessToken(),
            "{\"roles\":[\"TEACHER\"],\"status\":\"ACTIVE\"}");
        assertThat(reenable.statusCode()).isEqualTo(200);
        assertThat(api.get("/api/v1/institutions/" + iid, member.accessToken()).statusCode()).isEqualTo(200);
    }

    @Test
    void foreignMembershipId404() throws Exception {
        var api = new Api(port);
        var adminA = TestUsers.register(api, "fm-a");
        var adminB = TestUsers.register(api, "fm-b");
        UUID a = TestTenants.institution(api, adminA);
        UUID b = TestTenants.institution(api, adminB);
        String midB = memberOf(api, adminB.accessToken(), b, adminB.id()).get("membershipId").asText();

        var response = api.put("/api/v1/institutions/" + a + "/members/" + midB, adminA.accessToken(),
            "{\"roles\":[\"TEACHER\"],\"status\":\"DISABLED\"}");
        assertThat(response.statusCode()).isEqualTo(404);
        // B untouched
        assertThat(memberOf(api, adminB.accessToken(), b, adminB.id()).get("status").asText()).isEqualTo("ACTIVE");
    }

    @Test
    void teacherCannotChangeMembersAndOutsiderCannotList() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "tc-admin");
        var teacher = TestUsers.register(api, "tc-teacher");
        var outsider = TestUsers.register(api, "tc-outsider");
        UUID iid = TestTenants.institution(api, admin);
        var tm = TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);
        String url = "/api/v1/institutions/" + iid + "/members/" + tm.getId();

        assertThat(api.put(url, teacher.accessToken(), "{\"roles\":[\"ADMIN\"],\"status\":\"ACTIVE\"}").statusCode()).isEqualTo(403);
        assertThat(api.get("/api/v1/institutions/" + iid + "/members", outsider.accessToken()).statusCode()).isEqualTo(404);
        assertThat(api.put(url, outsider.accessToken(), "{\"roles\":[\"ADMIN\"],\"status\":\"ACTIVE\"}").statusCode()).isEqualTo(404);
    }

    @Test
    void nullRoleEntryIs400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "nullrole-admin");
        UUID iid = TestTenants.institution(api, admin);
        String mid = memberOf(api, admin.accessToken(), iid, admin.id()).get("membershipId").asText();
        assertThat(api.put("/api/v1/institutions/" + iid + "/members/" + mid, admin.accessToken(),
            "{\"roles\":[null],\"status\":\"ACTIVE\"}").statusCode()).isEqualTo(400);
    }
}
