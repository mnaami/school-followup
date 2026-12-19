package org.schoolfollowup.tenancy.infra;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.tenancy.domain.Invitation;
import org.schoolfollowup.tenancy.domain.InvitationKind;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface InvitationRepository extends JpaRepository<Invitation, UUID> {

    /** The invitation, staff or parent, if it is still usable (not accepted, revoked or expired at {@code now}). */
    @Query("""
        select i from Invitation i
        where i.tokenHash = :hash and i.acceptedAt is null and i.revokedAt is null and i.expiresAt > :now
        """)
    Optional<Invitation> findPendingByTokenHash(@Param("hash") String hash, @Param("now") Instant now);

    /** The kind of the usable invitation, without loading it (accept locks a PARENT one before reading it). */
    @Query("""
        select i.kind from Invitation i
        where i.tokenHash = :hash and i.acceptedAt is null and i.revokedAt is null and i.expiresAt > :now
        """)
    Optional<InvitationKind> findPendingKind(@Param("hash") String hash, @Param("now") Instant now);

    /**
     * The usable PARENT invitation, row-locked: a concurrent re-send (new student, new token) either lands before
     * and is seen here, or waits and then finds it accepted.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("""
        select i from Invitation i
        where i.tokenHash = :hash and i.kind = org.schoolfollowup.tenancy.domain.InvitationKind.PARENT
          and i.acceptedAt is null and i.revokedAt is null and i.expiresAt > :now
        """)
    Optional<Invitation> lockPendingParent(@Param("hash") String hash, @Param("now") Instant now);

    /** Pending staff invitations of the institution (parent invitations are listed per student). */
    @Query("""
        select i from Invitation i
        where i.institutionId = :iid and i.kind <> org.schoolfollowup.tenancy.domain.InvitationKind.PARENT
          and i.acceptedAt is null and i.revokedAt is null and i.expiresAt > :now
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

    /** Revokes one pending staff invitation of the institution; returns 1 if it was pending. */
    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
        update Invitation i set i.revokedAt = :now
        where i.id = :id and i.institutionId = :iid
          and i.kind <> org.schoolfollowup.tenancy.domain.InvitationKind.PARENT and i.acceptedAt is null and i.revokedAt is null
          and i.expiresAt > :now
        """)
    int revoke(@Param("id") UUID id, @Param("iid") UUID institutionId, @Param("now") Instant now);

    /** Revokes every pending staff invitation for the email in the institution (re-invite); PARENT ones stay. */
    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
        update Invitation i set i.revokedAt = :now
        where i.institutionId = :iid and i.email = :email
          and i.kind <> org.schoolfollowup.tenancy.domain.InvitationKind.PARENT and i.acceptedAt is null and i.revokedAt is null
        """)
    int revokePendingFor(@Param("iid") UUID institutionId, @Param("email") String email, @Param("now") Instant now);
}
