package org.schoolfollowup.sessions.domain;

import java.util.UUID;

/**
 * Published inside the transaction that deletes a session, after the session row is gone and while the session's
 * advisory lock ({@link SessionLock}) is held. Listeners that clean up must do so in that transaction.
 */
public record SessionDeleted(UUID institutionId, UUID sessionId) {}
