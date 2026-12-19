package org.schoolfollowup.tenancy.infra;

import jakarta.persistence.LockModeType;
import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.tenancy.domain.Institution;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface InstitutionRepository extends JpaRepository<Institution, UUID> {

    /** Native on purpose: tenancy does not depend on the sessions or roster packages. */
    @Query(value = "select exists (select 1 from quran_entry e join student s on s.id = e.student_id"
        + " where s.institution_id = :id and s.riwaya is null)", nativeQuery = true)
    boolean hasEntriesOfStudentsUsingDefaultRiwaya(@Param("id") UUID institutionId);

    /** Native on purpose: tenancy does not depend on the roster package. */
    @Query(value = "select exists (select 1 from student s where s.institution_id = :id and s.riwaya is null"
        + " and (s.target_from_idx is not null or s.target_to_idx is not null))", nativeQuery = true)
    boolean hasTargetsOfStudentsUsingDefaultRiwaya(@Param("id") UUID institutionId);

    /**
     * {@code FOR SHARE} on the institution row, taken by session and baseline writers before they read the default
     * riwaya: it conflicts with the {@code FOR UPDATE} of {@link #findByIdForUpdate} (institution settings), not with
     * other writers. Returns the id only, so no entity is loaded before the lock.
     */
    @Query(value = "select id from institution where id = :id for share", nativeQuery = true)
    Optional<UUID> lockForShare(@Param("id") UUID institutionId);

    /** Row lock used to serialise membership changes within one institution (last-admin rule). */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select i from Institution i where i.id = :id")
    Optional<Institution> findByIdForUpdate(UUID id);
}
