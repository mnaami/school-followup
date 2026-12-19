package org.schoolfollowup.quran.api;

import static org.assertj.core.api.Assertions.assertThat;

import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;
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

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class QuranControllerIT {

    private final ObjectMapper mapper = new tools.jackson.databind.json.JsonMapper();

    @LocalServerPort
    int port;

    private HttpResponse<String> get(String path) throws Exception {
        var request = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path)).GET().build();
        return HttpClient.newHttpClient().send(request, HttpResponse.BodyHandlers.ofString());
    }

    @Test
    void warshStructure() throws Exception {
        var response = get("/api/v1/quran/WARSH/structure");
        assertThat(response.statusCode()).isEqualTo(200);
        assertThat(response.headers().firstValue("Cache-Control").orElse("")).contains("max-age=86400");
        JsonNode json = mapper.readTree(response.body());
        assertThat(json.get("riwaya").asText()).isEqualTo("WARSH");
        assertThat(json.get("ayahCount").asInt()).isEqualTo(6214);
        assertThat(json.get("smallDivision").asText()).isEqualTo("THUMN");
        assertThat(json.get("surahs")).hasSize(114);
        assertThat(json.get("divisions").get("THUMN")).hasSize(480);
        assertThat(json.get("divisions").get("JUZ").get(0).asInt()).isEqualTo(1);
        assertThat(json.get("divisions").has("RUB")).isFalse();
    }

    @Test
    void lowercaseAccepted() throws Exception {
        var response = get("/api/v1/quran/hafs/structure");
        assertThat(response.statusCode()).isEqualTo(200);
        assertThat(mapper.readTree(response.body()).get("smallDivision").asText()).isEqualTo("RUB");
    }

    @Test
    void unknownRiwayaIs404() throws Exception {
        var response = get("/api/v1/quran/foo/structure");
        assertThat(response.statusCode()).isEqualTo(404);
        assertThat(response.headers().firstValue("Content-Type").orElse("")).contains("application/problem+json");
    }

    @Test
    void documentedInOpenApi() throws Exception {
        assertThat(get("/v3/api-docs").body()).contains("/api/v1/quran/{riwaya}/structure");
    }

    @Test
    void contractShape() throws Exception {
        var response = get("/api/v1/quran/WARSH/structure");
        assertThat(response.headers().firstValue("Cache-Control").orElse("")).contains("public");
        JsonNode json = mapper.readTree(response.body());
        JsonNode first = json.get("surahs").get(0);
        assertThat(first.propertyNames()).containsExactlyInAnyOrder(
            "number", "nameAr", "nameLatin", "revelation", "ayahCount", "firstIdx", "lastIdx");
        assertThat(first.get("number").asInt()).isEqualTo(1);
        assertThat(first.get("ayahCount").asInt()).isEqualTo(7);
        assertThat(first.get("firstIdx").asInt()).isEqualTo(1);
        assertThat(first.get("lastIdx").asInt()).isEqualTo(7);
        assertThat(json.get("divisions").propertyNames()).containsExactly("JUZ", "HIZB", "THUMN");
        assertThat(json.get("divisions").get("HIZB")).hasSize(60);

        JsonNode hafs = mapper.readTree(get("/api/v1/quran/HAFS/structure").body()).get("divisions");
        assertThat(hafs.get("RUB")).hasSize(240);
        assertThat(hafs.has("THUMN")).isFalse();
    }

    @Test
    void openApiDeclaresJsonResponse() throws Exception {
        JsonNode ok = mapper.readTree(get("/v3/api-docs").body())
            .get("paths").get("/api/v1/quran/{riwaya}/structure").get("get").get("responses").get("200");
        assertThat(ok.get("content").has("application/json")).isTrue();
    }

    @Test
    void dataVersionAndEtag() throws Exception {
        var response = get("/api/v1/quran/WARSH/structure");
        String version = mapper.readTree(response.body()).get("dataVersion").asText();
        assertThat(version).matches("[0-9a-f]{64}");
        String etag = response.headers().firstValue("ETag").orElseThrow();
        assertThat(etag).isEqualTo("\"" + version + "\"");
        assertThat(response.headers().firstValue("Cache-Control").orElse("")).contains("max-age=86400");

        var request = HttpRequest.newBuilder(URI.create("http://localhost:" + port + "/api/v1/quran/WARSH/structure"))
            .header("If-None-Match", etag).GET().build();
        var cached = HttpClient.newHttpClient().send(request, HttpResponse.BodyHandlers.ofString());
        assertThat(cached.statusCode()).isEqualTo(304);
        assertThat(cached.body()).isEmpty();
        assertThat(cached.headers().firstValue("Cache-Control").orElse("")).contains("max-age=86400");

        String hafs = mapper.readTree(get("/api/v1/quran/HAFS/structure").body()).get("dataVersion").asText();
        assertThat(hafs).isNotEqualTo(version);
    }
}
