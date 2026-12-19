package org.schoolfollowup.common.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import org.junit.jupiter.api.Test;
import java.util.UUID;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.auth.infra.JwtService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class ApiExceptionHandlerIT {

    @LocalServerPort
    int port;

    @Autowired
    JwtService jwt;

    /** Probe endpoints are not public, so requests carry a valid token. */
    private HttpResponse<String> get(String path) throws Exception {
        var request = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
            .header("Authorization", "Bearer " + jwt.issueAccessToken(UUID.randomUUID()))
            .GET().build();
        return HttpClient.newHttpClient().send(request, HttpResponse.BodyHandlers.ofString());
    }

    private static String contentType(HttpResponse<String> r) {
        return r.headers().firstValue("Content-Type").orElse("");
    }

    @Test
    void badRequestExceptionIs400WithMessage() throws Exception {
        var response = get("/test-errors/bad-request");
        assertThat(response.statusCode()).isEqualTo(400);
        assertThat(contentType(response)).contains("application/problem+json");
        assertThat(response.body()).contains("name is required");
    }

    @Test
    void conflictExceptionIs409WithMessage() throws Exception {
        var response = get("/test-errors/conflict");
        assertThat(response.statusCode()).isEqualTo(409);
        assertThat(contentType(response)).contains("application/problem+json");
        assertThat(response.body()).contains("already exists");
    }

    @Test
    void illegalArgumentIs500WithoutLeakingMessage() throws Exception {
        var response = get("/test-errors/illegal-argument");
        assertThat(response.statusCode()).isEqualTo(500);
        assertThat(contentType(response)).contains("application/problem+json");
        assertThat(response.body()).contains("Unexpected server error").doesNotContain("secret internal detail");
    }

    @Test
    void frameworkNotFoundIsProblemJson() throws Exception {
        var response = get("/api/v1/quran/");
        assertThat(response.statusCode()).isEqualTo(404);
        assertThat(contentType(response)).contains("application/problem+json");
    }
}
