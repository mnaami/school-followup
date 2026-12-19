package org.schoolfollowup.tenancy.domain;

import java.util.UUID;
import org.schoolfollowup.auth.api.CurrentUser;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * The single gate for tenant access. Every tenant endpoint calls one of these first.
 * No ACTIVE membership (unknown institution, not a member, or disabled) is always 404, never 403.
 */
@Component
public class TenantAccess {

    private static final String NOT_FOUND = "Institution not found";
    private static final String FORBIDDEN = "You do not have permission for this action";

    private final CurrentUser currentUser;
    private final MembershipRepository memberships;

    public TenantAccess(CurrentUser currentUser, MembershipRepository memberships) {
        this.currentUser = currentUser;
        this.memberships = memberships;
    }

    @Transactional(readOnly = true)
    public Caller member(UUID institutionId) {
        UUID userId = currentUser.id();
        Membership m = memberships
            .findByInstitutionIdAndUserIdAndStatus(institutionId, userId, MembershipStatus.ACTIVE)
            .orElseThrow(() -> new NotFoundException(NOT_FOUND));
        return new Caller(userId, institutionId, m.getRoles());
    }

    public Caller admin(UUID institutionId) {
        Caller caller = member(institutionId);
        if (!caller.has(Role.ADMIN)) {
            throw new AccessDeniedException(FORBIDDEN);
        }
        return caller;
    }

    public Caller teacher(UUID institutionId) {
        Caller caller = member(institutionId);
        if (!caller.has(Role.ADMIN) && !caller.has(Role.TEACHER)) {
            throw new AccessDeniedException(FORBIDDEN);
        }
        return caller;
    }
}
