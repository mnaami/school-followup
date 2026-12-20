package org.schoolfollowup.sessions.domain;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.progress.domain.EntryKind;

/**
 * Published inside the transaction of every successful session save, a re-save included, with what was saved:
 * students in body order and each student's entries in body order. Listeners decide whether it is news.
 */
public record SessionSaved(UUID institutionId, UUID sessionId, UUID subjectId, LocalDate date,
                           List<StudentOutcome> students) {

    public record StudentOutcome(UUID studentId, Attendance attendance, List<EntryOutcome> entries) {}

    public record EntryOutcome(EntryKind kind, int fromIdx, int toIdx, @Nullable UUID ratingLevelId) {}
}
