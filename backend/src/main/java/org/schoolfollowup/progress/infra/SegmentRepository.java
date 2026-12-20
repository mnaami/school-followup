package org.schoolfollowup.progress.infra;

import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.progress.domain.StudentQuranSegment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface SegmentRepository extends JpaRepository<StudentQuranSegment, UUID> {

    List<StudentQuranSegment> findByStudentIdOrderByFromIdxAsc(UUID studentId);

    List<StudentQuranSegment> findByStudentIdIn(Collection<UUID> studentIds);

    List<StudentQuranSegment> findByStudentIdInAndMemorizedOnGreaterThanEqual(Collection<UUID> studentIds,
                                                                             LocalDate from);

    /**
     * Flushes pending changes first and does not clear the persistence context: segments are only ever written by
     * {@code StudentStateService.rebuild}, so no caller holds a managed segment that could go stale.
     */
    @Modifying(flushAutomatically = true)
    @Query("delete from StudentQuranSegment s where s.studentId in :ids")
    int deleteForStudents(@Param("ids") Collection<UUID> studentIds);
}
