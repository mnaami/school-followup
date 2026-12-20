package org.schoolfollowup.tenancy.domain;

import java.util.UUID;

/**
 * Accepts a PARENT invitation; implemented by the parents feature so tenancy never imports it. A parent is not a
 * member: accepting creates parent links, never a membership.
 */
public interface ParentInvitationHandler {

    /**
     * Links the user to every student of the invitation and consumes it. The invitation is pending, row-locked by
     * the caller, and addressed to the user's email.
     */
    void acceptByToken(Invitation invitation, UUID userId);
}
