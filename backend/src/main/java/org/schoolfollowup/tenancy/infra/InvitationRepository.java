package org.schoolfollowup.tenancy.infra;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.tenancy.domain.Invitation;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface InvitationRepository extends JpaRepository<Invitation, UUID> {

    /** The invitation if it is still usable (not accepted, revoked or expired at {@code now}). */
    @Query("""
        select i from Invitation i
        where i.tokenHash = :hash and i.acceptedAt is null and i.revokedAt is null and i.expiresAt > :now
        """)
    Optional<Invitation> findPendingByTokenHash(@Param("hash") String hash, @Param("now") Instant now);

    @Query("""
        select i from Invitation i
        where i.institutionId = :iid and i.acceptedAt is null and i.revokedAt is null and i.expiresAt > :now
        order by i.createdAt desc
        """)
    List<Invitation> findPending(@Param("iid") UUID institutionId, @Param("now") Instant now);

    /** Single-use consume: returns 1 only for the caller that won. */
    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
        update Invitation i set i.acceptedAt = :now
        where i.id = :id and i.acceptedAt is null and i.revokedAt is null and i.expiresAt > :now
        """)
    int consume(@Param("id") UUID id, @Param("now") Instant now);

    /** Revokes one pending invitation of the institution; returns 1 if it was pending. */
    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
        update Invitation i set i.revokedAt = :now
        where i.id = :id and i.institutionId = :iid and i.acceptedAt is null and i.revokedAt is null
          and i.expiresAt > :now
        """)
    int revoke(@Param("id") UUID id, @Param("iid") UUID institutionId, @Param("now") Instant now);

    /** Revokes every pending invitation for the email in the institution (re-invite). */
    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
        update Invitation i set i.revokedAt = :now
        where i.institutionId = :iid and i.email = :email and i.acceptedAt is null and i.revokedAt is null
        """)
    int revokePendingFor(@Param("iid") UUID institutionId, @Param("email") String email, @Param("now") Instant now);
}
