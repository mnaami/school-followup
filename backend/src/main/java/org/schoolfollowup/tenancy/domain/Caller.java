package org.schoolfollowup.tenancy.domain;

import java.util.Set;
import java.util.UUID;

/** The authenticated user acting inside one institution, with their roles there. */
public record Caller(UUID userId, UUID institutionId, Set<Role> roles) {

    public Caller {
        roles = Set.copyOf(roles);
    }

    public boolean has(Role role) {
        return roles.contains(role);
    }
}
