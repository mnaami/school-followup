package org.schoolfollowup.sessions.infra;

import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.sessions.domain.Attendance;
import org.schoolfollowup.sessions.domain.Session;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface SessionRepository extends JpaRepository<Session, UUID> {

    /** One row of the session list, counts computed in the same query. */
    interface Summary {
        UUID getId();
        UUID getClassId();
        UUID getSubjectId();
        UUID getTeacherId();
        LocalDate getDate();
        String getNote();
        long getPresentCount();
        long getAbsentCount();
        long getEntryCount();
    }

    /** A class's newest session date. */
    interface ClassDate {
        UUID getClassId();
        LocalDate getDate();
    }

    Optional<Session> findByIdAndInstitutionId(UUID id, UUID institutionId);

    /** {@code max(date)} per class; classes without a session are absent. */
    @Query("select s.classId as classId, max(s.date) as date from Session s"
        + " where s.institutionId = :iid and s.classId in :classIds group by s.classId")
    List<ClassDate> lastSessionDates(@Param("iid") UUID institutionId, @Param("classIds") Collection<UUID> classIds);

    /** Sessions of the classes dated in {@code [from, to]}. */
    long countByInstitutionIdAndClassIdInAndDateBetween(UUID institutionId, Collection<UUID> classIds,
                                                        LocalDate from, LocalDate to);

    @Query("select s.id as id, s.classId as classId, s.subjectId as subjectId, s.teacherId as teacherId,"
        + " s.date as date, s.note as note,"
        + " (select count(p) from SessionStudent p where p.sessionId = s.id and p.attendance in :present) as presentCount,"
        + " (select count(a) from SessionStudent a where a.sessionId = s.id and a.attendance in :absent) as absentCount,"
        + " (select count(e) from QuranEntry e where e.sessionId = s.id) as entryCount"
        + " from Session s where s.institutionId = :iid"
        // coalesce, not "is null": Postgres cannot type a bare null uuid parameter
        + " and s.classId = coalesce(:classId, s.classId)"
        + " and s.date >= coalesce(:fromDate, s.date)"
        + " and s.date <= coalesce(:toDate, s.date)"
        + " order by s.date desc, s.createdAt desc, s.id desc")
    List<Summary> summaries(@Param("iid") UUID institutionId, @Param("classId") UUID classId,
                            @Param("fromDate") LocalDate from, @Param("toDate") LocalDate to,
                            @Param("present") Collection<Attendance> present,
                            @Param("absent") Collection<Attendance> absent, Pageable page);

    /** Sessions of one class, subject and day, oldest first. */
    List<Session> findByInstitutionIdAndClassIdAndSubjectIdAndDateOrderByCreatedAtAscIdAsc(
        UUID institutionId, UUID classId, UUID subjectId, LocalDate date);

    /** The class's sessions, newest first; pass a page to bound them. */
    @Query("select s from Session s where s.institutionId = :iid and s.classId = :classId"
        + " order by s.date desc, s.createdAt desc, s.id desc")
    List<Session> newestOfClass(@Param("iid") UUID institutionId, @Param("classId") UUID classId, Pageable page);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from Session s where s.id = :id")
    int deleteSession(@Param("id") UUID id);
}
