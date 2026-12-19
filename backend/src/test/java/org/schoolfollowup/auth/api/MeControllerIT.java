package org.schoolfollowup.auth.api;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.auth.domain.AppUser;
import org.schoolfollowup.auth.infra.AppUserRepository;
import org.schoolfollowup.auth.infra.JwtService;
import org.schoolfollowup.common.domain.UuidV7;
import org.schoolfollowup.support.Api;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;

import java.time.Instant;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class MeControllerIT {

    @LocalServerPort
    int port;

    @Autowired
    AppUserRepository users;

    @Autowired
    JwtService jwt;

    @Test
    void meWithToken() throws Exception {
        var user = users.save(new AppUser("me-" + UuidV7.next() + "@example.com", "Ali", Instant.now()));
        var api = new Api(port);
        var response = api.get("/api/v1/me", jwt.issueAccessToken(user.getId()));
        assertThat(response.statusCode()).isEqualTo(200);
        var json = api.json(response);
        assertThat(json.get("id").asText()).isEqualTo(user.getId().toString());
        assertThat(json.get("email").asText()).isEqualTo(user.getEmail());
        assertThat(json.get("displayName").asText()).isEqualTo("Ali");
        assertThat(json.get("emailVerified").asBoolean()).isFalse();
        assertThat(json.get("platformAdmin").asBoolean()).isFalse();
    }

    @Test
    void meWithoutToken() throws Exception {
        var response = new Api(port).get("/api/v1/me", null);
        assertThat(response.statusCode()).isEqualTo(401);
        assertThat(response.headers().firstValue("Content-Type").orElse("")).contains("application/problem+json");
    }

    @Test
    void meWithGarbageToken() throws Exception {
        var response = new Api(port).get("/api/v1/me", "not-a-jwt");
        assertThat(response.statusCode()).isEqualTo(401);
        assertThat(response.headers().firstValue("Content-Type").orElse("")).contains("application/problem+json");
    }

    @Test
    void filterLevel403IsProblemJson() throws Exception {
        var response = new Api(port).get("/test-errors/forbidden", jwt.issueAccessToken(UuidV7.next()));
        assertThat(response.statusCode()).isEqualTo(403);
        assertThat(response.headers().firstValue("Content-Type").orElse("")).contains("application/problem+json");
        assertThat(new Api(port).json(response).get("status").asInt()).isEqualTo(403);
    }

    @Test
    void unauthenticatedAdvertisesBearer() throws Exception {
        var response = new Api(port).get("/api/v1/me", null);
        assertThat(response.headers().firstValue("WWW-Authenticate").orElse("")).startsWith("Bearer");
    }

    @Test
    void quranStillPublic() throws Exception {
        assertThat(new Api(port).get("/api/v1/quran/WARSH/structure", null).statusCode()).isEqualTo(200);
    }
}
