package org.schoolfollowup.schedule.domain;

import java.time.LocalTime;

public enum Prayer {
    FAJR(LocalTime.of(5, 0)),
    DHUHR(LocalTime.of(12, 30)),
    ASR(LocalTime.of(15, 45)),
    MAGHRIB(LocalTime.of(18, 45)),
    ISHA(LocalTime.of(20, 15));

    private final LocalTime nominal;

    Prayer(LocalTime nominal) {
        this.nominal = nominal;
    }

    /** A fixed hour used only to put slots in order when the real hour is unknown; never shown. */
    public LocalTime nominal() {
        return nominal;
    }
}
