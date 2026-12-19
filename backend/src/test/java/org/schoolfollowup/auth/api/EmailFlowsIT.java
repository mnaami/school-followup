package org.schoolfollowup.auth.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.CapturingMailer;
import org.schoolfollowup.support.TestUsers;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class EmailFlowsIT {

    @LocalServerPort
    int port;

    @Autowired
    CapturingMailer mailer;

    @Autowired
    JdbcTemplate jdbc;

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
        var mail = mailer.lastTo(user.email());
        assertThat(mail).isPresent();
        assertThat(mail.get().body()).contains("/verify-email?token=");
    }

    @Test
    void verifyEmail() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "verify");
        String token = CapturingMailer.extractToken(mailer.lastTo(user.email()).orElseThrow().body());

        assertThat(api.post("/api/v1/auth/email/verify", null, json("token", token)).statusCode()).isEqualTo(204);
        assertThat(api.json(api.get("/api/v1/me", user.accessToken())).get("emailVerified").asBoolean()).isTrue();
        assertThat(api.post("/api/v1/auth/email/verify", null, json("token", token)).statusCode()).isEqualTo(400);
    }

    @Test
    void verificationRequestRequiresAuthAndSkipsVerifiedUsers() throws Exception {
        var api = new Api(port);
        assertThat(api.post("/api/v1/auth/email/verify/request", null, null).statusCode()).isEqualTo(401);

        var user = TestUsers.register(api, "reverify");
        int before = mailer.allTo(user.email()).size();
        assertThat(api.post("/api/v1/auth/email/verify/request", user.accessToken(), null).statusCode()).isEqualTo(202);
        assertThat(mailer.allTo(user.email())).hasSize(before + 1);

        String token = CapturingMailer.extractToken(mailer.lastTo(user.email()).orElseThrow().body());
        api.post("/api/v1/auth/email/verify", null, json("token", token));
        assertThat(api.post("/api/v1/auth/email/verify/request", user.accessToken(), null).statusCode()).isEqualTo(202);
        assertThat(mailer.allTo(user.email())).hasSize(before + 1);
    }

    @Test
    void forgotUnknownEmailStill202() throws Exception {
        String email = "nobody-" + UUID.randomUUID() + "@example.com";
        var response = new Api(port).post("/api/v1/auth/password/forgot", null, json("email", email));
        assertThat(response.statusCode()).isEqualTo(202);
        assertThat(mailer.lastTo(email)).isEmpty();
    }

    @Test
    void resetPassword() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "reset");
        assertThat(api.post("/api/v1/auth/password/forgot", null, json("email", user.email())).statusCode()).isEqualTo(202);
        String token = CapturingMailer.extractToken(mailer.lastTo(user.email()).orElseThrow().body());
        assertThat(mailer.lastTo(user.email()).get().body()).contains("/reset-password?token=");

        assertThat(api.post("/api/v1/auth/password/reset", null, resetBody(token, "brandNewPass1")).statusCode()).isEqualTo(204);

        assertThat(api.post("/api/v1/auth/login", null, loginBody(user.email(), "password123")).statusCode()).isEqualTo(401);
        assertThat(api.post("/api/v1/auth/login", null, loginBody(user.email(), "brandNewPass1")).statusCode()).isEqualTo(200);
        assertThat(api.post("/api/v1/auth/refresh", null, json("refreshToken", user.refreshToken())).statusCode()).isEqualTo(401);
        // single use
        assertThat(api.post("/api/v1/auth/password/reset", null, resetBody(token, "anotherPass12")).statusCode()).isEqualTo(400);
    }

    @Test
    void expiredResetToken() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "expired");
        api.post("/api/v1/auth/password/forgot", null, json("email", user.email()));
        String token = CapturingMailer.extractToken(mailer.lastTo(user.email()).orElseThrow().body());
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
        String token = CapturingMailer.extractToken(mailer.lastTo(user.email()).orElseThrow().body());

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
