package org.schoolfollowup.schedule.domain;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class PrayerHoursTest {

    private static final ZoneId ALGIERS = ZoneId.of("Africa/Algiers");
    private static final LocalDate MINISTRY_DAY = LocalDate.of(2026, 2, 19);

    private static PrayerSettings in(String wilaya) {
        return new PrayerSettings(wilaya, Map.of());
    }

    @Test
    void fajrAndMaghribMatchTheMinistryWithinTwoMinutes() throws IOException {
        List<String> lines = Files.readAllLines(Path.of("src/test/resources/fixtures/prayer-hours.csv")).stream()
            .filter(l -> !l.startsWith("#")).skip(1).toList();
        assertThat(lines).hasSize(6);
        for (String line : lines) {
            String[] c = line.split(",");
            for (var check : Map.of(Prayer.FAJR, c[2], Prayer.MAGHRIB, c[3]).entrySet()) {
                LocalTime actual = PrayerHours.at(in(c[0]), ALGIERS, MINISTRY_DAY, check.getKey()).orElseThrow();
                long off = Math.abs(Duration.between(LocalTime.parse(check.getValue()), actual).toMinutes());
                assertThat(off).as("%s %s: expected %s, got %s", c[1], check.getKey(), check.getValue(), actual)
                    .isLessThanOrEqualTo(2);
            }
        }
    }

    @Test
    void resultsAreWholeMinutes() {
        LocalTime t = PrayerHours.at(in("16"), ALGIERS, MINISTRY_DAY, Prayer.ASR).orElseThrow();
        assertThat(t).isEqualTo(t.withSecond(0).withNano(0));
    }

    @Test
    void resultDoesNotDependOnServerZone() {
        var original = java.util.TimeZone.getDefault();
        try {
            java.util.TimeZone.setDefault(java.util.TimeZone.getTimeZone("Pacific/Auckland"));
            var auckland = PrayerHours.at(in("16"), ALGIERS, MINISTRY_DAY, Prayer.DHUHR);
            java.util.TimeZone.setDefault(java.util.TimeZone.getTimeZone("America/Los_Angeles"));
            var la = PrayerHours.at(in("16"), ALGIERS, MINISTRY_DAY, Prayer.DHUHR);
            assertThat(auckland).isPresent().isEqualTo(la);
        } finally {
            java.util.TimeZone.setDefault(original);
        }
    }

    @Test
    void correctionShiftsTheHour() {
        for (Prayer p : Prayer.values()) {
            LocalTime base = PrayerHours.at(in("16"), ALGIERS, MINISTRY_DAY, p).orElseThrow();
            LocalTime shifted = PrayerHours.at(new PrayerSettings("16", Map.of(p, 5)), ALGIERS, MINISTRY_DAY, p).orElseThrow();
            assertThat(Duration.between(base, shifted).toMinutes()).as(p.name()).isEqualTo(5);
            LocalTime earlier = PrayerHours.at(new PrayerSettings("16", Map.of(p, -15)), ALGIERS, MINISTRY_DAY, p).orElseThrow();
            assertThat(Duration.between(base, earlier).toMinutes()).as(p.name()).isEqualTo(-15);
        }
    }

    @Test
    void correctionOfOnePrayerLeavesTheOthers() {
        var settings = new PrayerSettings("16", Map.of(Prayer.ASR, 7));
        assertThat(PrayerHours.at(settings, ALGIERS, MINISTRY_DAY, Prayer.DHUHR))
            .isEqualTo(PrayerHours.at(in("16"), ALGIERS, MINISTRY_DAY, Prayer.DHUHR));
    }

    @Test
    void noWilayaGivesNoHour() {
        for (Prayer p : Prayer.values()) {
            assertThat(PrayerHours.at(in(null), ALGIERS, MINISTRY_DAY, p)).isEqualTo(Optional.empty());
        }
    }

    /** Not an official check: the order of the day holds everywhere on both solstices. */
    @Test
    void dayOrderHoldsForAllWilayasOnBothSolstices() {
        assertThat(Wilayas.all()).hasSize(69);
        for (LocalDate day : List.of(LocalDate.of(2026, 6, 21), LocalDate.of(2026, 12, 21))) {
            for (Wilayas.Wilaya w : Wilayas.all()) {
                var s = in(w.code());
                LocalTime fajr = PrayerHours.at(s, ALGIERS, day, Prayer.FAJR).orElseThrow();
                LocalTime dhuhr = PrayerHours.at(s, ALGIERS, day, Prayer.DHUHR).orElseThrow();
                LocalTime asr = PrayerHours.at(s, ALGIERS, day, Prayer.ASR).orElseThrow();
                LocalTime maghrib = PrayerHours.at(s, ALGIERS, day, Prayer.MAGHRIB).orElseThrow();
                LocalTime isha = PrayerHours.at(s, ALGIERS, day, Prayer.ISHA).orElseThrow();
                assertThat(List.of(fajr, dhuhr, asr, maghrib, isha)).as("%s %s", w.code(), day).isSorted();
                assertThat(dhuhr).as("%s %s", w.code(), day).isBetween(LocalTime.of(11, 0), LocalTime.of(14, 0));
            }
        }
    }

    @Test
    void noCalculatedTimeIsEmptyNotAnError() {
        // The library leaves a prayer null when the sun never reaches the angle; no wilaya is that far north.
        assertThat(PrayerHours.localMinute(null, ALGIERS, 4)).isEmpty();
        assertThat(PrayerHours.localMinute(java.util.Date.from(java.time.Instant.parse("2026-02-19T05:23:40.789Z")), ALGIERS, 4))
            .contains(LocalTime.of(6, 27));
    }
}
