package org.schoolfollowup.schedule.domain;

import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

/**
 * One institution's prayer hours for the duration of one request: the five prayers of a date are calculated at most
 * once. Not thread-safe; build one per request and institution.
 */
public final class PrayerCalendar {

    private final PrayerSettings settings;
    private final ZoneId zone;
    private final Map<LocalDate, Map<Prayer, LocalTime>> days = new HashMap<>();

    public PrayerCalendar(PrayerSettings settings, ZoneId zone) {
        this.settings = settings;
        this.zone = zone;
    }

    public ZoneId zone() {
        return zone;
    }

    /** The institution's date now, never the server's. */
    public LocalDate today(Clock clock) {
        return LocalDate.now(clock.withZone(zone));
    }

    /** The calculated hour of a prayer on a date; empty without a wilaya. */
    public Optional<LocalTime> hour(LocalDate day, Prayer prayer) {
        if (settings.wilaya() == null) {
            return Optional.empty();
        }
        return Optional.ofNullable(days.computeIfAbsent(day, this::calculate).get(prayer));
    }

    /** A clock point gives its own time; a prayer gives its calculated hour, or empty without a wilaya. */
    public Optional<LocalTime> hour(LocalDate day, Point point) {
        return point.time() != null ? Optional.of(point.time()) : hour(day, point.prayer());
    }

    private Map<Prayer, LocalTime> calculate(LocalDate day) {
        Map<Prayer, LocalTime> all = new EnumMap<>(Prayer.class);
        for (Prayer p : Prayer.values()) {
            PrayerHours.at(settings, zone, day, p).ifPresent(t -> all.put(p, t));
        }
        return all;
    }
}
