package org.schoolfollowup.sessions.api;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.sessions.domain.QuranEntry;
import org.schoolfollowup.sessions.domain.SessionService.SessionView;
import org.schoolfollowup.sessions.domain.SessionService.StudentView;
import org.schoolfollowup.sessions.infra.SessionRepository.Summary;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.progress.domain.EntryKind;
import org.schoolfollowup.sessions.domain.Attendance;

/** Staff responses: private notes included. The request body is {@link org.schoolfollowup.sessions.domain.SessionCommand}. */
public final class SessionDtos {

    private SessionDtos() {}

    public record SessionResponse(UUID id, UUID classId, UUID subjectId, UUID teacherId, LocalDate date,
                                  @Nullable String note, Instant createdAt, Instant updatedAt, List<SessionStudentResponse> students) {
        static SessionResponse from(SessionView v) {
            var s = v.session();
            return new SessionResponse(s.getId(), s.getClassId(), s.getSubjectId(), s.getTeacherId(), s.getDate(),
                s.getNote(), s.getCreatedAt(), s.getUpdatedAt(),
                v.students().stream().map(SessionStudentResponse::from).toList());
        }
    }

    public record SessionStudentResponse(UUID studentId, Attendance attendance, @Nullable String teacherNote,
                                         @Nullable String privateNote, List<EntryResponse> entries) {
        static SessionStudentResponse from(StudentView v) {
            var r = v.row();
            return new SessionStudentResponse(r.getStudentId(), r.getAttendance(), r.getTeacherNote(),
                r.getPrivateNote(), v.entries().stream().map(EntryResponse::from).toList());
        }
    }

    public record EntryResponse(UUID id, EntryKind kind, int fromIdx, int toIdx, @Nullable UUID ratingLevelId,
                                @Nullable String mistakesNote, @Nullable String privateNote, Instant recordedAt,
                                UUID recordedBy) {
        static EntryResponse from(QuranEntry e) {
            return new EntryResponse(e.getId(), e.getKind(), e.getFromIdx(), e.getToIdx(), e.getRatingLevelId(),
                e.getMistakesNote(), e.getPrivateNote(), e.getRecordedAt(), e.getRecordedBy());
        }
    }

    /** {@code presentCount} counts PRESENT and LATE; {@code absentCount} counts ABSENT and EXCUSED. */
    public record SessionSummaryResponse(UUID id, UUID classId, UUID subjectId, UUID teacherId, LocalDate date,
                                         @Nullable String note, long presentCount, long absentCount, long entryCount) {
        static SessionSummaryResponse from(Summary s) {
            return new SessionSummaryResponse(s.getId(), s.getClassId(), s.getSubjectId(), s.getTeacherId(),
                s.getDate(), s.getNote(), s.getPresentCount(), s.getAbsentCount(), s.getEntryCount());
        }
    }
}
