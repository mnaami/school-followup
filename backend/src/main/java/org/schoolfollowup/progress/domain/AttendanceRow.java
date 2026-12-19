package org.schoolfollowup.progress.domain;

import java.time.LocalDate;
import java.util.UUID;
import org.schoolfollowup.sessions.domain.Attendance;

/** One student's attendance in one session, as read for the history. */
public record AttendanceRow(UUID sessionId, LocalDate date, UUID classId, UUID subjectId, Attendance attendance,
                            String teacherNote, String privateNote) {
}
