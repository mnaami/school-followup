package org.schoolfollowup.common.api;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import tools.jackson.databind.JsonNode;

/** Bean-validation failures share the problem shape of every other 400, plus a field → message map. */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class ValidationErrorsIT {

    @LocalServerPort
    int port;

    @Test
    void registerFieldErrors() throws Exception {
        var api = new Api(port);
        var r = api.post("/api/v1/auth/register", null,
            "{\"email\":\"not-an-email\",\"password\":\"short\",\"displayName\":\"A\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(400);
        assertThat(r.headers().firstValue("Content-Type").orElse("")).contains("application/problem+json");
        JsonNode body = api.json(r);
        assertThat(body.get("status").asInt()).isEqualTo(400);
        assertThat(body.get("detail").asText()).isEqualTo("Invalid request");
        assertThat(body.has("title")).isTrue();
        JsonNode errors = body.get("errors");
        assertThat(errors.isObject()).isTrue();
        assertThat(errors.get("password").asText()).isNotBlank();
        assertThat(errors.get("email").asText()).isNotBlank();
    }
}
