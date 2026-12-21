package org.schoolfollowup.schedule.domain;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;

class OccurrencesTest {

    private static final ZoneId ALGIERS = ZoneId.of("Africa/Algiers");
    private static final PrayerSettings ALGIERS_SETTINGS = new PrayerSettings("16", Map.of());
    private static final PrayerSettings NO_WILAYA = new PrayerSettings(null, Map.of());
    /** A Monday. */
    private static final LocalDate MONDAY = LocalDate.of(2026, 12, 21);

    private static Slot prayer(int weekday, Prayer start, Prayer end) {
        return new Slot(weekday, new Point(null, start), end == null ? null : new Point(null, end));
    }

    private static Slot clock(int weekday, String start, String end) {
        return new Slot(weekday, new Point(LocalTime.parse(start), null),
            end == null ? null : new Point(LocalTime.parse(end), null));
    }

    @Test
    void todayIsOrderedByCalculatedHourMixingClockAndPrayerSlots() {
        // Algiers on 2026-12-21: Maghrib ~17:35, Asr earlier, Isha later. A clock slot at 17:00 sits between.
        var slots = List.of(prayer(1, Prayer.ISHA, null), clock(1, "17:00", "18:00"), prayer(1, Prayer.MAGHRIB, null),
            prayer(1, Prayer.FAJR, null), clock(2, "09:00", null));
        var today = Occurrences.today(slots, ALGIERS_SETTINGS, ALGIERS, MONDAY);
        assertThat(today).extracting(o -> o.slot().start().prayer() == null ? "clock" : o.slot().start().prayer().name())
            .containsExactly("FAJR", "clock", "MAGHRIB", "ISHA");
        assertThat(today).allSatisfy(o -> assertThat(o.date()).isEqualTo(MONDAY));
        assertThat(today.get(1).startsAt()).isEqualTo(LocalTime.of(17, 0));
        assertThat(today.get(1).endsAt()).isEqualTo(LocalTime.of(18, 0));
        assertThat(today.get(2).startsAt()).isEqualTo(PrayerHours.at(ALGIERS_SETTINGS, ALGIERS, MONDAY, Prayer.MAGHRIB).orElseThrow());
        assertThat(today.get(2).endsAt()).isNull();
    }

    @Test
    void twoSlotsOneDayEndBreaksStartTiesAndAnOpenEndComesLast() {
        var openEnded = clock(1, "10:00", null);
        var shortOne = clock(1, "10:00", "11:00");
        var longOne = clock(1, "10:00", "12:00");
        var today = Occurrences.today(List.of(openEnded, longOne, shortOne), NO_WILAYA, ALGIERS, MONDAY);
        assertThat(today).extracting(Occurrence::slot).containsExactly(shortOne, longOne, openEnded);
    }

    @Test
    void identicalKeysKeepTheGivenOrder() {
        var a = new Slot(1, new Point(LocalTime.of(10, 0), null), new Point(LocalTime.of(11, 0), null));
        var b = new Slot(1, new Point(LocalTime.of(10, 0), null), new Point(null, Prayer.DHUHR));
        // b's end: nominal 12:30 -> after a. Reverse input proves ordering by end, equal ones are covered by stability.
        assertThat(Occurrences.today(List.of(b, a), NO_WILAYA, ALGIERS, MONDAY)).extracting(Occurrence::slot)
            .containsExactly(a, b);
        assertThat(Occurrences.today(List.of(a, a), NO_WILAYA, ALGIERS, MONDAY)).hasSize(2);
    }

    @Test
    void nextWrapsAroundTheWeekAndStopsAtSixDays() {
        // Only Sunday (7); from Monday that is 6 days ahead. From Sunday itself it is today.
        var slots = List.of(clock(7, "09:00", null));
        var next = Occurrences.next(slots, ALGIERS_SETTINGS, ALGIERS, MONDAY).orElseThrow();
        assertThat(next.date()).isEqualTo(MONDAY.plusDays(6));
        // From a Tuesday, a Monday slot wraps to next Monday (6 days).
        var tuesday = MONDAY.plusDays(1);
        assertThat(Occurrences.next(List.of(clock(1, "09:00", null)), ALGIERS_SETTINGS, ALGIERS, tuesday).orElseThrow()
            .date()).isEqualTo(tuesday.plusDays(6));
    }

