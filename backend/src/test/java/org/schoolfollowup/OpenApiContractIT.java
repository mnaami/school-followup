package org.schoolfollowup;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import tools.jackson.databind.SerializationFeature;
import tools.jackson.databind.json.JsonMapper;

/**
 * The generated Flutter client is built from {@code app/openapi.json}. This fails when the served OpenAPI document
 * drifts from that committed file; regenerate it with
 * {@code UPDATE_OPENAPI=1 ./gradlew test --tests '*OpenApiContractIT'} (from {@code backend/}).
 */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class OpenApiContractIT {

    private static final Path SPEC = Path.of("../app/openapi.json");
    private static final String UPDATE_COMMAND = "UPDATE_OPENAPI=1 ./gradlew test --tests '*OpenApiContractIT'";
    private static final JsonMapper MAPPER = JsonMapper.builder().enable(SerializationFeature.INDENT_OUTPUT).build();

    @LocalServerPort
    int port;

    @Test
    void matchesCommittedSpec() throws Exception {
        String actual = normalized(fetch());
        if ("1".equals(System.getenv("UPDATE_OPENAPI"))) {
            Files.createDirectories(SPEC.toAbsolutePath().getParent());
            Files.writeString(SPEC, actual);
            return;
        }
        assertThat(Files.exists(SPEC)).as("missing " + SPEC.toAbsolutePath() + "; run: " + UPDATE_COMMAND).isTrue();
        assertThat(actual)
            .as("OpenAPI contract drifted from app/openapi.json; if the change is intended, run: " + UPDATE_COMMAND)
            .isEqualTo(Files.readString(SPEC));
    }

    private String fetch() throws Exception {
        var request = HttpRequest.newBuilder(URI.create("http://localhost:" + port + "/v3/api-docs")).GET().build();
        var response = HttpClient.newHttpClient().send(request, HttpResponse.BodyHandlers.ofString());
        assertThat(response.statusCode()).as(response.body()).isEqualTo(200);
        return response.body();
    }

    /** Keys sorted at every level, the random server URL pinned, 2-space indent, trailing newline. */
    @SuppressWarnings("unchecked")
    private static String normalized(String json) {
        Map<String, Object> doc = (Map<String, Object>) sorted(MAPPER.readValue(json, Object.class));
        if (doc.get("servers") instanceof List<?> servers) {
            for (Object server : servers) {
                ((Map<String, Object>) server).put("url", "http://localhost:8080");
            }
        }
        return MAPPER.writeValueAsString(doc) + "\n";
    }

    @SuppressWarnings("unchecked")
    private static Object sorted(Object node) {
        if (node instanceof Map<?, ?> map) {
            Map<String, Object> out = new TreeMap<>();
            ((Map<String, Object>) map).forEach((k, v) -> out.put(k, sorted(v)));
            return out;
        }
        if (node instanceof List<?> list) {
            List<Object> out = new ArrayList<>();
            list.forEach(v -> out.add(sorted(v)));
            return out;
        }
        return node;
    }
}
