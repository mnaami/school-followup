package org.schoolfollowup.auth.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.auth.domain.TokenHasher;
import org.schoolfollowup.auth.domain.UserToken;
import org.schoolfollowup.auth.infra.UserTokenRepository;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.CapturingMailer;
import org.schoolfollowup.support.TestParents;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.support.TransactionTemplate;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class EmailFlowsIT {

    @LocalServerPort
    int port;

    @Autowired
    CapturingMailer mailer;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    UserTokenRepository tokens;

    @Autowired
    TransactionTemplate tx;

    private static final Duration WAIT = Duration.ofSeconds(5);

    /** The register mail is mail #1; the forgot-password mail is #2. */
    private String resetMailBody(String email) throws InterruptedException {
        var mails = mailer.awaitCount(email, 2, WAIT);
        assertThat(mails).hasSizeGreaterThanOrEqualTo(2);
        return mails.get(mails.size() - 1).body();
    }

    private static String json(String k1, String v1) {
        return "{\"" + k1 + "\":\"" + v1 + "\"}";
    }

    private static String resetBody(String token, String password) {
        return "{\"token\":\"" + token + "\",\"newPassword\":\"" + password + "\"}";
    }

    private static String loginBody(String email, String password) {
        return "{\"email\":\"" + email + "\",\"password\":\"" + password + "\"}";
    }

    @Test
    void registerSendsVerification() throws Exception {
        var user = TestUsers.register(new Api(port), "verif");
        var mail = mailer.awaitTo(user.email(), WAIT);
        assertThat(mail).isPresent();
        assertThat(mail.get().body()).contains("/verify-email?token=");
    }

    /** Every mail to an account, or to an invited address that has one, is in that account's language. */
    @Test
    void mailsUseTheRecipientsLanguage() throws Exception {
        var arabic = new Api(port);
        var admin = TestUsers.register(arabic, "lang-admin");
        assertThat(mailer.awaitTo(admin.email(), WAIT).orElseThrow().subject()).isEqualTo("تأكيد بريدك الإلكتروني");
        var user = TestUsers.register(new Api(port, "en"), "lang-en");
        assertThat(mailer.awaitTo(user.email(), WAIT).orElseThrow().subject()).isEqualTo("Confirm your email address");

        assertThat(arabic.post("/api/v1/auth/password/forgot", null, json("email", user.email())).statusCode())
            .isEqualTo(202);
        assertThat(mailer.awaitCount(user.email(), 2, WAIT).get(1).subject()).isEqualTo("Reset your password");

        UUID iid = TestTenants.institution(arabic, admin);
        String invitations = "/api/v1/institutions/" + iid + "/invitations";
        String unknown = TestParents.unknownEmail("lang-new");
        for (String email : new String[] {user.email(), unknown}) {
            assertThat(arabic.post(invitations, admin.accessToken(),
                "{\"email\":\"" + email + "\",\"role\":\"TEACHER\"}").statusCode()).isEqualTo(201);
        }
        assertThat(mailer.awaitCount(user.email(), 3, WAIT).get(2).subject()).startsWith("Invitation to join ");
        assertThat(mailer.awaitTo(unknown, WAIT).orElseThrow().subject()).startsWith("دعوة للانضمام إلى ");

        UUID child = TestParents.student(arabic, admin, iid, "Zaid");
        TestParents.add(arabic, admin.accessToken(), iid, child, user.email(), "FATHER");
        assertThat(mailer.awaitCount(user.email(), 4, WAIT).get(3).subject()).startsWith("Follow your children at ");
        jdbc.update("update app_user set email_verified = true where id = ?", user.id());
        TestParents.add(arabic, admin.accessToken(), iid, child, user.email(), "FATHER");
        assertThat(mailer.awaitCount(user.email(), 5, WAIT).get(4).subject()).startsWith("You were added as a parent");
    }

    @Test
    void accountEmailsDoNotCarryTheUserSuppliedName() throws Exception {
        var api = new Api(port);
        String email = "name-" + java.util.UUID.randomUUID() + "@example.com";
        var registered = api.post("/api/v1/auth/register", null,
            "{\"email\":\"" + email + "\",\"password\":\"password123\",\"displayName\":\"Click http://evil.example\"}");
        assertThat(registered.statusCode()).isEqualTo(201);
        assertThat(mailer.awaitTo(email, WAIT).orElseThrow().body()).doesNotContain("evil.example");

        assertThat(api.post("/api/v1/auth/password/forgot", null, json("email", email)).statusCode()).isEqualTo(202);
        assertThat(mailer.awaitCount(email, 2, WAIT)).hasSize(2);
        assertThat(mailer.lastTo(email).orElseThrow().body()).contains("/reset-password?token=")
            .doesNotContain("evil.example");
    }

    @Test
    void verifyEmail() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "verify");
        String token = CapturingMailer.extractToken(mailer.awaitTo(user.email(), WAIT).orElseThrow().body());

        assertThat(api.post("/api/v1/auth/email/verify", user.accessToken(), json("token", token)).statusCode()).isEqualTo(204);
        assertThat(api.json(api.get("/api/v1/me", user.accessToken())).get("emailVerified").asBoolean()).isTrue();
        assertThat(api.post("/api/v1/auth/email/verify", user.accessToken(), json("token", token)).statusCode()).isEqualTo(400);
    }

    @Test
    void verifyWithoutSignInIs401() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "verify-anon");
        String token = CapturingMailer.extractToken(mailer.awaitTo(user.email(), WAIT).orElseThrow().body());

        assertThat(api.post("/api/v1/auth/email/verify", null, json("token", token)).statusCode()).isEqualTo(401);
        assertThat(api.json(api.get("/api/v1/me", user.accessToken())).get("emailVerified").asBoolean()).isFalse();
    }

    @Test
    void verifyWithAnotherUsersTokenIs400AndLeavesTokenUsable() throws Exception {
        var api = new Api(port);
        var victim = TestUsers.register(api, "verify-victim");
        var attacker = TestUsers.register(api, "verify-attacker");
        String token = CapturingMailer.extractToken(mailer.awaitTo(victim.email(), WAIT).orElseThrow().body());

        var wrong = api.post("/api/v1/auth/email/verify", attacker.accessToken(), json("token", token));
        assertThat(wrong.statusCode()).isEqualTo(400);
        assertThat(api.json(wrong).get("detail").asText()).isEqualTo("Invalid or expired link");
        assertThat(api.json(api.get("/api/v1/me", victim.accessToken())).get("emailVerified").asBoolean()).isFalse();
        assertThat(api.json(api.get("/api/v1/me", attacker.accessToken())).get("emailVerified").asBoolean()).isFalse();

        assertThat(api.post("/api/v1/auth/email/verify", victim.accessToken(), json("token", token)).statusCode()).isEqualTo(204);
        assertThat(api.json(api.get("/api/v1/me", victim.accessToken())).get("emailVerified").asBoolean()).isTrue();
    }

    @Test
    void verificationRequestRequiresAuthAndSkipsVerifiedUsers() throws Exception {
        var api = new Api(port);
        assertThat(api.post("/api/v1/auth/email/verify/request", null, null).statusCode()).isEqualTo(401);

        var user = TestUsers.register(api, "reverify");
        int before = mailer.awaitCount(user.email(), 1, WAIT).size();
        assertThat(api.post("/api/v1/auth/email/verify/request", user.accessToken(), null).statusCode()).isEqualTo(202);
        assertThat(mailer.awaitCount(user.email(), before + 1, WAIT)).hasSize(before + 1);

        String token = CapturingMailer.extractToken(mailer.lastTo(user.email()).orElseThrow().body());
        api.post("/api/v1/auth/email/verify", user.accessToken(), json("token", token));
        assertThat(api.post("/api/v1/auth/email/verify/request", user.accessToken(), null).statusCode()).isEqualTo(202);
        Thread.sleep(500);
        assertThat(mailer.allTo(user.email())).hasSize(before + 1);
    }

    @Test
    void forgotUnknownEmailStill202() throws Exception {
        String email = "nobody-" + UUID.randomUUID() + "@example.com";
        var response = new Api(port).post("/api/v1/auth/password/forgot", null, json("email", email));
        assertThat(response.statusCode()).isEqualTo(202);
        Thread.sleep(500);
        assertThat(mailer.lastTo(email)).isEmpty();
    }

    @Test
    void resetPassword() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "reset");
        assertThat(api.post("/api/v1/auth/password/forgot", null, json("email", user.email())).statusCode()).isEqualTo(202);
        String token = CapturingMailer.extractToken(resetMailBody(user.email()));
        assertThat(resetMailBody(user.email())).contains("/reset-password?token=");

        assertThat(api.post("/api/v1/auth/password/reset", null, resetBody(token, "brandNewPass1")).statusCode()).isEqualTo(204);

        assertThat(api.post("/api/v1/auth/login", null, loginBody(user.email(), "password123")).statusCode()).isEqualTo(401);
        assertThat(api.post("/api/v1/auth/login", null, loginBody(user.email(), "brandNewPass1")).statusCode()).isEqualTo(200);
        assertThat(api.post("/api/v1/auth/refresh", null, json("refreshToken", user.refreshToken())).statusCode()).isEqualTo(401);
        // single use
        assertThat(api.post("/api/v1/auth/password/reset", null, resetBody(token, "anotherPass12")).statusCode()).isEqualTo(400);
    }

    @Test
    void sameTokenCannotBeConsumedTwice() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "twice");
        api.post("/api/v1/auth/password/forgot", null, json("email", user.email()));
        String token = CapturingMailer.extractToken(resetMailBody(user.email()));

        String hash = TokenHasher.hash(token);
        var purpose = UserToken.Purpose.RESET_PASSWORD;
        assertThat((int) tx.execute(st -> tokens.consume(hash, purpose, Instant.now()))).isEqualTo(1);
        assertThat((int) tx.execute(st -> tokens.consume(hash, purpose, Instant.now()))).isEqualTo(0);
    }

    @Test
    void expiredResetToken() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "expired");
        api.post("/api/v1/auth/password/forgot", null, json("email", user.email()));
        String token = CapturingMailer.extractToken(resetMailBody(user.email()));
        jdbc.update("update user_token set expires_at = now() - interval '1 minute' where user_id = ? and purpose = 'RESET_PASSWORD'",
            user.id());

        var response = api.post("/api/v1/auth/password/reset", null, resetBody(token, "brandNewPass1"));
        assertThat(response.statusCode()).isEqualTo(400);
        assertThat(api.json(response).get("detail").asText()).isEqualTo("Invalid or expired link");
    }

    @Test
    void resetRejectsWeakAndTooLongPasswords() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "weak");
        api.post("/api/v1/auth/password/forgot", null, json("email", user.email()));
        String token = CapturingMailer.extractToken(resetMailBody(user.email()));

        assertThat(api.post("/api/v1/auth/password/reset", null, resetBody(token, "short")).statusCode()).isEqualTo(400);
        assertThat(api.post("/api/v1/auth/password/reset", null, resetBody(token, "é".repeat(40))).statusCode()).isEqualTo(400);
        // token still usable after rejected attempts
        assertThat(api.post("/api/v1/auth/password/reset", null, resetBody(token, "brandNewPass1")).statusCode()).isEqualTo(204);
    }

    @Test
    void overLongLoginPasswordIsPlain401() throws Exception {
        var user = TestUsers.register(new Api(port), "longpw");
        var response = new Api(port).post("/api/v1/auth/login", null, loginBody(user.email(), "x".repeat(100)));
        assertThat(response.statusCode()).isEqualTo(401);
    }
}
