package org.schoolfollowup.auth.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.http.HttpResponse;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;

/**
 * A refresh token rotated at most 60 s ago may be replayed (lost response on a phone, duplicated web tab): that issues
 * a fresh pair and revokes nothing. Later reuse keeps the M2 rule and revokes every session of the user.
 */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class RefreshGraceIT {

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    private Api api() {
        return new Api(port);
    }

    private HttpResponse<String> refresh(String token) throws Exception {
        return api().post("/api/v1/auth/refresh", null, "{\"refreshToken\":\"" + token + "\"}");
    }

    private String rotate(String token) throws Exception {
        var response = refresh(token);
        assertThat(response.statusCode()).isEqualTo(200);
        return api().json(response).get("refreshToken").asText();
    }

    private UUID meId(HttpResponse<String> tokens) throws Exception {
        String access = api().json(tokens).get("accessToken").asText();
        return UUID.fromString(api().json(api().get("/api/v1/me", access)).get("id").asText());
    }

    /** Moves every rotation of the user further into the past than the grace window. */
    private void ageRotations(UUID userId, int seconds) {
        jdbc.update("""
            update refresh_token set replaced_at = replaced_at - make_interval(secs => ?),
                revoked_at = revoked_at - make_interval(secs => ?)
            where user_id = ? and replaced_at is not null
            """, seconds, seconds, userId);
    }

    @Test
    void replayWithin60sIssuesTokensWithoutRevoking() throws Exception {
        TestUser user = TestUsers.register(api(), "grace");
        String successor = rotate(user.refreshToken());

        var replay = refresh(user.refreshToken());
        assertThat(replay.statusCode()).isEqualTo(200);
        String fresh = api().json(replay).get("refreshToken").asText();
        assertThat(fresh).isNotEqualTo(successor).isNotEqualTo(user.refreshToken());
        assertThat(meId(replay)).isEqualTo(user.id());

        // Nothing was revoked: the successor from the first rotation and the fresh token both keep working.
        assertThat(refresh(successor).statusCode()).isEqualTo(200);
        assertThat(refresh(fresh).statusCode()).isEqualTo(200);
    }

    @Test
    void replayAfter60sRevokesAll() throws Exception {
        TestUser user = TestUsers.register(api(), "late");
        String successor = rotate(user.refreshToken());
        ageRotations(user.id(), 61);

        assertThat(refresh(user.refreshToken()).statusCode()).isEqualTo(401);
        assertThat(refresh(successor).statusCode()).isEqualTo(401);
    }

    @Test
    void replayJustInsideWindowStillWorks() throws Exception {
        TestUser user = TestUsers.register(api(), "edge");
        String successor = rotate(user.refreshToken());
        ageRotations(user.id(), 50);

        assertThat(refresh(user.refreshToken()).statusCode()).isEqualTo(200);
        assertThat(refresh(successor).statusCode()).isEqualTo(200);
    }

    @Test
    void graceDoesNotWorkForAnotherUser() throws Exception {
        TestUser alice = TestUsers.register(api(), "alice");
        TestUser bob = TestUsers.register(api(), "bob");
        rotate(alice.refreshToken());
        String bobSuccessor = rotate(bob.refreshToken());

        // The replay is answered for the token's owner only, and leaves the other user's sessions alone.
        var replay = refresh(alice.refreshToken());
        assertThat(replay.statusCode()).isEqualTo(200);
        assertThat(meId(replay)).isEqualTo(alice.id()).isNotEqualTo(bob.id());
        assertThat(refresh(bobSuccessor).statusCode()).isEqualTo(200);

        // Bob's token aged out of the window: his family is revoked, Alice's is not.
        TestUser carol = TestUsers.register(api(), "carol");
        String carolSuccessor = rotate(carol.refreshToken());
        ageRotations(bob.id(), 61);
        assertThat(refresh(bob.refreshToken()).statusCode()).isEqualTo(401);
        assertThat(refresh(carolSuccessor).statusCode()).isEqualTo(200);
    }

    @Test
    void replayAfterTheSuccessorLoggedOutIsRejected() throws Exception {
        TestUser user = TestUsers.register(api(), "loggedout");
        String successor = rotate(user.refreshToken());
        assertThat(api().post("/api/v1/auth/logout", null, "{\"refreshToken\":\"" + successor + "\"}").statusCode())
            .isEqualTo(204);

        assertThat(refresh(user.refreshToken()).statusCode()).isEqualTo(401);
    }

    @Test
    void replayAfterPasswordResetIsRejected() throws Exception {
        TestUser user = TestUsers.register(api(), "reset");
        rotate(user.refreshToken());
        jdbc.update("update refresh_token set revoked_at = now() where user_id = ? and revoked_at is null", user.id());

        assertThat(refresh(user.refreshToken()).statusCode()).isEqualTo(401);
    }

    @Test
    void parallelRefreshFromDuplicatedTabBothSucceed() throws Exception {
        TestUser user = TestUsers.register(api(), "tabs");
        var otherDevice = api().post("/api/v1/auth/login", null,
            "{\"email\":\"" + user.email() + "\",\"password\":\"password123\"}");
        String otherRefresh = api().json(otherDevice).get("refreshToken").asText();

        int tabs = 2;
        ExecutorService pool = Executors.newFixedThreadPool(tabs);
        try {
            CountDownLatch start = new CountDownLatch(1);
            List<Future<HttpResponse<String>>> results = new ArrayList<>();
            for (int i = 0; i < tabs; i++) {
                Callable<HttpResponse<String>> call = () -> {
                    start.await();
                    return refresh(user.refreshToken());
                };
                results.add(pool.submit(call));
            }
            start.countDown();
            List<String> issued = new ArrayList<>();
            for (var result : results) {
                var response = result.get();
                assertThat(response.statusCode()).isEqualTo(200);
                issued.add(api().json(response).get("refreshToken").asText());
            }
            assertThat(issued).doesNotHaveDuplicates();
            for (String token : issued) {
                assertThat(refresh(token).statusCode()).isEqualTo(200);
            }
        } finally {
            pool.shutdownNow();
        }
        assertThat(refresh(otherRefresh).statusCode()).isEqualTo(200);
    }
}
