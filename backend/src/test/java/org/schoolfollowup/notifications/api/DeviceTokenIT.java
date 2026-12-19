package org.schoolfollowup.notifications.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.sql.Timestamp;
import java.util.List;
import java.util.Map;
import java.util.UUID;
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

/** Push tokens: upserted by token (a shared device moves to whoever signs in last), removed only by their owner. */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class DeviceTokenIT {

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    private Api api() {
        return new Api(port);
    }

    private static String token() {
        return "fcm:" + UUID.randomUUID() + "/" + "x".repeat(150);
    }

    private int register(TestUser u, String platform, String token) throws Exception {
        String body = "{\"platform\":\"" + platform + "\",\"token\":\"" + token + "\"}";
        return api().put("/api/v1/me/device-tokens", u.accessToken(), body).statusCode();
    }

    /** The token travels in the body: a URL would put it in access logs. */
    private int remove(TestUser u, String token) throws Exception {
        return api().post("/api/v1/me/device-tokens/remove", u.accessToken(), "{\"token\":\"" + token + "\"}")
            .statusCode();
    }

    private List<Map<String, Object>> rows(String token) {
        return jdbc.queryForList("select user_id, platform, last_seen_at from device_token where token = ?", token);
    }

    @Test
    void registerUpserts() throws Exception {
        TestUser u = TestUsers.register(api(), "dt-upsert");
        String t = token();

        assertThat(register(u, "ANDROID", t)).isEqualTo(204);
        jdbc.update("update device_token set last_seen_at = last_seen_at - interval '10 days' where token = ?", t);
        Timestamp old = (Timestamp) rows(t).get(0).get("last_seen_at");
        assertThat(register(u, "WEB", t)).isEqualTo(204);

        List<Map<String, Object>> rows = rows(t);
        assertThat(rows).hasSize(1);
        assertThat(rows.get(0).get("user_id")).isEqualTo(u.id());
        assertThat(rows.get(0).get("platform")).isEqualTo("WEB");
        assertThat(((Timestamp) rows.get(0).get("last_seen_at"))).isAfter(old);

        String second = token();
        assertThat(register(u, "MACOS", second)).isEqualTo(204);
        assertThat(jdbc.queryForObject("select count(*) from device_token where user_id = ?", Integer.class, u.id()))
            .as("a user may have several devices").isEqualTo(2);
    }

    @Test
    void tokenMovesToNewUser() throws Exception {
        TestUser first = TestUsers.register(api(), "dt-move-a");
        TestUser second = TestUsers.register(api(), "dt-move-b");
        String t = token();

        assertThat(register(first, "ANDROID", t)).isEqualTo(204);
        assertThat(register(second, "ANDROID", t)).isEqualTo(204);

        List<Map<String, Object>> rows = rows(t);
        assertThat(rows).hasSize(1);
        assertThat(rows.get(0).get("user_id")).isEqualTo(second.id());
    }

    @Test
    void deleteOnlyOwn() throws Exception {
        TestUser owner = TestUsers.register(api(), "dt-del-a");
        TestUser stranger = TestUsers.register(api(), "dt-del-b");
        String t = token();
        assertThat(register(owner, "WEB", t)).isEqualTo(204);

        assertThat(remove(stranger, t)).isEqualTo(204);
        assertThat(rows(t)).as("someone else's token stays").hasSize(1);

        assertThat(remove(owner, t)).isEqualTo(204);
        assertThat(rows(t)).isEmpty();
        assertThat(remove(owner, t)).as("idempotent").isEqualTo(204);
        assertThat(api().post("/api/v1/me/device-tokens/remove", owner.accessToken(), "{}").statusCode())
            .as("token is required").isEqualTo(400);
        assertThat(remove(owner, "")).as("blank token").isEqualTo(400);
        assertThat(api().post("/api/v1/me/device-tokens/remove", null, "{\"token\":\"x\"}").statusCode())
            .isEqualTo(401);
        assertThat(api().delete("/api/v1/me/device-tokens?token=" + t, owner.accessToken()).statusCode())
            .as("the token is never taken from the URL").isIn(404, 405);
    }

    @Test
    void platformValidated() throws Exception {
        TestUser u = TestUsers.register(api(), "dt-valid");

        assertThat(register(u, "IOS", token())).isEqualTo(400);
        assertThat(api().put("/api/v1/me/device-tokens", u.accessToken(), "{\"token\":\"abc\"}").statusCode())
            .as("platform is required").isEqualTo(400);
        assertThat(register(u, "ANDROID", "")).as("blank token").isEqualTo(400);
        assertThat(register(u, "ANDROID", "x".repeat(2049))).as("token too long").isEqualTo(400);
        assertThat(register(u, "ANDROID", "x".repeat(2048))).isEqualTo(204);
        assertThat(jdbc.queryForObject("select count(*) from device_token where user_id = ?", Integer.class, u.id()))
            .isEqualTo(1);
    }
}
