package org.schoolfollowup.sessions.infra;

import java.util.Collection;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.sessions.domain.QuranEntry;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface QuranEntryRepository extends JpaRepository<QuranEntry, UUID> {

    List<QuranEntry> findBySessionIdOrderByRecordedAtAscIdAsc(UUID sessionId);

    /** Any institution: a client-generated id must be unique everywhere. */
    List<QuranEntry> findByIdIn(Collection<UUID> ids);

    List<QuranEntry> findByStudentIdIn(Collection<UUID> studentIds);

    @Query("select distinct e.studentId from QuranEntry e where e.sessionId = :sid")
    List<UUID> studentIdsOf(@Param("sid") UUID sessionId);

    @Query("select e from QuranEntry e where e.studentId = :sid and e.kind = org.schoolfollowup.progress.domain.EntryKind.BASELINE"
        + " order by e.fromIdx, e.toIdx, e.id")
    List<QuranEntry> findBaseline(@Param("sid") UUID studentId);

    /** Deletes the student's BASELINE entries without detaching the caller's managed entities. */
    @Modifying(flushAutomatically = true)
    @Query("delete from QuranEntry e where e.studentId = :sid and e.kind = org.schoolfollowup.progress.domain.EntryKind.BASELINE")
    int deleteBaselineFor(@Param("sid") UUID studentId);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from QuranEntry e where e.sessionId = :sid")
    int deleteBySession(@Param("sid") UUID sessionId);
}
