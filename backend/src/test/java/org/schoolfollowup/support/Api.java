package org.schoolfollowup.support;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** Minimal HTTP client for integration tests against the random-port server. */
public class Api {

    private static final JsonMapper MAPPER = new JsonMapper();
    private final HttpClient client = HttpClient.newHttpClient();
    private final String base;
    private final String language;

    public Api(int port) {
        this(port, null);
    }

    /** Sends {@code language} as {@code Accept-Language} on every request, as the app does. */
    public Api(int port, String language) {
        this.base = "http://localhost:" + port;
        this.language = language;
    }

    public HttpResponse<String> get(String path, String token) throws Exception {
        return send("GET", path, token, null);
    }

    public HttpResponse<String> post(String path, String token, String jsonBody) throws Exception {
        return send("POST", path, token, jsonBody);
    }

    public HttpResponse<String> put(String path, String token, String jsonBody) throws Exception {
        return send("PUT", path, token, jsonBody);
    }

    public HttpResponse<String> delete(String path, String token) throws Exception {
        return send("DELETE", path, token, null);
    }

    public JsonNode json(HttpResponse<String> response) {
        return MAPPER.readTree(response.body());
    }

    private HttpResponse<String> send(String method, String path, String token, String jsonBody) throws Exception {
        var builder = HttpRequest.newBuilder(URI.create(base + path));
        if (token != null) {
            builder.header("Authorization", "Bearer " + token);
        }
        if (language != null) {
            builder.header("Accept-Language", language);
        }
        if (jsonBody != null) {
            builder.header("Content-Type", "application/json");
        }
        builder.method(method, jsonBody == null
            ? HttpRequest.BodyPublishers.noBody()
            : HttpRequest.BodyPublishers.ofString(jsonBody));
        return client.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }
}
