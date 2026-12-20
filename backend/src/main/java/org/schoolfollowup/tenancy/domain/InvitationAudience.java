package org.schoolfollowup.tenancy.domain;

/** Who an invitation is for: staff (a membership with a role) or a parent (links to students). */
public enum InvitationAudience {
    STAFF,
    PARENT;

    public static InvitationAudience of(InvitationKind kind) {
        return kind == InvitationKind.PARENT ? PARENT : STAFF;
    }
}
