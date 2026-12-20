package org.schoolfollowup.parents.infra;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.tenancy.domain.Invitation;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.Repository;
import org.springframework.data.repository.query.Param;

/** The PARENT side of the invitation table; staff invitations go through {@code InvitationRepository}. */
public interface ParentInvitationRepository extends Repository<Invitation, UUID> {

    Invitation save(Invitation invitation);

    /** Pending PARENT invitations for the email, newest first, row-locked so a re-send cannot interleave. */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("""
        select i from Invitation i
        where i.institutionId = :iid and i.email = :email
          and i.kind = org.schoolfollowup.tenancy.domain.InvitationKind.PARENT
          and i.acceptedAt is null and i.revokedAt is null and i.expiresAt > :now
        order by i.createdAt desc
        """)
    List<Invitation> lockPendingFor(@Param("iid") UUID institutionId, @Param("email") String email,
                                    @Param("now") Instant now);

    /**
     * Every pending PARENT invitation for the email, in any institution, oldest first, row-locked: concurrent
     * claims lock them in the same order, and a claim waiting here finds them accepted.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("""
        select i from Invitation i
        where i.email = :email
          and i.kind = org.schoolfollowup.tenancy.domain.InvitationKind.PARENT
          and i.acceptedAt is null and i.revokedAt is null and i.expiresAt > :now
        order by i.createdAt, i.id
        """)
    List<Invitation> lockPendingForEmail(@Param("email") String email, @Param("now") Instant now);

    /** Pending PARENT invitations that include the student, oldest first. */
    @Query("""
        select i from Invitation i join i.students s
        where key(s) = :sid
          and i.kind = org.schoolfollowup.tenancy.domain.InvitationKind.PARENT
          and i.acceptedAt is null and i.revokedAt is null and i.expiresAt > :now
        order by i.createdAt
        """)
    List<Invitation> findPendingForStudent(@Param("sid") UUID studentId, @Param("now") Instant now);

    /** One pending PARENT invitation of the institution, row-locked. */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("""
        select i from Invitation i
        where i.id = :id and i.institutionId = :iid
          and i.kind = org.schoolfollowup.tenancy.domain.InvitationKind.PARENT
          and i.acceptedAt is null and i.revokedAt is null and i.expiresAt > :now
        """)
    Optional<Invitation> lockPending(@Param("id") UUID id, @Param("iid") UUID institutionId,
                                     @Param("now") Instant now);
}
