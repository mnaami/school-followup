package org.schoolfollowup.support;

import java.util.UUID;
import tools.jackson.databind.JsonNode;

/** Registers throwaway users through the public API (unique email each time). */
public final class TestUsers {

    public record TestUser(UUID id, String email, String accessToken, String refreshToken) {}

    private TestUsers() {}

    public static TestUser register(Api api, String emailPrefix) throws Exception {
        String email = emailPrefix + "-" + UUID.randomUUID() + "@example.com";
        var response = api.post("/api/v1/auth/register", null,
            "{\"email\":\"" + email + "\",\"password\":\"password123\",\"displayName\":\"Test User\"}");
        if (response.statusCode() != 201) {
            throw new IllegalStateException("register failed: " + response.statusCode() + " " + response.body());
        }
        JsonNode tokens = api.json(response);
        String access = tokens.get("accessToken").asText();
        var me = api.json(api.get("/api/v1/me", access));
        return new TestUser(UUID.fromString(me.get("id").asText()), email, access, tokens.get("refreshToken").asText());
    }
}
