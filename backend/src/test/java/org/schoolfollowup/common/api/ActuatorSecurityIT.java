package org.schoolfollowup.common.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.util.Base64;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalManagementPort;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;

/**
 * The management port serves health/info publicly and Prometheus metrics behind basic auth; the metrics
 * credential must not open the application API, and the main port serves no metrics.
 */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT, properties = {
    "management.server.port=0",
    "management.endpoints.web.exposure.include=health,info,prometheus",
    // @SpringBootTest turns metric exporters off by default; this test needs the real Prometheus registry.
    "management.prometheus.metrics.export.enabled=true",
    "app.metrics.username=prometheus",
    "app.metrics.password=test-scrape-password"})
@Import(TestcontainersConfiguration.class)
class ActuatorSecurityIT {

    private static final String GOOD = basic("prometheus", "test-scrape-password");

    @LocalServerPort
    int port;

    @LocalManagementPort
    int managementPort;

    private static String basic(String user, String password) {
        return "Basic " + Base64.getEncoder().encodeToString((user + ":" + password).getBytes(StandardCharsets.UTF_8));
    }

    private HttpResponse<String> get(int onPort, String path, String authorization) throws Exception {
        var builder = HttpRequest.newBuilder(URI.create("http://localhost:" + onPort + path));
        if (authorization != null) {
            builder.header("Authorization", authorization);
        }
        return HttpClient.newHttpClient().send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    @Test
    void prometheusNeedsBasicAuth() throws Exception {
        assertThat(get(managementPort, "/actuator/prometheus", null).statusCode()).isEqualTo(401);
        assertThat(get(managementPort, "/actuator/prometheus", basic("prometheus", "wrong")).statusCode())
            .isEqualTo(401);
        assertThat(get(managementPort, "/actuator/prometheus", GOOD).statusCode()).isEqualTo(200);
    }

    @Test
    void healthIsPublic() throws Exception {
        var r = get(managementPort, "/actuator/health", null);
        assertThat(r.statusCode()).isEqualTo(200);
        assertThat(r.body()).contains("\"status\":\"UP\"");
    }

    /**
     * The deploy check compares {@code build.commit} with the image tag. Its value comes from GIT_COMMIT at build
     * time ("unknown" locally, the short sha in CI), so only its presence is asserted here; the value is checked
     * on the generated build-info.properties and by the deploy itself.
     */
    @Test
    void infoReportsTheCommit() throws Exception {
        var r = get(managementPort, "/actuator/info", null);
        assertThat(r.statusCode()).isEqualTo(200);
        assertThat(r.body()).containsPattern("\"build\":\\{[^}]*\"commit\":\"[^\"]+\"");
    }

    /** Prometheus adds the app label from its scrape target; one from the app would come out as exported_app. */
    @Test
    void metricsCarryNoAppTag() throws Exception {
        String body = get(managementPort, "/actuator/prometheus", GOOD).body();
        assertThat(body).contains("jvm_memory_used_bytes").doesNotContain("app=\"");
    }

    @Test
    void noPrometheusOnMainPort() throws Exception {
        assertThat(get(port, "/actuator/prometheus", GOOD).statusCode()).isEqualTo(404);
        assertThat(get(port, "/actuator/prometheus", null).statusCode()).isIn(401, 404);
    }

    @Test
    void metricsCredentialDoesNotOpenTheApi() throws Exception {
        assertThat(get(port, "/api/v1/institutions", GOOD).statusCode()).isEqualTo(401);
        assertThat(get(managementPort, "/api/v1/institutions", GOOD).statusCode()).isIn(401, 403, 404);
    }

    @Test
    void otherActuatorEndpointsAreDenied() throws Exception {
        assertThat(get(managementPort, "/actuator/env", GOOD).statusCode()).isIn(401, 403, 404);
    }
}
