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
import tools.jackson.databind.JsonNode;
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

    @Test
    void requiredFieldsAndProblemShapes() throws Exception {
        JsonNode doc = MAPPER.readTree(fetch());
        JsonNode schemas = doc.get("components").get("schemas");

        assertThat(required(schemas, "ProgressResponse"))
            .contains("percent", "studentId", "hizbs", "riwaya", "memorized")
            .doesNotContain("reached", "nextNew", "targetPercent");
        assertThat(required(schemas, "StudentRequest")).contains("firstName", "lastName", "gender")
            .doesNotContain("classId", "birthDate", "riwaya", "targetFromIdx");
        assertThat(required(schemas, "SessionCommand")).contains("classId", "subjectId", "date", "students")
            .doesNotContain("note");
        assertThat(required(schemas, "EntryLine")).contains("id", "kind", "ratingLevelId")
            .doesNotContain("mistakesNote", "privateNote");
        // A 0.3.0 server (a backend rollback) has no expectedTodayCount: the contract must not require it.
        assertThat(required(schemas, "TeacherHome")).contains("classCount", "classes")
            .doesNotContain("expectedTodayCount");
        assertThat(schemas.get("ProgressResponse").get("properties").get("targetPercent").get("type").toString())
            .contains("null");
        assertThat(schemas.get("StudentRequest").get("properties").get("gender").get("enum").toString())
            .contains("MALE", "FEMALE");

        assertThat(required(schemas, "ValidationProblem")).contains("errors", "status", "detail");
        assertThat(schemas.get("ValidationProblem").get("properties").get("errors").get("additionalProperties")
            .get("type").asText()).isEqualTo("string");
        assertThat(schemas.has("ProblemDetail")).isFalse();

        JsonNode paths = doc.get("paths");
        assertThat(paths.get("/api/v1/auth/login").get("post").get("security").size()).isZero();
        assertThat(paths.get("/api/v1/me").get("get").has("security")).isFalse();
        assertThat(paths.get("/api/v1/institutions/{iid}/sessions/{id}").get("put").get("responses").get("410")
            .get("content").get("application/problem+json").get("schema").get("$ref").asText())
            .endsWith("/Problem");
        paths.properties().forEach(p -> p.getValue().properties().forEach(m -> {
            JsonNode r400 = m.getValue().get("responses").get("400");
            assertThat(r400).as(p.getKey() + " " + m.getKey()).isNotNull();
            assertThat(r400.get("content").get("application/problem+json").get("schema").get("$ref").asText())
                .endsWith("/ValidationProblem");
        }));
    }

    private static List<String> required(JsonNode schemas, String name) {
        JsonNode req = schemas.get(name).get("required");
        assertThat(req).as(name + " has a required list").isNotNull();
        List<String> out = new ArrayList<>();
        req.forEach(n -> out.add(n.asText()));
        return out;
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
