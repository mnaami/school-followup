package org.schoolfollowup.progress.domain;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

/** One Quran entry reduced to what the replay needs. */
public record EntryEvent(UUID entryId, EntryKind kind, int fromIdx, int toIdx, LocalDate entryDate,
                         Instant recordedAt, UUID ratingLevelId, boolean countsAsMemorized,
                         boolean flagsRevision) {
}
