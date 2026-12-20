package org.schoolfollowup.auth.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.auth.domain.TokenHasher;
import org.schoolfollowup.auth.infra.RefreshTokenRepository;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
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
class AuthFlowIT {

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    RefreshTokenRepository refreshTokens;

    @Autowired
    TransactionTemplate tx;

    private static String registerBody(String email, String password, String name) {
        return "{\"email\":\"" + email + "\",\"password\":\"" + password + "\",\"displayName\":\"" + name + "\"}";
    }

    private static String refreshBody(String token) {
        return "{\"refreshToken\":\"" + token + "\"}";
    }

    private static String unique(String prefix) {
        return prefix + "-" + UUID.randomUUID() + "@Example.com";
    }

    @Test
    void registerThenMe() throws Exception {
        var api = new Api(port);
        String email = unique("Reg");
        var response = api.post("/api/v1/auth/register", null, registerBody(email, "password123", "Ali"));
        assertThat(response.statusCode()).isEqualTo(201);
        var tokens = api.json(response);
        assertThat(tokens.get("expiresIn").asLong()).isEqualTo(900);
        assertThat(tokens.get("refreshToken").asText()).isNotBlank();

        var me = api.json(api.get("/api/v1/me", tokens.get("accessToken").asText()));
        assertThat(me.get("email").asText()).isEqualTo(email.toLowerCase());
        assertThat(me.get("emailVerified").asBoolean()).isFalse();
    }

    @Test
    void emailNormalized() throws Exception {
        var api = new Api(port);
        String core = "ali.x-" + UUID.randomUUID() + "@mail.com";
        var reg = api.post("/api/v1/auth/register", null,
            registerBody("  " + core.replace("ali.x", "Ali.X").replace("mail.com", "Mail.COM") + " ", "password123", "Ali"));
        assertThat(reg.statusCode()).isEqualTo(201);
        var login = api.post("/api/v1/auth/login", null, "{\"email\":\"" + core + "\",\"password\":\"password123\"}");
        assertThat(login.statusCode()).isEqualTo(200);
    }

    @Test
    void duplicateEmailIsConflict() throws Exception {
        var api = new Api(port);
        String email = "dup-" + UUID.randomUUID() + "@mail.com";
        assertThat(api.post("/api/v1/auth/register", null, registerBody(email, "password123", "A")).statusCode())
            .isEqualTo(201);
        var again = api.post("/api/v1/auth/register", null, registerBody(email.toUpperCase(), "password123", "A"));
        assertThat(again.statusCode()).isEqualTo(409);
    }

    @Test
    void invalidRegistration() throws Exception {
        var api = new Api(port);
        String email = "inv-" + UUID.randomUUID() + "@mail.com";
        assertThat(api.post("/api/v1/auth/register", null, registerBody(email, "1234567", "A")).statusCode())
            .isEqualTo(400);
        assertThat(api.post("/api/v1/auth/register", null, registerBody(email, "password123", "  ")).statusCode())
            .isEqualTo(400);
        assertThat(api.post("/api/v1/auth/register", null, registerBody("no-at-sign", "password123", "A")).statusCode())
            .isEqualTo(400);
    }

    @Test
    void wrongPasswordAndUnknownEmail() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "login");
        var wrong = api.post("/api/v1/auth/login", null,
            "{\"email\":\"" + user.email() + "\",\"password\":\"wrong-password\"}");
        var unknown = api.post("/api/v1/auth/login", null,
            "{\"email\":\"nobody-" + UUID.randomUUID() + "@example.com\",\"password\":\"password123\"}");
        assertThat(wrong.statusCode()).isEqualTo(401);
        assertThat(unknown.statusCode()).isEqualTo(401);
        String detail = api.json(wrong).get("detail").asText();
        assertThat(detail).isEqualTo("Invalid email or password");
        assertThat(api.json(unknown).get("detail").asText()).isEqualTo(detail);
    }

    @Test
    void refreshRotates() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "rot");
        var first = api.post("/api/v1/auth/refresh", null, refreshBody(user.refreshToken()));
        assertThat(first.statusCode()).isEqualTo(200);
        String r2 = api.json(first).get("refreshToken").asText();
        assertThat(r2).isNotEqualTo(user.refreshToken());
        assertThat(api.post("/api/v1/auth/refresh", null, refreshBody(r2)).statusCode()).isEqualTo(200);
    }

    @Test
    void refreshReuseRevokesAll() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "reuse");
        String r2 = api.json(api.post("/api/v1/auth/refresh", null, refreshBody(user.refreshToken())))
            .get("refreshToken").asText();
        // Past the 60 s grace window (RefreshGraceIT covers replays inside it).
        jdbc.update("update refresh_token set replaced_at = replaced_at - interval '61 seconds'"
            + " where user_id = ? and replaced_at is not null", user.id());
        assertThat(api.post("/api/v1/auth/refresh", null, refreshBody(user.refreshToken())).statusCode())
            .isEqualTo(401);
        assertThat(api.post("/api/v1/auth/refresh", null, refreshBody(r2)).statusCode()).isEqualTo(401);
    }

    @Test
    void sameRefreshTokenCanBeConsumedOnlyOnce() throws Exception {
        var user = TestUsers.register(new Api(port), "consume");
        String hash = TokenHasher.hash(user.refreshToken());
        assertThat((int) tx.execute(st -> refreshTokens.consume(hash, Instant.now()))).isEqualTo(1);
        assertThat((int) tx.execute(st -> refreshTokens.consume(hash, Instant.now()))).isEqualTo(0);
    }

    @Test
    void expiredRefreshRejected() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "exp");
        jdbc.update("update refresh_token set expires_at = now() - interval '1 day' where user_id = ?", user.id());
        assertThat(api.post("/api/v1/auth/refresh", null, refreshBody(user.refreshToken())).statusCode())
            .isEqualTo(401);
    }

    @Test
    void logoutRevokes() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "out");
        assertThat(api.post("/api/v1/auth/logout", null, refreshBody(user.refreshToken())).statusCode())
            .isEqualTo(204);
        assertThat(api.post("/api/v1/auth/refresh", null, refreshBody(user.refreshToken())).statusCode())
            .isEqualTo(401);
    }

    @Test
    void logoutUnknownTokenIs204() throws Exception {
        assertThat(new Api(port).post("/api/v1/auth/logout", null, refreshBody("does-not-exist")).statusCode())
            .isEqualTo(204);
    }

    @Test
    void meForDeletedUserIs401() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "gone");
        jdbc.update("delete from app_user where id = ?", user.id());
        assertThat(api.get("/api/v1/me", user.accessToken()).statusCode()).isEqualTo(401);
    }
}
