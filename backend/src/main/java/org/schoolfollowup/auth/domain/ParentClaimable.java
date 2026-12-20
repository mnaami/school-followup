package org.schoolfollowup.auth.domain;

import java.util.UUID;

/**
 * Published inside the transaction that proved the user owns {@code email} (email verification, a Google sign-in,
 * accepting an emailed invitation), so pending parent invitations for that email can become links.
 */
public record ParentClaimable(UUID userId, String email) {
}
