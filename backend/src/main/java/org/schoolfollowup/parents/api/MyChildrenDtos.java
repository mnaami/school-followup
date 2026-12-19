package org.schoolfollowup.parents.api;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.parents.domain.Relation;
import org.schoolfollowup.progress.api.ProgressDtos.EntryDto;
import org.schoolfollowup.progress.api.ProgressDtos.LabeledRange;
import org.schoolfollowup.progress.domain.EntryKind;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.sessions.domain.Attendance;

/** The parent's view: read-only, and never a private note (the keys do not exist here). */
public final class MyChildrenDtos {

    private MyChildrenDtos() {}

    public record ChildSummaryDto(UUID studentId, String firstName, String lastName, UUID institutionId,
                                  String institutionName, @Nullable String className, Riwaya riwaya, double percent,
                                  @Nullable LabeledRange reached, Relation relation) {}

    /** {@link EntryDto} without {@code privateNote}. */
    public record ParentEntryDto(UUID id, EntryKind kind, int fromIdx, int toIdx, String label, LocalDate date,
                                 @Nullable UUID ratingLevelId, @Nullable String ratingLabel,
                                 @Nullable String mistakesNote, @Nullable UUID sessionId) {
        static ParentEntryDto from(EntryDto e) {
            return new ParentEntryDto(e.id(), e.kind(), e.fromIdx(), e.toIdx(), e.label(), e.date(),
                e.ratingLevelId(), e.ratingLabel(), e.mistakesNote(), e.sessionId());
        }
    }

    public record ParentHistoryResponse(List<ParentEntryDto> entries) {}

    public record ParentAttendanceDto(UUID sessionId, LocalDate date, String subjectName, Attendance attendance,
                                      @Nullable String teacherNote) {}
}