    @Test
    void todayCountsForTheWholeDayEvenWhenItsHourHasPassed() {
        var slots = List.of(clock(1, "00:05", "00:10"), clock(3, "10:00", null));
        var next = Occurrences.next(slots, ALGIERS_SETTINGS, ALGIERS, MONDAY).orElseThrow();
        assertThat(next.date()).isEqualTo(MONDAY);
        assertThat(next.startsAt()).isEqualTo(LocalTime.of(0, 5));
    }

    @Test
    void nextTakesTheFirstOfTheEarliestDayAndNothingWithoutSlots() {
        var slots = List.of(clock(3, "16:00", null), clock(3, "09:00", null), clock(5, "08:00", null));
        assertThat(Occurrences.next(slots, ALGIERS_SETTINGS, ALGIERS, MONDAY).orElseThrow().startsAt())
            .isEqualTo(LocalTime.of(9, 0));
        assertThat(Occurrences.next(List.of(), ALGIERS_SETTINGS, ALGIERS, MONDAY)).isEmpty();
        assertThat(Occurrences.today(List.of(), ALGIERS_SETTINGS, ALGIERS, MONDAY)).isEmpty();
    }

    @Test
    void withoutAWilayaPrayerHoursAreNullButSortingUsesTheNominalHours() {
        var slots = List.of(prayer(1, Prayer.ISHA, null), prayer(1, Prayer.ASR, Prayer.MAGHRIB), clock(1, "12:45", null),
            prayer(1, Prayer.FAJR, null));
        var today = Occurrences.today(slots, NO_WILAYA, ALGIERS, MONDAY);
        // FAJR 05:00, clock 12:45, ASR 15:45, ISHA 20:15
        assertThat(today).extracting(o -> o.slot().start().nominal())
            .containsExactly(LocalTime.of(5, 0), LocalTime.of(12, 45), LocalTime.of(15, 45), LocalTime.of(20, 15));
        assertThat(today.get(0).startsAt()).isNull();
        assertThat(today.get(1).startsAt()).isEqualTo(LocalTime.of(12, 45));
        assertThat(today.get(2).startsAt()).isNull();
        assertThat(today.get(2).endsAt()).isNull();
    }

    @Test
    void nextOfGivesEachSlotItsOwnDateAndHours() {
        var maghribSunday = prayer(7, Prayer.MAGHRIB, Prayer.ISHA);
        var o = Occurrences.nextOf(maghribSunday, new PrayerCalendar(ALGIERS_SETTINGS, ALGIERS), MONDAY);
        LocalDate sunday = MONDAY.plusDays(6);
        assertThat(o.date()).isEqualTo(sunday);
        assertThat(o.startsAt()).isEqualTo(PrayerHours.at(ALGIERS_SETTINGS, ALGIERS, sunday, Prayer.MAGHRIB).orElseThrow());
        assertThat(o.endsAt()).isEqualTo(PrayerHours.at(ALGIERS_SETTINGS, ALGIERS, sunday, Prayer.ISHA).orElseThrow());
        assertThat(Occurrences.nextOf(clock(1, "10:00", null), new PrayerCalendar(NO_WILAYA, ALGIERS), MONDAY).date())
            .isEqualTo(MONDAY);
    }

    @Test
    void maghribHourMatchesTheDocumentedExample() {
        // 21 December 2026: Algiers sunset 17:35 (the design's example)
        var o = Occurrences.today(List.of(prayer(1, Prayer.MAGHRIB, null)), ALGIERS_SETTINGS, ALGIERS, MONDAY).get(0);
        assertThat(o.startsAt()).isBetween(LocalTime.of(17, 33), LocalTime.of(17, 41));
    }
}
