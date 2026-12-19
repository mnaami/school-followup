package org.schoolfollowup.tenancy.domain;

/**
 * What an invitation grants, stored in {@code invitation.intended}. TEACHER and ADMIN are staff invitations that
 * become a membership role; PARENT links students to the parent instead and is never a {@link Role}.
 */
public enum InvitationKind {
    TEACHER, ADMIN, PARENT;

    static InvitationKind of(Role role) {
        return role == Role.ADMIN ? ADMIN : TEACHER;
    }

    /** The membership role a staff invitation grants; null for PARENT. */
    Role role() {
        return switch (this) {
            case ADMIN -> Role.ADMIN;
            case TEACHER -> Role.TEACHER;
            case PARENT -> null;
        };
    }
}
