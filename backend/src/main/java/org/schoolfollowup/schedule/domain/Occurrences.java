package org.schoolfollowup.schedule.domain;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.Comparator;
import java.util.List;
import java.util.Optional;

/** Which dates a weekly slot falls on, from the institution's today. Dates are the institution's, never the server's. */
public final class Occurrences {

    /** By start hour (calculated, else nominal), then end; the sort is stable, so the slots' own order breaks ties. */
    private static final Comparator<Occurrence> ORDER = Comparator.comparing(Occurrence::sortStart)
        .thenComparing(Occurrence::sortEnd);

    private Occurrences() {}

    /** The slot on the given date, with its hours on that date. */
    public static Occurrence on(Slot slot, PrayerCalendar calendar, LocalDate date) {
        LocalTime start = calendar.hour(date, slot.start()).orElse(null);
        LocalTime end = slot.end() == null ? null : calendar.hour(date, slot.end()).orElse(null);
        return new Occurrence(date, slot, start, end);
    }

    /** The slot's first occurrence on or after {@code today}: today itself or up to six days ahead. */
    public static Occurrence nextOf(Slot slot, PrayerCalendar calendar, LocalDate today) {
        int ahead = Math.floorMod(slot.weekday() - today.getDayOfWeek().getValue(), 7);
        return on(slot, calendar, today.plusDays(ahead));
    }

    /** All of today's occurrences, in time order. */
    public static List<Occurrence> today(List<Slot> slots, PrayerCalendar calendar, LocalDate today) {
        return slots.stream()
            .filter(s -> s.weekday() == today.getDayOfWeek().getValue())
            .map(s -> on(s, calendar, today))
            .sorted(ORDER)
            .toList();
    }

    public static List<Occurrence> today(List<Slot> slots, PrayerSettings settings, ZoneId zone,
                                         LocalDate today) {
        return today(slots, new PrayerCalendar(settings, zone), today);
    }

    /** The first occurrence on or after {@code today}, today included for the whole day; empty without slots. */
    public static Optional<Occurrence> next(List<Slot> slots, PrayerCalendar calendar, LocalDate today) {
        for (int ahead = 0; ahead < 7; ahead++) {
            LocalDate date = today.plusDays(ahead);
            int weekday = date.getDayOfWeek().getValue();
            Optional<Occurrence> first = slots.stream()
                .filter(s -> s.weekday() == weekday)
                .map(s -> on(s, calendar, date))
                .min(ORDER);
            if (first.isPresent()) {
                return first;
            }
        }
        return Optional.empty();
    }

    public static Optional<Occurrence> next(List<Slot> slots, PrayerSettings settings, ZoneId zone,
                                            LocalDate today) {
        return next(slots, new PrayerCalendar(settings, zone), today);
    }
}
