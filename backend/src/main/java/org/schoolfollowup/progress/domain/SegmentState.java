package org.schoolfollowup.progress.domain;

import java.time.LocalDate;
import java.util.UUID;

/** A run of consecutive memorized ayahs that share the same history. */
public record SegmentState(int fromIdx, int toIdx, LocalDate memorizedOn, LocalDate lastRevisedOn,
                           UUID lastRatingLevelId, boolean lastFlagsRevision, UUID lastEntryId) {
}
