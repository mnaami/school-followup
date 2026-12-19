package org.schoolfollowup.tenancy.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.CapturingMailer;
import org.schoolfollowup.support.TestParents;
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

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class InvitationIT {

    private static final Duration WAIT = Duration.ofSeconds(10);

    @LocalServerPort
    int port;

    @Autowired
    CapturingMailer mailer;

    @Autowired
    MembershipRepository memberships;

    @Autowired
    JdbcTemplate jdbc;

    /** Invites {@code email} and returns the token from the captured mail. */
    private String invite(Api api, TestUser admin, UUID iid, String email, String role) throws Exception {
        int before = mailer.allTo(email).size();
        var r = api.post("/api/v1/institutions/" + iid + "/invitations", admin.accessToken(),
            "{\"email\":\"" + email + "\",\"role\":\"" + role + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(201);
        var mails = mailer.awaitCount(email, before + 1, WAIT);
        assertThat(mails).hasSize(before + 1);
        return CapturingMailer.extractPathToken(mails.get(mails.size() - 1).body());
    }

    private int accept(Api api, String token, String bearer) throws Exception {
        return api.post("/api/v1/invitations/" + token + "/accept", bearer, null).statusCode();
    }

    private int invitePost(Api api, TestUser admin, UUID iid, String json) throws Exception {
        return api.post("/api/v1/institutions/" + iid + "/invitations", admin.accessToken(), json).statusCode();
    }

    @Test
    void inviteAndAcceptAsNewUser() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "inv-admin");
        UUID iid = TestTenants.institution(api, admin);
        var teacher = TestUsers.register(api, "inv-teacher");

        var created = api.post("/api/v1/institutions/" + iid + "/invitations", admin.accessToken(),
            "{\"email\":\"  " + teacher.email().toUpperCase() + " \",\"role\":\"teacher\"}");
        assertThat(created.statusCode()).isEqualTo(201);
        var body = api.json(created);
        assertThat(body.get("email").asText()).isEqualTo(teacher.email());
        assertThat(body.get("role").asText()).isEqualTo("TEACHER");
        assertThat(body.get("expiresAt").asText()).isNotBlank();
        var mail = mailer.awaitTo(teacher.email(), WAIT).orElseThrow();
        assertThat(mail.body()).contains("/invitations/");
        String token = CapturingMailer.extractPathToken(mail.body());

        var accepted = api.post("/api/v1/invitations/" + token + "/accept", teacher.accessToken(), null);
        assertThat(accepted.statusCode()).isEqualTo(200);
        assertThat(api.json(accepted).get("institutionId").asText()).isEqualTo(iid.toString());
        assertThat(api.json(accepted).get("kind").asText()).isEqualTo("STAFF");

        var mine = api.json(api.get("/api/v1/institutions", teacher.accessToken()));
        assertThat(mine).hasSize(1);
        assertThat(mine.get(0).get("roles").toString()).isEqualTo("[\"TEACHER\"]");
        assertThat(api.json(api.get("/api/v1/me", teacher.accessToken())).get("emailVerified").asBoolean()).isTrue();
    }

    @Test
    void acceptAddsRoleToExistingMember() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "add-admin");
        var teacher = TestUsers.register(api, "add-teacher");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);

        String token = invite(api, admin, iid, teacher.email(), "ADMIN");
        assertThat(accept(api, token, teacher.accessToken())).isEqualTo(200);

        var mine = api.json(api.get("/api/v1/institutions", teacher.accessToken()));
        assertThat(mine).hasSize(1);
        assertThat(mine.get(0).get("roles").toString()).isEqualTo("[\"ADMIN\",\"TEACHER\"]");
    }

    @Test
    void acceptReactivatesDisabledMember() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "react-admin");
        var teacher = TestUsers.register(api, "react-teacher");
        UUID iid = TestTenants.institution(api, admin);
        var m = TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);
        m.change(java.util.Set.of(Role.TEACHER), org.schoolfollowup.tenancy.domain.MembershipStatus.DISABLED);
        memberships.save(m);

        String token = invite(api, admin, iid, teacher.email(), "TEACHER");
        assertThat(accept(api, token, teacher.accessToken())).isEqualTo(200);
        assertThat(api.json(api.get("/api/v1/institutions", teacher.accessToken()))).hasSize(1);
    }

    @Test
    void reinvitedDisabledAdminComesBackWithOnlyTheInvitedRole() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "dis-admin");
        var former = TestUsers.register(api, "dis-former");
        UUID iid = TestTenants.institution(api, admin);
        var m = TestTenants.addMember(memberships, iid, former, Role.ADMIN, Role.TEACHER);
        var disable = api.put("/api/v1/institutions/" + iid + "/members/" + m.getId(), admin.accessToken(),
            "{\"roles\":[\"ADMIN\",\"TEACHER\"],\"status\":\"DISABLED\"}");
        assertThat(disable.statusCode()).isEqualTo(200);

        String token = invite(api, admin, iid, former.email(), "TEACHER");
        assertThat(accept(api, token, former.accessToken())).isEqualTo(200);

        var mine = api.json(api.get("/api/v1/institutions", former.accessToken()));
        assertThat(mine).hasSize(1);
        assertThat(mine.get(0).get("roles").toString()).isEqualTo("[\"TEACHER\"]");
    }

    @Test
    void invitationPendingWhenMemberDisabledCannotBeAccepted() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "pend-admin");
        var member = TestUsers.register(api, "pend-member");
        UUID iid = TestTenants.institution(api, admin);
        var m = TestTenants.addMember(memberships, iid, member, Role.TEACHER);
        String token = invite(api, admin, iid, member.email(), "ADMIN");

        var disable = api.put("/api/v1/institutions/" + iid + "/members/" + m.getId(), admin.accessToken(),
            "{\"roles\":[\"TEACHER\"],\"status\":\"DISABLED\"}");
        assertThat(disable.statusCode()).isEqualTo(200);

        assertThat(accept(api, token, member.accessToken())).isEqualTo(404);
        assertThat(api.json(api.get("/api/v1/institutions", member.accessToken()))).isEmpty();
    }

    @Test
    void invitationPendingWhenMemberDemotedCannotRestoreTheRole() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "demote-admin");
        var member = TestUsers.register(api, "demote-member");
        UUID iid = TestTenants.institution(api, admin);
        var m = TestTenants.addMember(memberships, iid, member, Role.TEACHER);
        String token = invite(api, admin, iid, member.email(), "ADMIN");

        var promote = api.put("/api/v1/institutions/" + iid + "/members/" + m.getId(), admin.accessToken(),
            "{\"roles\":[\"ADMIN\",\"TEACHER\"],\"status\":\"ACTIVE\"}");
        assertThat(promote.statusCode()).isEqualTo(200);
        var demote = api.put("/api/v1/institutions/" + iid + "/members/" + m.getId(), admin.accessToken(),
            "{\"roles\":[\"TEACHER\"],\"status\":\"ACTIVE\"}");
        assertThat(demote.statusCode()).isEqualTo(200);

        assertThat(accept(api, token, member.accessToken())).isEqualTo(404);
        var mine = api.json(api.get("/api/v1/institutions", member.accessToken()));
        assertThat(mine.get(0).get("roles").toString()).isEqualTo("[\"TEACHER\"]");
    }

    @Test
    void anyAddressThatCanRegisterCanBeInvited() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "fmt-admin");
        UUID iid = TestTenants.institution(api, admin);
        String suffix = UUID.randomUUID().toString();
        for (String email : new String[] {"a+" + suffix + "@sub.example.co.uk", "o'brien-" + suffix + "@example.org",
            "x_" + suffix + "@a.b"}) {
            var registered = api.post("/api/v1/auth/register", null,
                "{\"email\":\"" + email + "\",\"password\":\"password123\",\"displayName\":\"Fmt\"}");
            assertThat(registered.statusCode()).as(email).isEqualTo(201);
            assertThat(invitePost(api, admin, iid, "{\"email\":\"" + email + "\",\"role\":\"TEACHER\"}"))
                .as(email).isEqualTo(201);
        }
        // one rule for both: a domain without a dot is rejected by register as well as by invite
        var noDot = "nodot-" + suffix + "@localhost";
        assertThat(api.post("/api/v1/auth/register", null,
            "{\"email\":\"" + noDot + "\",\"password\":\"password123\",\"displayName\":\"Fmt\"}").statusCode())
            .isEqualTo(400);
        assertThat(invitePost(api, admin, iid, "{\"email\":\"" + noDot + "\",\"role\":\"TEACHER\"}")).isEqualTo(400);
    }

    @Test
    void inviteExistingActiveMemberWithRoleIs409() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "dup-admin");
        var teacher = TestUsers.register(api, "dup-teacher");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);

        assertThat(invitePost(api, admin, iid, "{\"email\":\"" + teacher.email() + "\",\"role\":\"TEACHER\"}")).isEqualTo(409);
        assertThat(invitePost(api, admin, iid, "{\"email\":\"" + teacher.email() + "\",\"role\":\"ADMIN\"}")).isEqualTo(201);
    }

    @Test
    void wrongEmail403() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "wrong-admin");
        var invitee = TestUsers.register(api, "wrong-invitee");
        var other = TestUsers.register(api, "wrong-other");
        UUID iid = TestTenants.institution(api, admin);

        String token = invite(api, admin, iid, invitee.email(), "TEACHER");
        var r = api.post("/api/v1/invitations/" + token + "/accept", other.accessToken(), null);
        assertThat(r.statusCode()).isEqualTo(403);
        assertThat(r.body()).contains("This invitation was sent to another email address");
        // still usable by the right person
        assertThat(accept(api, token, invitee.accessToken())).isEqualTo(200);
    }

    @Test
    void acceptRequiresAuthentication() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "anon-admin");
        var invitee = TestUsers.register(api, "anon-invitee");
        UUID iid = TestTenants.institution(api, admin);

        String token = invite(api, admin, iid, invitee.email(), "TEACHER");
        assertThat(accept(api, token, null)).isEqualTo(401);
    }

    @Test
    void acceptTwice404() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "twice-admin");
        var invitee = TestUsers.register(api, "twice-invitee");
        UUID iid = TestTenants.institution(api, admin);

        String token = invite(api, admin, iid, invitee.email(), "TEACHER");
        assertThat(accept(api, token, invitee.accessToken())).isEqualTo(200);
        assertThat(accept(api, token, invitee.accessToken())).isEqualTo(404);
        assertThat(api.get("/api/v1/invitations/" + token, null).statusCode()).isEqualTo(404);
    }

    @Test
    void expired404() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "exp-admin");
        var invitee = TestUsers.register(api, "exp-invitee");
        UUID iid = TestTenants.institution(api, admin);

        String token = invite(api, admin, iid, invitee.email(), "TEACHER");
        jdbc.update("update invitation set expires_at = now() - interval '1 hour' where email = ?", invitee.email());
        assertThat(api.get("/api/v1/invitations/" + token, null).statusCode()).isEqualTo(404);
        assertThat(accept(api, token, invitee.accessToken())).isEqualTo(404);
        assertThat(api.json(api.get("/api/v1/institutions/" + iid + "/invitations", admin.accessToken()))).isEmpty();
    }

    @Test
    void revoked404() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "rev-admin");
        var invitee = TestUsers.register(api, "rev-invitee");
        UUID iid = TestTenants.institution(api, admin);

        String token = invite(api, admin, iid, invitee.email(), "TEACHER");
        var pending = api.json(api.get("/api/v1/institutions/" + iid + "/invitations", admin.accessToken()));
        assertThat(pending).hasSize(1);
        String id = pending.get(0).get("id").asText();

        assertThat(api.delete("/api/v1/institutions/" + iid + "/invitations/" + id, admin.accessToken()).statusCode()).isEqualTo(204);
        assertThat(api.delete("/api/v1/institutions/" + iid + "/invitations/" + id, admin.accessToken()).statusCode()).isEqualTo(404);
        assertThat(accept(api, token, invitee.accessToken())).isEqualTo(404);
        assertThat(api.get("/api/v1/invitations/" + token, null).statusCode()).isEqualTo(404);
        assertThat(api.json(api.get("/api/v1/institutions/" + iid + "/invitations", admin.accessToken()))).isEmpty();
    }

    @Test
    void reinviteRevokesPrevious() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "re-admin");
        var invitee = TestUsers.register(api, "re-invitee");
        UUID iid = TestTenants.institution(api, admin);

        String first = invite(api, admin, iid, invitee.email(), "TEACHER");
        String second = invite(api, admin, iid, invitee.email(), "TEACHER");
        assertThat(second).isNotEqualTo(first);
        assertThat(api.get("/api/v1/invitations/" + first, null).statusCode()).isEqualTo(404);
        assertThat(accept(api, first, invitee.accessToken())).isEqualTo(404);
        assertThat(api.json(api.get("/api/v1/institutions/" + iid + "/invitations", admin.accessToken()))).hasSize(1);
        assertThat(accept(api, second, invitee.accessToken())).isEqualTo(200);
    }

    @Test
    void previewPublic() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "prev-admin");
        var invitee = TestUsers.register(api, "prev-invitee");
        UUID iid = TestTenants.institution(api, admin);
        String name = api.json(api.get("/api/v1/institutions/" + iid, admin.accessToken())).get("name").asText();

        String token = invite(api, admin, iid, invitee.email(), "ADMIN");
        var r = api.get("/api/v1/invitations/" + token, null);
        assertThat(r.statusCode()).isEqualTo(200);
        var body = api.json(r);
        assertThat(body.get("institutionName").asText()).isEqualTo(name);
        assertThat(body.get("kind").asText()).isEqualTo("STAFF");
        assertThat(body.get("role").asText()).isEqualTo("ADMIN");
        assertThat(body.get("email").asText()).isEqualTo(invitee.email());
        assertThat(api.get("/api/v1/invitations/unknown-token", null).statusCode()).isEqualTo(404);
    }

    @Test
    void teacherCannotInvite403() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "tc-admin");
        var teacher = TestUsers.register(api, "tc-teacher");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);

        assertThat(invitePost(api, new TestUser(teacher.id(), teacher.email(), teacher.accessToken(), null), iid,
            "{\"email\":\"x@example.com\",\"role\":\"TEACHER\"}")).isEqualTo(403);
        assertThat(api.get("/api/v1/institutions/" + iid + "/invitations", teacher.accessToken()).statusCode()).isEqualTo(403);
    }

    @Test
    void outsiderGets404() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "out-admin");
        var outsider = TestUsers.register(api, "out-outsider");
        UUID iid = TestTenants.institution(api, admin);
        UUID otherIid = TestTenants.institution(api, outsider);

        assertThat(invitePost(api, outsider, iid, "{\"email\":\"x@example.com\",\"role\":\"TEACHER\"}")).isEqualTo(404);
        assertThat(api.get("/api/v1/institutions/" + iid + "/invitations", outsider.accessToken()).statusCode()).isEqualTo(404);

        // an invitation of institution A cannot be revoked through institution B
        invite(api, admin, iid, "pending-" + UUID.randomUUID() + "@example.com", "TEACHER");
        String id = api.json(api.get("/api/v1/institutions/" + iid + "/invitations", admin.accessToken())).get(0).get("id").asText();
        assertThat(api.delete("/api/v1/institutions/" + otherIid + "/invitations/" + id, outsider.accessToken()).statusCode()).isEqualTo(404);
    }

    @Test
    void invalidInviteInputIs400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "bad-admin");
        UUID iid = TestTenants.institution(api, admin);

        assertThat(invitePost(api, admin, iid, "{\"email\":\"\",\"role\":\"TEACHER\"}")).isEqualTo(400);
        assertThat(invitePost(api, admin, iid, "{\"email\":\"not-an-email\",\"role\":\"TEACHER\"}")).isEqualTo(400);
        assertThat(invitePost(api, admin, iid, "{\"role\":\"TEACHER\"}")).isEqualTo(400);
        assertThat(invitePost(api, admin, iid, "{\"email\":\"a@example.com\",\"role\":\"PARENT\"}")).isEqualTo(400);
        assertThat(invitePost(api, admin, iid, "{\"email\":\"a@example.com\"}")).isEqualTo(400);
        assertThat(invitePost(api, admin, iid, "{\"email\":\"a@example.com\",\"role\":null}")).isEqualTo(400);
    }

    /** Adds an unverified or unknown email as a parent of a new student; returns the token from the mail. */
    private String parentInvite(Api api, TestUser admin, UUID iid, UUID sid, String email, String relation)
        throws Exception {
        int before = mailer.allTo(email).size();
        assertThat(TestParents.add(api, admin.accessToken(), iid, sid, email, relation)).isEqualTo("INVITED");
        var mails = mailer.awaitCount(email, before + 1, WAIT);
        assertThat(mails).hasSize(before + 1);
        return CapturingMailer.extractPathToken(mails.get(mails.size() - 1).body());
    }

    private int links(UUID userId) {
        return jdbc.queryForObject("select count(*) from parent_student where parent_user_id = ?", Integer.class,
            userId);
    }

    @Test
    void parentTokenAcceptLinksAndVerifies() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "pacc-admin");
        UUID iid = TestTenants.institution(api, admin);
        UUID first = TestParents.student(api, admin, iid, "يوسف");
        UUID second = TestParents.student(api, admin, iid, "مريم");
        var parent = TestUsers.register(api, "pacc-parent");
        parentInvite(api, admin, iid, first, parent.email(), "FATHER");
        String token = parentInvite(api, admin, iid, second, parent.email(), "GUARDIAN");

        var accepted = api.post("/api/v1/invitations/" + token + "/accept", parent.accessToken(), null);
        assertThat(accepted.statusCode()).as(accepted.body()).isEqualTo(200);
        assertThat(api.json(accepted).get("kind").asText()).isEqualTo("PARENT");
        assertThat(api.json(accepted).get("institutionId").asText()).isEqualTo(iid.toString());

        assertThat(jdbc.queryForList("select student_id || ':' || relation from parent_student"
            + " where parent_user_id = ? order by relation", String.class, parent.id()))
            .containsExactly(first + ":FATHER", second + ":GUARDIAN");
        assertThat(api.json(api.get("/api/v1/me", parent.accessToken())).get("emailVerified").asBoolean()).isTrue();
        // A parent is not a member: no institution, and no membership row with a null role.
        assertThat(api.json(api.get("/api/v1/institutions", parent.accessToken()))).isEmpty();
        assertThat(jdbc.queryForObject("select count(*) from membership where user_id = ?", Integer.class,
            parent.id())).isZero();
        // Single use.
        assertThat(accept(api, token, parent.accessToken())).isEqualTo(404);
        assertThat(api.get("/api/v1/invitations/" + token, null).statusCode()).isEqualTo(404);
    }

    @Test
    void parentTokenOtherEmail403() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "pother-admin");
        UUID iid = TestTenants.institution(api, admin);
        UUID sid = TestParents.student(api, admin, iid, "عمر");
        String email = TestParents.unknownEmail("pother-parent");
        String token = parentInvite(api, admin, iid, sid, email, "MOTHER");
        var stranger = TestUsers.register(api, "pother-stranger");

        assertThat(accept(api, token, stranger.accessToken())).isEqualTo(403);
        assertThat(links(stranger.id())).isZero();
        assertThat(api.get("/api/v1/invitations/" + token, null).statusCode()).as("still pending").isEqualTo(200);
    }

    @Test
    void previewShowsParentKind() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "pprev-admin");
        UUID iid = TestTenants.institution(api, admin);
        String name = api.json(api.get("/api/v1/institutions/" + iid, admin.accessToken())).get("name").asText();
        UUID sid = TestParents.student(api, admin, iid, "سلمان");
        String email = TestParents.unknownEmail("pprev-parent");
        String token = parentInvite(api, admin, iid, sid, email, "FATHER");

        var r = api.get("/api/v1/invitations/" + token, null);
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        var body = api.json(r);
        assertThat(body.get("kind").asText()).isEqualTo("PARENT");
        assertThat(body.has("role") && !body.get("role").isNull()).as(r.body()).isFalse();
        assertThat(body.get("institutionName").asText()).isEqualTo(name);
        assertThat(body.get("email").asText()).isEqualTo(email);
    }

    @Test
    void acceptingAStaffInvitationClaimsPendingParentInvitations() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "inv-claim-admin");
        UUID iid = TestTenants.institution(api, admin);
        var otherAdmin = TestUsers.register(api, "inv-claim-other");
        UUID otherIid = TestTenants.institution(api, otherAdmin);
        UUID child = TestParents.student(api, otherAdmin, otherIid, "سلمى");
        var invitee = TestUsers.register(api, "inv-claim-p"); // unverified: the parent invitation stays pending
        assertThat(TestParents.add(api, otherAdmin.accessToken(), otherIid, child, invitee.email(), "MOTHER"))
            .isEqualTo("INVITED");
        String token = invite(api, admin, iid, invitee.email(), "TEACHER");

        assertThat(accept(api, token, invitee.accessToken())).isEqualTo(200);

        assertThat(jdbc.queryForList("select student_id from parent_student where parent_user_id = ?", UUID.class,
            invitee.id())).as("the verified email claims the other institution's parent invitation")
            .containsExactly(child);
        assertThat(jdbc.queryForObject("select count(*) from invitation where email = ? and intended = 'PARENT'"
            + " and accepted_at is not null", Integer.class, invitee.email())).isEqualTo(1);
        assertThat(api.json(api.get("/api/v1/me", invitee.accessToken())).get("childrenCount").asInt()).isEqualTo(1);
    }
}
