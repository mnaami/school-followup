package org.schoolfollowup.schedule.domain;

import java.time.LocalDate;
import java.time.LocalTime;
import org.jspecify.annotations.Nullable;

/** A slot on a given date, with its hours on that date: null for a prayer without a wilaya. */
public record Occurrence(LocalDate date, Slot slot, @Nullable LocalTime startsAt, @Nullable LocalTime endsAt) {

    /** The hour a day's occurrences are ordered by: the calculated start, else the nominal one. */
    public LocalTime sortStart() {
        return startsAt != null ? startsAt : slot.start().nominal();
    }

    LocalTime sortEnd() {
        if (endsAt != null) {
            return endsAt;
        }
        return slot.end() == null ? LocalTime.MAX : slot.end().nominal();
    }
}
