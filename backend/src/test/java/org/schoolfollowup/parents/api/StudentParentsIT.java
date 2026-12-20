package org.schoolfollowup.parents.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CopyOnWriteArrayList;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.parents.domain.ParentUnlinked;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.CapturingMailer;
import org.schoolfollowup.support.CapturingMailer.Mail;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.context.event.EventListener;
import org.springframework.jdbc.core.JdbcTemplate;
import tools.jackson.databind.JsonNode;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import({TestcontainersConfiguration.class, StudentParentsIT.Events.class})
class StudentParentsIT {

    private static final Duration WAIT = Duration.ofSeconds(10);

    /** Collects {@link ParentUnlinked} events (they are published on the server thread). */
    @TestConfiguration
    static class Events {
        final List<ParentUnlinked> unlinked = new CopyOnWriteArrayList<>();

        @EventListener
        void on(ParentUnlinked event) {
            unlinked.add(event);
        }
    }

    @LocalServerPort
    int port;

    @Autowired
    CapturingMailer mailer;

    @Autowired
    MembershipRepository memberships;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    Events events;

    private Api api;

    @BeforeEach
    void clearEvents() {
        events.unlinked.clear();
    }

    private record Tenant(TestUser admin, UUID iid) {}

    private Tenant tenant(String prefix) throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, prefix);
        return new Tenant(admin, TestTenants.institution(api, admin));
    }

    private String student(Tenant t, String firstName) throws Exception {
        var r = api.post("/api/v1/institutions/" + t.iid() + "/students", t.admin().accessToken(),
            "{\"firstName\":\"" + firstName + "\",\"lastName\":\"الأمين\",\"gender\":\"MALE\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(201);
        return api.json(r).get("id").asText();
    }

    private String parents(Tenant t, String sid) {
        return "/api/v1/institutions/" + t.iid() + "/students/" + sid + "/parents";
    }

    private TestUser verifiedUser(String prefix) throws Exception {
        TestUser u = TestUsers.register(api, prefix);
        jdbc.update("update app_user set email_verified = true where id = ?", u.id());
        return u;
    }

    private static String unknownEmail(String prefix) {
        return prefix + "-" + UUID.randomUUID() + "@example.com";
    }

    private JsonNode add(Tenant t, String sid, String token, String email, String relation) throws Exception {
        var r = api.post(parents(t, sid), token, "{\"email\":\"" + email + "\",\"relation\":\"" + relation + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return api.json(r);
    }

    private JsonNode list(Tenant t, String sid) throws Exception {
        var r = api.get(parents(t, sid), t.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return api.json(r);
    }

    private Mail awaitMail(String email, int count) throws InterruptedException {
        var mails = mailer.awaitCount(email, count, WAIT);
        assertThat(mails).hasSize(count);
        return mails.get(count - 1);
    }

    private int pendingParentInvitations(String email) {
        return jdbc.queryForObject("select count(*) from invitation where email = ? and intended = 'PARENT'"
            + " and accepted_at is null and revoked_at is null", Integer.class, email);
    }

    @Test
    void linksVerifiedUserImmediately() throws Exception {
        Tenant t = tenant("par-link");
        String sid = student(t, "يوسف");
        TestUser parent = verifiedUser("par-link-p");
        int mailsBefore = mailer.allTo(parent.email()).size();

        assertThat(add(t, sid, t.admin().accessToken(), parent.email().toUpperCase(), "FATHER")
            .get("status").asText()).isEqualTo("LINKED");

        JsonNode body = list(t, sid);
        assertThat(body.get("linked")).hasSize(1);
        JsonNode linked = body.get("linked").get(0);
        assertThat(linked.get("userId").asText()).isEqualTo(parent.id().toString());
        assertThat(linked.get("email").asText()).isEqualTo(parent.email());
        assertThat(linked.get("displayName").asText()).isEqualTo("Test User");
        assertThat(linked.get("relation").asText()).isEqualTo("FATHER");
        assertThat(body.get("pending")).isEmpty();
        assertThat(pendingParentInvitations(parent.email())).isZero();

        Mail notice = awaitMail(parent.email(), mailsBefore + 1);
        assertThat(notice.body()).contains("يوسف").doesNotContain("/invitations/");

        // Re-linking the same parent changes the relation and keeps one link.
        assertThat(add(t, sid, t.admin().accessToken(), parent.email(), "GUARDIAN").get("status").asText())
            .isEqualTo("LINKED");
        JsonNode again = list(t, sid).get("linked");
        assertThat(again).hasSize(1);
        assertThat(again.get(0).get("relation").asText()).isEqualTo("GUARDIAN");
        // Only a new link sends the notice: after the relation change, the next mail is the second child's notice.
        add(t, student(t, "إدريس"), t.admin().accessToken(), parent.email(), "FATHER");
        Mail next = awaitMail(parent.email(), mailsBefore + 2);
        assertThat(next.body()).contains("إدريس").doesNotContain("يوسف");
    }

    @Test
    void invitesUnknownEmail() throws Exception {
        Tenant t = tenant("par-inv");
        String sid = student(t, "مريم");
        String email = unknownEmail("par-inv-p");

        assertThat(add(t, sid, t.admin().accessToken(), "  " + email.toUpperCase() + " ", "MOTHER")
            .get("status").asText()).isEqualTo("INVITED");

        JsonNode body = list(t, sid);
        assertThat(body.get("linked")).isEmpty();
        assertThat(body.get("pending")).hasSize(1);
        JsonNode pending = body.get("pending").get(0);
        assertThat(pending.get("email").asText()).isEqualTo(email);
        assertThat(pending.get("relation").asText()).isEqualTo("MOTHER");
        assertThat(pending.get("invitationId").asText()).isNotBlank();
        assertThat(Instant.parse(pending.get("expiresAt").asText()))
            .isAfter(Instant.now().plus(Duration.ofDays(6)));

        Mail mail = awaitMail(email, 1);
        assertThat(mail.body()).contains("مريم");
        assertThat(CapturingMailer.extractPathToken(mail.body())).isNotBlank();

        // A parent invitation is not a staff invitation: the admin's staff list does not show it.
        var staff = api.get("/api/v1/institutions/" + t.iid() + "/invitations", t.admin().accessToken());
        assertThat(api.json(staff)).isEmpty();
    }

    @Test
    void unverifiedAccountGetsNoLink() throws Exception {
        Tenant t = tenant("par-unv");
        String sid = student(t, "عمر");
        TestUser squatter = TestUsers.register(api, "par-unv-p");

        assertThat(add(t, sid, t.admin().accessToken(), squatter.email(), "FATHER").get("status").asText())
            .isEqualTo("INVITED");

        JsonNode body = list(t, sid);
        assertThat(body.get("linked")).isEmpty();
        assertThat(body.get("pending")).hasSize(1);
        assertThat(jdbc.queryForObject("select count(*) from parent_student where parent_user_id = ?",
            Integer.class, squatter.id())).isZero();
    }

    @Test
    void secondChildJoinsSamePendingInvitation() throws Exception {
        Tenant t = tenant("par-two");
        String first = student(t, "سلمان");
        String second = student(t, "فاطمة");
        String email = unknownEmail("par-two-p");

        add(t, first, t.admin().accessToken(), email, "FATHER");
        add(t, second, t.admin().accessToken(), email, "GUARDIAN");

        assertThat(pendingParentInvitations(email)).isEqualTo(1);
        UUID invitationId = jdbc.queryForObject("select id from invitation where email = ?", UUID.class, email);
        assertThat(jdbc.queryForObject("select count(*) from invitation_student where invitation_id = ?",
            Integer.class, invitationId)).isEqualTo(2);
        // Each pending child keeps its own relation.
        assertThat(jdbc.queryForObject("select relation from invitation_student where invitation_id = ?"
            + " and student_id = ?::uuid", String.class, invitationId, first)).isEqualTo("FATHER");
        assertThat(jdbc.queryForObject("select relation from invitation_student where invitation_id = ?"
            + " and student_id = ?::uuid", String.class, invitationId, second)).isEqualTo("GUARDIAN");
        JsonNode firstPending = list(t, first).get("pending");
        assertThat(firstPending).hasSize(1);
        assertThat(firstPending.get(0).get("invitationId").asText()).isEqualTo(invitationId.toString());
        assertThat(firstPending.get(0).get("relation").asText()).isEqualTo("FATHER");
        assertThat(list(t, second).get("pending").get(0).get("relation").asText()).isEqualTo("GUARDIAN");

        // Each add sends a fresh token; the latest mail names both children.
        Mail latest = awaitMail(email, 2);
        assertThat(latest.body()).contains("سلمان").contains("فاطمة");
    }

    @Test
    void parentInviteDoesNotRevokeStaffInvite() throws Exception {
        Tenant t = tenant("par-staff");
        String sid = student(t, "خالد");
        String email = unknownEmail("par-staff-p");

        var staff = api.post("/api/v1/institutions/" + t.iid() + "/invitations", t.admin().accessToken(),
            "{\"email\":\"" + email + "\",\"role\":\"TEACHER\"}");
        assertThat(staff.statusCode()).as(staff.body()).isEqualTo(201);
        String staffId = api.json(staff).get("id").asText();

        add(t, sid, t.admin().accessToken(), email, "FATHER");
        assertThat(jdbc.queryForObject("select revoked_at is null from invitation where id = ?::uuid",
            Boolean.class, staffId)).isTrue();

        // And a staff re-invite leaves the parent invitation alone.
        var reinvite = api.post("/api/v1/institutions/" + t.iid() + "/invitations", t.admin().accessToken(),
            "{\"email\":\"" + email + "\",\"role\":\"ADMIN\"}");
        assertThat(reinvite.statusCode()).as(reinvite.body()).isEqualTo(201);
        assertThat(pendingParentInvitations(email)).isEqualTo(1);
        assertThat(list(t, sid).get("pending")).hasSize(1);
    }

    @Test
    void removeParentUnlinks() throws Exception {
        Tenant t = tenant("par-rm");
        String sid = student(t, "حمزة");
        TestUser parent = verifiedUser("par-rm-p");
        add(t, sid, t.admin().accessToken(), parent.email(), "FATHER");

        var r = api.delete(parents(t, sid) + "/" + parent.id(), t.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(204);
        assertThat(list(t, sid).get("linked")).isEmpty();
        assertThat(events.unlinked).containsExactly(new ParentUnlinked(parent.id(), UUID.fromString(sid)));

        var again = api.delete(parents(t, sid) + "/" + parent.id(), t.admin().accessToken());
        assertThat(again.statusCode()).as(again.body()).isEqualTo(404);
    }

    @Test
    void removePendingDropsOnlyThisStudent() throws Exception {
        Tenant t = tenant("par-rmp");
        String first = student(t, "أنس");
        String second = student(t, "زينب");
        String email = unknownEmail("par-rmp-p");
        add(t, first, t.admin().accessToken(), email, "MOTHER");
        add(t, second, t.admin().accessToken(), email, "MOTHER");
        String invId = list(t, first).get("pending").get(0).get("invitationId").asText();

        var r = api.delete("/api/v1/institutions/" + t.iid() + "/students/" + first + "/parent-invitations/" + invId,
            t.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(204);
        assertThat(list(t, first).get("pending")).isEmpty();
        assertThat(list(t, second).get("pending")).hasSize(1);
        assertThat(pendingParentInvitations(email)).isEqualTo(1);

        var last = api.delete("/api/v1/institutions/" + t.iid() + "/students/" + second + "/parent-invitations/"
            + invId, t.admin().accessToken());
        assertThat(last.statusCode()).as(last.body()).isEqualTo(204);
        assertThat(list(t, second).get("pending")).isEmpty();
        assertThat(pendingParentInvitations(email)).as("revoked once no students are left").isZero();

        var gone = api.delete("/api/v1/institutions/" + t.iid() + "/students/" + second + "/parent-invitations/"
            + invId, t.admin().accessToken());
        assertThat(gone.statusCode()).as(gone.body()).isEqualTo(404);
    }

    @Test
    void teacherCanLinkAdminCanLink() throws Exception {
        Tenant t = tenant("par-roles");
        String sid = student(t, "بلال");
        TestUser teacher = TestUsers.register(api, "par-roles-t");
        TestTenants.addMember(memberships, t.iid(), teacher, Role.TEACHER);

        assertThat(add(t, sid, teacher.accessToken(), unknownEmail("par-roles-a"), "FATHER")
            .get("status").asText()).isEqualTo("INVITED");
        assertThat(add(t, sid, t.admin().accessToken(), verifiedUser("par-roles-b").email(), "MOTHER")
            .get("status").asText()).isEqualTo("LINKED");
        var r = api.get(parents(t, sid), teacher.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        assertThat(api.json(r).get("linked")).hasSize(1);
        assertThat(api.json(r).get("pending")).hasSize(1);
    }

    @Test
    void relationIsRequired() throws Exception {
        Tenant t = tenant("par-rel");
        String sid = student(t, "سعد");
        var r = api.post(parents(t, sid), t.admin().accessToken(),
            "{\"email\":\"" + unknownEmail("par-rel-p") + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(400);
        assertThat(api.json(r).get("errors").has("relation")).as(r.body()).isTrue();
    }

    @Test
    void inactiveStudentCannotGetParents() throws Exception {
        Tenant t = tenant("par-inact");
        String sid = student(t, "نوح");
        var d = api.delete("/api/v1/institutions/" + t.iid() + "/students/" + sid, t.admin().accessToken());
        assertThat(d.statusCode()).as(d.body()).isEqualTo(204);

        var r = api.post(parents(t, sid), t.admin().accessToken(),
            "{\"email\":\"" + unknownEmail("par-inact-p") + "\",\"relation\":\"FATHER\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(400);
        assertThat(api.json(r).get("detail").asText()).isEqualTo("Student is not active");
    }

    @Test
    void parentInvitationTokenNeverMakesAMember() throws Exception {
        Tenant t = tenant("par-tok");
        String sid = student(t, "إياد");
        TestUser parent = TestUsers.register(api, "par-tok-p");
        int before = mailer.allTo(parent.email()).size();
        add(t, sid, t.admin().accessToken(), parent.email(), "FATHER");
        String token = CapturingMailer.extractPathToken(awaitMail(parent.email(), before + 1).body());

        var accept = api.post("/api/v1/invitations/" + token + "/accept", parent.accessToken(), null);
        assertThat(accept.statusCode()).as(accept.body()).isEqualTo(200);
        assertThat(api.json(accept).get("kind").asText()).isEqualTo("PARENT");
        assertThat(list(t, sid).get("linked")).hasSize(1);
        assertThat(api.json(api.get("/api/v1/institutions", parent.accessToken()))).isEmpty();
        assertThat(memberships.findByInstitutionIdAndUserId(t.iid(), parent.id())).isEmpty();
    }
}
