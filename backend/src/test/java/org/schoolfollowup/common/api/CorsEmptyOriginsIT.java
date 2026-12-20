package org.schoolfollowup.common.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;

/** Production default (same origin): an empty allow-list starts fine and allows no cross-origin caller. */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT, properties = "app.cors.allowed-origins=")
@Import(TestcontainersConfiguration.class)
class CorsEmptyOriginsIT {

    @LocalServerPort
    int port;

    @Test
    void preflightGetsNoAllowOrigin() throws Exception {
        var request = HttpRequest.newBuilder(URI.create("http://localhost:" + port + "/api/v1/institutions"))
            .method("OPTIONS", HttpRequest.BodyPublishers.noBody())
            .header("Origin", "https://evil.example.com")
            .header("Access-Control-Request-Method", "PUT")
            .build();
        var r = HttpClient.newHttpClient().send(request, HttpResponse.BodyHandlers.ofString());
        assertThat(r.headers().firstValue("Access-Control-Allow-Origin")).isEmpty();
        assertThat(r.statusCode()).isEqualTo(403);
    }
}
