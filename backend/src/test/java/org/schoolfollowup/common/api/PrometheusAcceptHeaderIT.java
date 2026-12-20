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
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.web.server.LocalManagementPort;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.context.ApplicationContext;
import org.springframework.context.annotation.Import;

/**
 * Prometheus 3.x sends an Accept header whose text/plain;version=1.0.0 entry repeats the {@code escaping}
 * parameter. Spring Framework 7 rejects the whole header for that, which answered the scrape with 406.
 */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT, properties = {
    "management.server.port=0",
    "management.endpoints.web.exposure.include=health,info,prometheus",
    "management.prometheus.metrics.export.enabled=true",
    "app.metrics.username=prometheus",
    "app.metrics.password=test-scrape-password"})
@Import(TestcontainersConfiguration.class)
class PrometheusAcceptHeaderIT {

    /** Captured on the wire from Prometheus 3.1.0. */
    static final String PROMETHEUS_3_ACCEPT =
        "application/openmetrics-text;version=1.0.0;escaping=allow-utf-8;q=0.6,"
            + "application/openmetrics-text;version=0.0.1;escaping=allow-utf-8;q=0.5,"
            + "text/plain;version=1.0.0;escaping=allow-utf-8;escaping=allow-utf-8;q=0.4,"
            + "text/plain;version=0.0.4;escaping=allow-utf-8;q=0.3,*/*;q=0.2";

    private static final String GOOD = "Basic " + Base64.getEncoder()
        .encodeToString("prometheus:test-scrape-password".getBytes(StandardCharsets.UTF_8));

    @LocalManagementPort
    int managementPort;

    /** The main (API) context; the management port runs in a child of it. */
    @Autowired
    ApplicationContext mainContext;

    private HttpResponse<String> scrape(String accept, String authorization) throws Exception {
        var builder = HttpRequest.newBuilder(URI.create("http://localhost:" + managementPort + "/actuator/prometheus"))
            .header("Accept", accept);
        if (authorization != null) {
            builder.header("Authorization", authorization);
        }
        return HttpClient.newHttpClient().send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    @Test
    void prometheus3AcceptHeaderIsServed() throws Exception {
        var r = scrape(PROMETHEUS_3_ACCEPT, GOOD);
        assertThat(r.statusCode()).isEqualTo(200);
        assertThat(r.headers().firstValue("Content-Type").orElse(""))
            .matches("(application/openmetrics-text|text/plain).*");
        assertThat(r.body()).contains("jvm_");
    }

    @Test
    void prometheus3AcceptHeaderStillNeedsBasicAuth() throws Exception {
        assertThat(scrape(PROMETHEUS_3_ACCEPT, null).statusCode()).isEqualTo(401);
    }

    /** The filter belongs to the management child context only; the API port must not get it. */
    @Test
    void filterIsNotRegisteredInTheMainContext() {
        assertThat(mainContext.getBeansOfType(PrometheusAcceptHeaderFilter.class)).isEmpty();
        assertThat(mainContext.getBeansOfType(FilterRegistrationBean.class).values())
            .noneMatch(r -> r.getFilter() instanceof PrometheusAcceptHeaderFilter);
    }
}
