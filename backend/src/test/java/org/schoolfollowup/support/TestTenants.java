package org.schoolfollowup.support;

import java.util.Set;
import java.util.UUID;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.schoolfollowup.tenancy.domain.Membership;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.MembershipRepository;

/** Creates institutions through the API and adds members directly (invitations arrive in a later task). */
public final class TestTenants {

    private TestTenants() {}

    public static UUID institution(Api api, TestUser admin) throws Exception {
        String body = "{\"name\":\"Institution " + UUID.randomUUID() + "\",\"kind\":\"MOSQUE\"}";
        var response = api.post("/api/v1/institutions", admin.accessToken(), body);
        if (response.statusCode() != 201) {
            throw new IllegalStateException("create institution failed: " + response.statusCode() + " " + response.body());
        }
        return UUID.fromString(api.json(response).get("id").asText());
    }

    public static Membership addMember(MembershipRepository memberships, UUID institutionId, TestUser user, Role... roles) {
        return memberships.save(new Membership(institutionId, user.id(), Set.of(roles)));
    }
}
