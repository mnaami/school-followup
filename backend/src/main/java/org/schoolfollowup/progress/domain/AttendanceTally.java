package org.schoolfollowup.progress.domain;

import org.jspecify.annotations.Nullable;

/** PRESENT and LATE count as present, ABSENT as absent; EXCUSED is in neither. */
public record AttendanceTally(long present, long absent) {

    public @Nullable Double rate() {
        long total = present + absent;
        return total == 0 ? null : (double) present / total;
    }

    public AttendanceTally plus(AttendanceTally o) {
        return new AttendanceTally(present + o.present, absent + o.absent);
    }
}
