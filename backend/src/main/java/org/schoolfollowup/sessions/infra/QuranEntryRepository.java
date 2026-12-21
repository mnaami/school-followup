package org.schoolfollowup.sessions.infra;

import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.sessions.domain.QuranEntry;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface QuranEntryRepository extends JpaRepository<QuranEntry, UUID> {

    /** A student's newest NEW entry date. */
    interface StudentDate {
        UUID getStudentId();
        LocalDate getDate();
    }

    /** A NEW entry whose level counts as memorized. */
    interface NewSlice {
        UUID getStudentId();
        String getRiwaya();
        int getFromIdx();
        int getToIdx();
        LocalDate getEntryDate();
    }

    /** {@code max(entry_date)} of NEW entries of any rating, per student. */
    @Query("select e.studentId as studentId, max(e.entryDate) as date from QuranEntry e"
        + " where e.studentId in :ids and e.kind = org.schoolfollowup.progress.domain.EntryKind.NEW"
        + " group by e.studentId")
    List<StudentDate> lastNewDates(@Param("ids") Collection<UUID> studentIds);

    /** NEW entries dated {@code >= from} whose level counts as memorized (the new-hizb count). */
    @Query("select e.studentId as studentId, e.riwaya as riwaya, e.fromIdx as fromIdx, e.toIdx as toIdx,"
        + " e.entryDate as entryDate from QuranEntry e, RatingLevel l where l.id = e.ratingLevelId"
        + " and l.countsAsMemorized = true and e.kind = org.schoolfollowup.progress.domain.EntryKind.NEW"
        + " and e.studentId in :ids and e.entryDate >= :from")
    List<NewSlice> newMemorizedSince(@Param("ids") Collection<UUID> studentIds, @Param("from") LocalDate from);

    List<QuranEntry> findBySessionIdOrderByRecordedAtAscIdAsc(UUID sessionId);

    /** Any institution: a client-generated id must be unique everywhere. */
    List<QuranEntry> findByIdIn(Collection<UUID> ids);

    List<QuranEntry> findByStudentIdIn(Collection<UUID> studentIds);

    @Query("select distinct e.studentId from QuranEntry e where e.sessionId = :sid")
    List<UUID> studentIdsOf(@Param("sid") UUID sessionId);

    /** Deletes the student's BASELINE entries without detaching the caller's managed entities. */
    @Modifying(flushAutomatically = true)
    @Query("delete from QuranEntry e where e.studentId = :sid and e.kind = org.schoolfollowup.progress.domain.EntryKind.BASELINE")
    int deleteBaselineFor(@Param("sid") UUID studentId);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from QuranEntry e where e.sessionId = :sid")
    int deleteBySession(@Param("sid") UUID sessionId);

    /** NEW entries of the students, newest first within each student. */
    @Query("select e from QuranEntry e where e.studentId in :ids and e.kind = org.schoolfollowup.progress.domain.EntryKind.NEW"
        + " order by e.studentId, e.entryDate desc, e.recordedAt desc, e.id desc")
    List<QuranEntry> findNewNewestFirst(@Param("ids") Collection<UUID> studentIds);

    /** Each student's newest NEW entry (entry date, then recorded_at, then id). */
    @Query(value = "select distinct on (student_id) * from quran_entry where student_id in (:ids) and kind = 'NEW'"
        + " order by student_id, entry_date desc, recorded_at desc, id desc", nativeQuery = true)
    List<QuranEntry> latestNew(@Param("ids") Collection<UUID> studentIds);

    /** Each student's most recent NEW or REVISION entry, in any class: (entryDate, recordedAt, id) newest. */
    @Query("select e from QuranEntry e where e.studentId in :ids"
        + " and e.kind in (org.schoolfollowup.progress.domain.EntryKind.NEW,"
        + " org.schoolfollowup.progress.domain.EntryKind.REVISION)"
        + " and not exists (select 1 from QuranEntry n where n.studentId = e.studentId"
        + " and n.kind in (org.schoolfollowup.progress.domain.EntryKind.NEW,"
        + " org.schoolfollowup.progress.domain.EntryKind.REVISION)"
        + " and (n.entryDate > e.entryDate or (n.entryDate = e.entryDate and (n.recordedAt > e.recordedAt"
        + " or (n.recordedAt = e.recordedAt and n.id > e.id)))))")
    List<QuranEntry> findLastResults(@Param("ids") Collection<UUID> studentIds);

    @Query("select e from QuranEntry e where e.studentId = :sid and e.institutionId = :iid"
        + " and e.entryDate >= :from and e.entryDate <= :to order by e.entryDate desc, e.recordedAt desc, e.id desc")
    List<QuranEntry> history(@Param("iid") UUID institutionId, @Param("sid") UUID studentId,
                             @Param("from") java.time.LocalDate from, @Param("to") java.time.LocalDate to,
                             org.springframework.data.domain.Pageable page);
}
