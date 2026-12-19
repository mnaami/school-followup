package org.schoolfollowup.sessions.domain;

import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import io.swagger.v3.oas.annotations.media.Schema;

/**
 * Raw {@code PUT /sessions/{id}} body. Enum-like fields and the date arrive as text so bad values are 400s.
 * A student's {@code entries} may be omitted (no entries).
 */
public record SessionCommand(UUID classId, UUID subjectId, String date, @Nullable String note, List<StudentLine> students) {

    public record StudentLine(UUID studentId,
                              @Schema(allowableValues = {"PRESENT", "ABSENT", "LATE", "EXCUSED"}) String attendance,
                              @Nullable String teacherNote, @Nullable String privateNote,
                              @Nullable List<EntryLine> entries) {}

    public record EntryLine(UUID id, @Schema(allowableValues = {"NEW", "REVISION"}) String kind, Integer fromIdx,
                            Integer toIdx, UUID ratingLevelId, @Nullable String mistakesNote,
                            @Nullable String privateNote) {}
}
