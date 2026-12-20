package org.schoolfollowup.common.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.UUID;
import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/**
 * The production limits (the shared test config raises them so other ITs never hit them). Each test uses its own
 * client IPs through X-Forwarded-For, which Caddy overwrites in production, so the tests do not share buckets.
 */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT, properties = {
    "app.rate-limit.enabled=true",
    "app.rate-limit.limits.register.capacity=5",
    "app.rate-limit.limits.register.period=1h",
    "app.rate-limit.limits.forgot-ip.capacity=5",
    "app.rate-limit.limits.forgot-ip.period=1h",
    "app.rate-limit.limits.forgot-email.capacity=3",
    "app.rate-limit.limits.forgot-email.period=1h",
    "app.rate-limit.limits.verify-request.capacity=5",
    "app.rate-limit.limits.verify-request.period=1h",
    "app.rate-limit.limits.invitations.capacity=30",
    "app.rate-limit.limits.invitations.period=1h",
    "app.rate-limit.limits.login.capacity=10",
    "app.rate-limit.limits.login.period=1m",
})
@Import(TestcontainersConfiguration.class)
class RateLimitIT {

    private static final JsonMapper JSON = new JsonMapper();
    private final HttpClient client = HttpClient.newHttpClient();

    @LocalServerPort
    int port;

    @Test
    void registerSixthIn429WithRetryAfter() throws Exception {
        String ip = randomIp();
        for (int i = 0; i < 5; i++) {
            assertThat(register(ip, uniqueEmail()).statusCode()).isEqualTo(201);
        }
        var sixth = register(ip, uniqueEmail());
        assertThat(sixth.statusCode()).isEqualTo(429);
        assertTooManyRequests(sixth, 3600);
        // A percent-encoded spelling of the same path is still the same endpoint and the same bucket.
        assertThat(post(ip, "/api/v1/auth/regist%65r", null,
            "{\"email\":\"" + uniqueEmail() + "\",\"password\":\"password123\",\"displayName\":\"Rate\"}")
            .statusCode()).isNotEqualTo(201);
    }

    @Test
    void forgotLimitedPerEmail() throws Exception {
        String email = uniqueEmail();
        // A different IP each time: only the per-email bucket can stop the fourth one.
        for (int i = 0; i < 3; i++) {
            assertThat(forgot(randomIp(), email).statusCode()).isEqualTo(202);
        }
        var fourth = forgot(randomIp(), email.toUpperCase());
        assertThat(fourth.statusCode()).isEqualTo(429);
        assertTooManyRequests(fourth, 3600);
        assertThat(forgot(randomIp(), uniqueEmail()).statusCode()).isEqualTo(202);
    }

    @Test
    void forgotLimitedPerIp() throws Exception {
        String ip = randomIp();
        for (int i = 0; i < 5; i++) {
            assertThat(forgot(ip, uniqueEmail()).statusCode()).isEqualTo(202);
        }
        assertThat(forgot(ip, uniqueEmail()).statusCode()).isEqualTo(429);
    }

    @Test
    void loginLimitedPerIp() throws Exception {
        String ip = randomIp();
        String body = "{\"email\":\"" + uniqueEmail() + "\",\"password\":\"wrong-password\"}";
        for (int i = 0; i < 10; i++) {
            assertThat(post(ip, "/api/v1/auth/login", null, body).statusCode()).isEqualTo(401);
        }
        var eleventh = post(ip, "/api/v1/auth/login", null, body);
        assertThat(eleventh.statusCode()).isEqualTo(429);
        assertTooManyRequests(eleventh, 60);
    }

    @Test
    void limitsArePerIp() throws Exception {
        String first = randomIp();
        for (int i = 0; i < 5; i++) {
            assertThat(register(first, uniqueEmail()).statusCode()).isEqualTo(201);
        }
        assertThat(register(first, uniqueEmail()).statusCode()).isEqualTo(429);
        // Only the first X-Forwarded-For value (the client, as written by Caddy) is the key.
        assertThat(register(first + ", 10.0.0.1", uniqueEmail()).statusCode()).isEqualTo(429);
        assertThat(register(randomIp() + ", " + first, uniqueEmail()).statusCode()).isEqualTo(201);
    }

    @Test
    void ipv6ClientsAreLimitedPerSlash64() throws Exception {
        var r = ThreadLocalRandom.current();
        String prefix = "2001:db8:" + Integer.toHexString(r.nextInt(0x10000)) + ":" + Integer.toHexString(r.nextInt(0x10000));
        // A new interface id each time: rotating addresses inside one /64 does not give a fresh bucket.
        for (int i = 0; i < 5; i++) {
            assertThat(forgot(prefix + ":" + Integer.toHexString(i + 1) + "::1", uniqueEmail()).statusCode())
                .isEqualTo(202);
        }
        assertThat(forgot(prefix + ":abcd:ef01:2345:6789", uniqueEmail()).statusCode()).isEqualTo(429);
    }

