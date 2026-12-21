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

/**
 * Production serves the web app and the API from one origin behind Caddy, with no CORS origins
 * allowed. A browser still sends {@code Origin} on its POSTs, so the app must see the public
 * scheme and host from Caddy's forwarded headers, or Spring's CORS filter rejects every sign-in
 * with 403. Real Tomcat (RANDOM_PORT), because the forwarded headers are applied by its valve.
 */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT, properties = "app.cors.allowed-origins=")
@Import(TestcontainersConfiguration.class)
class SameOriginBehindProxyIT {

    private static final String SITE = "https://hifz.verathic.com";
    private static final String BODY = "{\"email\":\"nobody@example.com\",\"password\":\"wrong-password\"}";

    @LocalServerPort
    int port;

    private HttpResponse<String> login(String origin, boolean forwarded) throws Exception {
        var request = HttpRequest.newBuilder(URI.create("http://localhost:" + port + "/api/v1/auth/login"))
                .header("Content-Type", "application/json")
                .header("Origin", origin);
        if (forwarded) {
            request.header("X-Forwarded-Proto", "https").header("X-Forwarded-Host", "hifz.verathic.com");
        }
        return HttpClient.newHttpClient()
                .send(request.POST(HttpRequest.BodyPublishers.ofString(BODY)).build(), HttpResponse.BodyHandlers.ofString());
    }

    @Test
    void sameSiteOriginBehindTheProxy_reachesTheEndpoint() throws Exception {
        var response = login(SITE, true);
        assertThat(response.statusCode()).as(response.body()).isEqualTo(401);
    }

    @Test
    void foreignOrigin_isStillRejected() throws Exception {
        assertThat(login("https://evil.example", true).statusCode()).isEqualTo(403);
    }
}
