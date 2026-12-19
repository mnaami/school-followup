package org.schoolfollowup.auth.infra;

import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.auth.domain.UserToken;
import java.time.Instant;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface UserTokenRepository extends JpaRepository<UserToken, UUID> {

    Optional<UserToken> findByTokenHash(String tokenHash);

    /** Marks an unused, unexpired token of the purpose as used; returns 1 only for the caller that won. */
    @Modifying
    @Query("""
        update UserToken t set t.usedAt = :now
        where t.tokenHash = :hash and t.purpose = :purpose and t.usedAt is null and t.expiresAt > :now
        """)
    int consume(@Param("hash") String hash, @Param("purpose") UserToken.Purpose purpose, @Param("now") Instant now);
}