    @Test
    void verifyRequestLimitedPerUser() throws Exception {
        TestUser user = registerUser();
        for (int i = 0; i < 5; i++) {
            // Another IP each time: the bucket follows the user, not the address.
            assertThat(post(randomIp(), "/api/v1/auth/email/verify/request", user.accessToken(), null).statusCode())
                .isEqualTo(202);
        }
        var sixth = post(randomIp(), "/api/v1/auth/email/verify/request", user.accessToken(), null);
        assertThat(sixth.statusCode()).isEqualTo(429);
        assertTooManyRequests(sixth, 3600);
        TestUser other = registerUser();
        assertThat(post(randomIp(), "/api/v1/auth/email/verify/request", other.accessToken(), null).statusCode())
            .isEqualTo(202);
    }

    @Test
    void invitationsLimitedPerUser() throws Exception {
        TestUser admin = registerUser();
        UUID iid = TestTenants.institution(new Api(port), admin);
        String path = "/api/v1/institutions/" + iid + "/invitations";
        for (int i = 0; i < 30; i++) {
            String body = "{\"email\":\"" + uniqueEmail() + "\",\"role\":\"TEACHER\"}";
            assertThat(post(randomIp(), path, admin.accessToken(), body).statusCode()).isEqualTo(201);
        }
        String body = "{\"email\":\"" + uniqueEmail() + "\",\"role\":\"TEACHER\"}";
        var over = post(randomIp(), path, admin.accessToken(), body);
        assertThat(over.statusCode()).isEqualTo(429);
        assertTooManyRequests(over, 3600);
        // Adding a parent sends an invitation too: the same per-user budget is spent.
        String parents = "/api/v1/institutions/" + iid + "/students/" + UUID.randomUUID() + "/parents";
        assertThat(post(randomIp(), parents, admin.accessToken(),
            "{\"email\":\"" + uniqueEmail() + "\",\"relation\":\"FATHER\"}").statusCode()).isEqualTo(429);
        // Reading is never limited.
        assertThat(get(path, admin.accessToken()).statusCode()).isEqualTo(200);
    }

    private void assertTooManyRequests(HttpResponse<String> response, long maxSeconds) {
        assertThat(response.headers().firstValue("Content-Type")).hasValueSatisfying(
            v -> assertThat(v).startsWith("application/problem+json"));
        long retryAfter = Long.parseLong(response.headers().firstValue("Retry-After").orElseThrow());
        assertThat(retryAfter).isBetween(1L, maxSeconds);
        JsonNode problem = JSON.readTree(response.body());
        assertThat(problem.get("status").asInt()).isEqualTo(429);
        assertThat(problem.get("title").asText()).isEqualTo("Too Many Requests");
        assertThat(problem.get("detail").asText()).isEqualTo("Too many requests");
    }

    private TestUser registerUser() throws Exception {
        String email = uniqueEmail();
        var response = register(randomIp(), email);
        assertThat(response.statusCode()).isEqualTo(201);
        JsonNode tokens = JSON.readTree(response.body());
        String access = tokens.get("accessToken").asText();
        JsonNode me = JSON.readTree(get("/api/v1/me", access).body());
        return new TestUser(UUID.fromString(me.get("id").asText()), email, access, tokens.get("refreshToken").asText());
    }

    private HttpResponse<String> register(String forwardedFor, String email) throws Exception {
        return post(forwardedFor, "/api/v1/auth/register", null,
            "{\"email\":\"" + email + "\",\"password\":\"password123\",\"displayName\":\"Rate\"}");
    }

    private HttpResponse<String> forgot(String forwardedFor, String email) throws Exception {
        return post(forwardedFor, "/api/v1/auth/password/forgot", null, "{\"email\":\"" + email + "\"}");
    }

    private HttpResponse<String> get(String path, String token) throws Exception {
        var builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path)).GET()
            .header("X-Forwarded-For", randomIp());
        if (token != null) {
            builder.header("Authorization", "Bearer " + token);
        }
        return client.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> post(String forwardedFor, String path, String token, String body) throws Exception {
        var builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
            .header("X-Forwarded-For", forwardedFor);
        if (token != null) {
            builder.header("Authorization", "Bearer " + token);
        }
        if (body != null) {
            builder.header("Content-Type", "application/json");
        }
        builder.POST(body == null ? HttpRequest.BodyPublishers.noBody() : HttpRequest.BodyPublishers.ofString(body));
        return client.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private static String uniqueEmail() {
        return "rate-" + UUID.randomUUID() + "@example.com";
    }

    private static String randomIp() {
        var r = ThreadLocalRandom.current();
        return "203." + r.nextInt(256) + "." + r.nextInt(256) + "." + (1 + r.nextInt(254));
    }
}
