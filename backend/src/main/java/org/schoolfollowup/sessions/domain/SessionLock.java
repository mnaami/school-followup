package org.schoolfollowup.sessions.domain;

import java.util.UUID;

/**
 * The key of a session's transaction-scoped advisory lock ({@code pg_advisory_xact_lock}). Session saves and deletes
 * take it first (see {@link SessionService}); the notification writer takes it too, so it never interleaves with a
 * save or a delete of the same session.
 */
public final class SessionLock {

    private SessionLock() {}

    public static long key(UUID sessionId) {
        return sessionId.getMostSignificantBits() ^ sessionId.getLeastSignificantBits();
    }
}
