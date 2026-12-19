package org.schoolfollowup.sessions.infra;

import java.util.List;
import java.util.UUID;
import org.schoolfollowup.sessions.domain.SessionStudent;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface SessionStudentRepository extends JpaRepository<SessionStudent, SessionStudent.Key> {

    List<SessionStudent> findBySessionId(UUID sessionId);

    List<SessionStudent> findBySessionIdIn(java.util.Collection<UUID> sessionIds);

    @Query("select r.studentId from SessionStudent r where r.sessionId = :sid")
    List<UUID> studentIdsOf(@Param("sid") UUID sessionId);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from SessionStudent r where r.sessionId = :sid")
    int deleteBySession(@Param("sid") UUID sessionId);

    @Query("select new org.schoolfollowup.progress.domain.AttendanceRow(s.id, s.date, s.classId, s.subjectId,"
        + " r.attendance, r.teacherNote, r.privateNote) from SessionStudent r, Session s"
        + " where r.sessionId = s.id and r.studentId = :sid and s.institutionId = :iid"
        + " and s.date >= :from and s.date <= :to order by s.date desc, s.createdAt desc, s.id desc")
    List<org.schoolfollowup.progress.domain.AttendanceRow> attendanceOf(@Param("iid") UUID institutionId,
        @Param("sid") UUID studentId, @Param("from") java.time.LocalDate from, @Param("to") java.time.LocalDate to,
        org.springframework.data.domain.Pageable page);
}
