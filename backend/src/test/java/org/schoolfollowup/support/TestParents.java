package org.schoolfollowup.support;

import java.util.UUID;
import org.schoolfollowup.support.TestUsers.TestUser;

/** Students and parent links through the public API. */
public final class TestParents {

    private TestParents() {}

    /** An active student without a class; returns its ID. */
    public static UUID student(Api api, TestUser admin, UUID iid, String firstName) throws Exception {
        var r = api.post("/api/v1/institutions/" + iid + "/students", admin.accessToken(),
            "{\"firstName\":\"" + firstName + "\",\"lastName\":\"الأمين\",\"gender\":\"MALE\"}");
        if (r.statusCode() != 201) {
            throw new IllegalStateException("create student failed: " + r.statusCode() + " " + r.body());
        }
        return UUID.fromString(api.json(r).get("id").asText());
    }

    /** Adds a parent by email; returns LINKED or INVITED. */
    public static String add(Api api, String bearer, UUID iid, UUID sid, String email, String relation)
        throws Exception {
        var r = api.post("/api/v1/institutions/" + iid + "/students/" + sid + "/parents", bearer,
            "{\"email\":\"" + email + "\",\"relation\":\"" + relation + "\"}");
        if (r.statusCode() != 200) {
            throw new IllegalStateException("add parent failed: " + r.statusCode() + " " + r.body());
        }
        return api.json(r).get("status").asText();
    }

    public static String unknownEmail(String prefix) {
        return prefix + "-" + UUID.randomUUID() + "@example.com";
    }
}
