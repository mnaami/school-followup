package org.schoolfollowup.schedule.domain;

import java.time.LocalTime;
import org.jspecify.annotations.Nullable;

/** A clock time (whole minutes) or a prayer; exactly one is set. */
public record Point(@Nullable LocalTime time, @Nullable Prayer prayer) {

    /** The clock time, or the prayer's nominal hour: for ordering only. */
    public LocalTime nominal() {
        return time != null ? time : prayer.nominal();
    }
}
