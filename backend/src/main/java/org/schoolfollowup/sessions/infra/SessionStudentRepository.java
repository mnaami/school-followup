package org.schoolfollowup.sessions.infra;

import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.progress.domain.AttendanceTally;
import org.schoolfollowup.sessions.domain.SessionStudent;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface SessionStudentRepository extends JpaRepository<SessionStudent, SessionStudent.Key> {

    /** One of a student's newest attendance rows in one class; {@code rn} 1 is the newest. */
    interface LastAttendance {
        UUID getStudentId();
        UUID getClassId();
        String getAttendance();
        long getRn();
    }

    /** A day on which the student attended (PRESENT or LATE) a session of the class. */
    interface StudentClassDate {
        UUID getStudentId();
        UUID getClassId();
        LocalDate getDate();
    }

    /** The newest session date a student has an attendance row in. */
    interface StudentDate {
        UUID getStudentId();
        LocalDate getDate();
    }

    /** One student's PRESENT/LATE and ABSENT counts in a window. */
    interface StudentTally {
        UUID getStudentId();
        long getPresent();
        long getAbsent();

        default AttendanceTally tally() {
            return new AttendanceTally(getPresent(), getAbsent());
        }
    }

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

    /**
     * Each student's two newest rows per class (session date, then created_at, then id, newest first), any status.
     * Spec: follow-up "absent twice" looks at the student's own last two rows in their current class.
     */
    @Query(value = "select student_id as studentId, class_id as classId, attendance, rn from ("
        + " select ss.student_id, s.class_id, ss.attendance, row_number() over (partition by ss.student_id, s.class_id"
        + " order by s.date desc, s.created_at desc, s.id desc) as rn"
        + " from session_student ss join session s on s.id = ss.session_id"
        + " where s.institution_id = :iid and s.class_id in (:classIds)) t where rn <= 2", nativeQuery = true)
    List<LastAttendance> lastTwoPerStudent(@Param("iid") UUID institutionId,
                                           @Param("classIds") Collection<UUID> classIds);

    /** Distinct (student, class, date) of PRESENT or LATE rows in {@code [from, to]}. */
    @Query("select distinct r.studentId as studentId, s.classId as classId, s.date as date"
        + " from SessionStudent r, Session s where r.sessionId = s.id and s.institutionId = :iid"
        + " and s.classId in :classIds and s.date >= :from and s.date <= :to"
        + " and r.attendance in (org.schoolfollowup.sessions.domain.Attendance.PRESENT,"
        + " org.schoolfollowup.sessions.domain.Attendance.LATE)")
    List<StudentClassDate> attendedBetween(@Param("iid") UUID institutionId,
                                           @Param("classIds") Collection<UUID> classIds,
                                           @Param("from") LocalDate from, @Param("to") LocalDate to);

    /** Spec: PRESENT and LATE count as present, ABSENT as absent, EXCUSED in neither; keyed on session.date. */
    @Query("select new org.schoolfollowup.progress.domain.AttendanceTally("
        + " count(*) filter (where r.attendance in (org.schoolfollowup.sessions.domain.Attendance.PRESENT,"
        + " org.schoolfollowup.sessions.domain.Attendance.LATE)),"
        + " count(*) filter (where r.attendance = org.schoolfollowup.sessions.domain.Attendance.ABSENT))"
        + " from SessionStudent r, Session s where r.sessionId = s.id and s.institutionId = :iid"
        + " and s.classId in :classIds and s.date >= :from and s.date <= :to")
    AttendanceTally tallyForClasses(@Param("iid") UUID institutionId, @Param("classIds") Collection<UUID> classIds,
                                    @Param("from") LocalDate from, @Param("to") LocalDate to);

    /** The institution-wide tally, same rules as {@link #tallyForClasses}. */
    @Query("select new org.schoolfollowup.progress.domain.AttendanceTally("
        + " count(*) filter (where r.attendance in (org.schoolfollowup.sessions.domain.Attendance.PRESENT,"
        + " org.schoolfollowup.sessions.domain.Attendance.LATE)),"
        + " count(*) filter (where r.attendance = org.schoolfollowup.sessions.domain.Attendance.ABSENT))"
        + " from SessionStudent r, Session s where r.sessionId = s.id and s.institutionId = :iid"
        + " and s.date >= :from and s.date <= :to")
    AttendanceTally tallyForInstitution(@Param("iid") UUID institutionId, @Param("from") LocalDate from,
                                        @Param("to") LocalDate to);

    /** The date of each student's newest session (any attendance), within the institution. */
    @Query("select r.studentId as studentId, max(s.date) as date from SessionStudent r, Session s"
        + " where r.sessionId = s.id and s.institutionId = :iid and r.studentId in :studentIds"
        + " group by r.studentId")
    List<StudentDate> lastSessionDates(@Param("iid") UUID institutionId,
                                       @Param("studentIds") Collection<UUID> studentIds);

    /** Per-student tallies, same PRESENT/LATE vs ABSENT rules as {@link #tallyForClasses}; EXCUSED is in neither. */
    @Query("select r.studentId as studentId,"
        + " count(*) filter (where r.attendance in (org.schoolfollowup.sessions.domain.Attendance.PRESENT,"
        + " org.schoolfollowup.sessions.domain.Attendance.LATE)) as present,"
        + " count(*) filter (where r.attendance = org.schoolfollowup.sessions.domain.Attendance.ABSENT) as absent"
        + " from SessionStudent r, Session s where r.sessionId = s.id and s.institutionId = :iid"
        + " and r.studentId in :studentIds and s.date >= :from and s.date <= :to group by r.studentId")
    List<StudentTally> tallyByStudent(@Param("iid") UUID institutionId,
                                      @Param("studentIds") Collection<UUID> studentIds,
                                      @Param("from") LocalDate from, @Param("to") LocalDate to);

    /** Per-student tallies over the sessions of one class only, same rules as {@link #tallyByStudent}. */
    @Query("select r.studentId as studentId,"
        + " count(*) filter (where r.attendance in (org.schoolfollowup.sessions.domain.Attendance.PRESENT,"
        + " org.schoolfollowup.sessions.domain.Attendance.LATE)) as present,"
        + " count(*) filter (where r.attendance = org.schoolfollowup.sessions.domain.Attendance.ABSENT) as absent"
        + " from SessionStudent r, Session s where r.sessionId = s.id and s.institutionId = :iid"
        + " and s.classId = :classId and s.date >= :from and s.date <= :to group by r.studentId")
    List<StudentTally> tallyByStudentInClass(@Param("iid") UUID institutionId, @Param("classId") UUID classId,
                                             @Param("from") LocalDate from, @Param("to") LocalDate to);
}
