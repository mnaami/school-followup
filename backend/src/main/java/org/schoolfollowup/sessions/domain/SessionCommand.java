package org.schoolfollowup.sessions.domain;

import java.util.List;
import java.util.UUID;

/**
 * Raw {@code PUT /sessions/{id}} body. Enum-like fields and the date arrive as text so bad values are 400s.
 * A student's {@code entries} may be omitted (no entries).
 */
public record SessionCommand(UUID classId, UUID subjectId, String date, String note, List<StudentLine> students) {

    public record StudentLine(UUID studentId, String attendance, String teacherNote, String privateNote,
                              List<EntryLine> entries) {}

    public record EntryLine(UUID id, String kind, Integer fromIdx, Integer toIdx, UUID ratingLevelId,
                            String mistakesNote, String privateNote) {}
}
