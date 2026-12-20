package org.schoolfollowup.parents.domain;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.auth.domain.GoogleIdentity;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.CapturingMailer;
import org.schoolfollowup.support.FakeGoogleTokenVerifier;
import org.schoolfollowup.support.TestParents;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

/** Pending PARENT invitations turn into links once the invited email is verified. */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class ClaimIT {

    private static final Duration WAIT = Duration.ofSeconds(10);

    @LocalServerPort
    int port;

    @Autowired
    CapturingMailer mailer;

    @Autowired
    FakeGoogleTokenVerifier google;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    ParentLinkService service;

    @Autowired
    PlatformTransactionManager txManager;

    private Api api;

    private record Tenant(TestUser admin, UUID iid) {}

    private Tenant tenant(String prefix) throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, prefix);
        return new Tenant(admin, TestTenants.institution(api, admin));
    }

    private UUID student(Tenant t, String firstName) throws Exception {
        return TestParents.student(api, t.admin(), t.iid(), firstName);
    }

    private void invite(Tenant t, UUID sid, String email, String relation) throws Exception {
        assertThat(TestParents.add(api, t.admin().accessToken(), t.iid(), sid, email, relation)).isEqualTo("INVITED");
    }

    /** The user's links as student ID to relation. */
    private Map<UUID, String> links(UUID userId) {
        return jdbc.queryForList("select student_id, relation from parent_student where parent_user_id = ?", userId)
            .stream().collect(Collectors.toMap(r -> (UUID) r.get("student_id"), r -> (String) r.get("relation")));
    }

    private int pending(String email) {
        return jdbc.queryForObject("select count(*) from invitation where email = ? and intended = 'PARENT'"
            + " and accepted_at is null and revoked_at is null", Integer.class, email);
    }

    private int accepted(String email) {
        return jdbc.queryForObject("select count(*) from invitation where email = ? and intended = 'PARENT'"
            + " and accepted_at is not null", Integer.class, email);
    }

    private void verify(TestUser user) throws Exception {
        mailer.awaitTo(user.email(), WAIT).orElseThrow();
        String body = mailer.allTo(user.email()).stream().map(CapturingMailer.Mail::body)
            .filter(b -> b.contains("/verify-email?token=")).findFirst().orElseThrow();
        var r = api.post("/api/v1/auth/email/verify", user.accessToken(),
            "{\"token\":\"" + CapturingMailer.extractToken(body) + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(204);
    }

    private UUID googleSignIn(String email) throws Exception {
        return googleSignIn(email, "sub-" + UUID.randomUUID());
    }

    private UUID googleSignIn(String email, String sub) throws Exception {
        google.register("tok-" + sub, new GoogleIdentity(sub, email, true, "Parent"));
        var r = api.post("/api/v1/auth/google", null, "{\"idToken\":\"tok-" + sub + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        var me = api.json(api.get("/api/v1/me", api.json(r).get("accessToken").asText()));
        return UUID.fromString(me.get("id").asText());
    }

    @Test
    void verifyEmailClaimsPending() throws Exception {
        Tenant t = tenant("claim-ver");
        UUID first = student(t, "يوسف");
        UUID second = student(t, "مريم");
        TestUser parent = TestUsers.register(api, "claim-ver-p");
        invite(t, first, parent.email(), "FATHER");
        invite(t, second, parent.email(), "GUARDIAN");
        assertThat(links(parent.id())).as("unverified: no link yet").isEmpty();

        verify(parent);

        assertThat(links(parent.id())).isEqualTo(Map.of(first, "FATHER", second, "GUARDIAN"));
        assertThat(pending(parent.email())).isZero();
        assertThat(accepted(parent.email())).isEqualTo(1);
    }

    @Test
    void googleSignInClaimsPending() throws Exception {
        // Someone registered the parent's email first; their account is unverified, so nothing was linked.
        Tenant a = tenant("claim-g-a");
        UUID sa = student(a, "خالد");
        TestUser squatter = TestUsers.register(api, "claim-g-p");
        invite(a, sa, squatter.email(), "FATHER");
        // A second institution invites the same email, and a concurrent invite left two pending invitations there.
        Tenant b = tenant("claim-g-b");
        UUID sb1 = student(b, "زينب");
        UUID sb2 = student(b, "أنس");
        invite(b, sb1, squatter.email(), "MOTHER");
        UUID duplicate = UUID.randomUUID();
        jdbc.update("insert into invitation (id, institution_id, email, intended, token_hash, expires_at, created_by,"
            + " created_at) values (?, ?, ?, 'PARENT', ?, now() + interval '7 days', ?, now())",
            duplicate, b.iid(), squatter.email(), "hash-" + duplicate, b.admin().id());
        jdbc.update("insert into invitation_student (invitation_id, student_id, relation) values (?, ?, 'MOTHER')",
            duplicate, sb2);
        assertThat(links(squatter.id())).isEmpty();

        // The real owner signs in with Google: the squatter's password goes, and every pending invitation is claimed.
        UUID userId = googleSignIn(squatter.email());

        assertThat(userId).isEqualTo(squatter.id());
        assertThat(links(userId)).isEqualTo(Map.of(sa, "FATHER", sb1, "MOTHER", sb2, "MOTHER"));
        assertThat(pending(squatter.email())).isZero();
        assertThat(accepted(squatter.email())).isEqualTo(3);
        var login = api.post("/api/v1/auth/login", null,
            "{\"email\":\"" + squatter.email() + "\",\"password\":\"password123\"}");
        assertThat(login.statusCode()).as("the squatter's password is gone").isEqualTo(401);
    }

    @Test
    void expiredOrRevokedInvitationNotClaimed() throws Exception {
        Tenant expiredT = tenant("claim-exp");
        UUID expiredSid = student(expiredT, "عمر");
        Tenant revokedT = tenant("claim-rev");
        UUID revokedSid = student(revokedT, "سعد");
        TestUser parent = TestUsers.register(api, "claim-exp-p");
        invite(expiredT, expiredSid, parent.email(), "FATHER");
        invite(revokedT, revokedSid, parent.email(), "FATHER");
        jdbc.update("update invitation set expires_at = now() - interval '1 minute' where institution_id = ?",
            expiredT.iid());
        UUID revokedId = jdbc.queryForObject("select id from invitation where institution_id = ?", UUID.class,
            revokedT.iid());
        var r = api.delete("/api/v1/institutions/" + revokedT.iid() + "/students/" + revokedSid
            + "/parent-invitations/" + revokedId, revokedT.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(204);

        verify(parent);

        assertThat(links(parent.id())).isEmpty();
        assertThat(accepted(parent.email())).isZero();
    }

    @Test
    void claimIsIdempotent() throws Exception {
        Tenant t = tenant("claim-idem");
        UUID sid = student(t, "حمزة");
        String email = TestParents.unknownEmail("claim-idem-p");
        invite(t, sid, email, "MOTHER");

        String sub = "sub-" + UUID.randomUUID();
        UUID userId = googleSignIn(email, sub);
        assertThat(links(userId)).isEqualTo(Map.of(sid, "MOTHER"));

        // Signing in again and claiming directly change nothing and do not fail.
        assertThat(googleSignIn(email, sub)).isEqualTo(userId);
        service.claimPending(userId, email);
        service.claimPending(userId, email.toUpperCase());

        assertThat(links(userId)).isEqualTo(Map.of(sid, "MOTHER"));
        assertThat(accepted(email)).isEqualTo(1);
        assertThat(pending(email)).isZero();
    }

    @Test
    void claimRacingAConcurrentLinkInsertDoesNotFail() throws Exception {
        Tenant t = tenant("claim-race");
        UUID sid = student(t, "بلال");
        TestUser parent = TestUsers.register(api, "claim-race-p");
        invite(t, sid, parent.email(), "MOTHER");

        // Another transaction inserts the same link and holds it uncommitted: the claim does not see it yet, and its
        // own insert waits on the primary key until that transaction commits.
        CountDownLatch inserted = new CountDownLatch(1);
        CountDownLatch release = new CountDownLatch(1);
        CompletableFuture<Void> other = CompletableFuture.runAsync(() -> new TransactionTemplate(txManager)
            .executeWithoutResult(status -> {
                jdbc.update("insert into parent_student (parent_user_id, student_id, institution_id, relation,"
                    + " created_by, created_at) values (?, ?, ?, 'FATHER', ?, now())", parent.id(), sid, t.iid(),
                    t.admin().id());
                inserted.countDown();
                try {
                    release.await(10, TimeUnit.SECONDS);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }));
        assertThat(inserted.await(10, TimeUnit.SECONDS)).isTrue();

        CompletableFuture<Void> claim = CompletableFuture.runAsync(() -> service.claimPending(parent.id(),
            parent.email()));
        awaitLockWait();
        release.countDown();
        other.get(10, TimeUnit.SECONDS);

        claim.get(10, TimeUnit.SECONDS); // a duplicate-key failure would surface here
        assertThat(links(parent.id())).as("the invitation's relation wins").isEqualTo(Map.of(sid, "MOTHER"));
        assertThat(accepted(parent.email())).isEqualTo(1);
    }

    /** Waits until some backend is blocked on a lock (the claim's insert), at most 10 s. */
    private void awaitLockWait() throws InterruptedException {
        long deadline = System.nanoTime() + TimeUnit.SECONDS.toNanos(10);
        while (System.nanoTime() < deadline) {
            Integer waiting = jdbc.queryForObject(
                "select count(*) from pg_stat_activity where wait_event_type = 'Lock'", Integer.class);
            if (waiting != null && waiting > 0) {
                return;
            }
            Thread.sleep(20);
        }
        throw new AssertionError("the claim never waited on the concurrent insert");
    }
}
