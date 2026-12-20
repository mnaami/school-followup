package org.schoolfollowup.auth.infra;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.auth.domain.RefreshToken;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface RefreshTokenRepository extends JpaRepository<RefreshToken, UUID> {

    Optional<RefreshToken> findByTokenHash(String tokenHash);

    @Modifying
    @Query("update RefreshToken t set t.revokedAt = :now where t.userId = :userId and t.revokedAt is null")
    int revokeAllForUser(@Param("userId") UUID userId, @Param("now") Instant now);

    /**
     * Rotates: revokes a live token and records the rotation time (the grace window starts there); returns 1 only for
     * the caller that won, 0 if unknown, revoked or expired. A concurrent loser blocks on the row lock until the winner
     * commits, so it then reads the committed {@code replacedAt} and successor.
     */
    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
        update RefreshToken t set t.revokedAt = :now, t.replacedAt = :now
        where t.tokenHash = :hash and t.revokedAt is null and t.expiresAt > :now
        """)
    int consume(@Param("hash") String hash, @Param("now") Instant now);
}
