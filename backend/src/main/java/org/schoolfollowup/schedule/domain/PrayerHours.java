package org.schoolfollowup.schedule.domain;

import com.batoulapps.adhan.CalculationParameters;
import com.batoulapps.adhan.Coordinates;
import com.batoulapps.adhan.Madhab;
import com.batoulapps.adhan.PrayerTimes;
import com.batoulapps.adhan.data.DateComponents;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;
import java.util.Date;
import java.util.Optional;
import org.jspecify.annotations.Nullable;

/** Prayer hours from the wilaya's coordinates: Fajr 18°, Isha 17°, Asr shadow 1; whole minutes in the given zone. */
public final class PrayerHours {

    /**
     * Minutes added to the calculated sunset for Maghrib. The raw value came out 3-4 min before the Ministry's
     * announced times for 2026-02-19 (Algiers, Oran, Constantine, Adrar, Tamanrasset, Tindouf). Over those six,
     * +3 left the largest error at 1 min (five of six one minute early), +4 left it at 1 min too (one value
     * one minute late, the rest exact); 4 has the smaller total error, so it is used.
     */
    static final int MAGHRIB_OFFSET_MINUTES = 4;

    private PrayerHours() {}

    public static Optional<LocalTime> at(PrayerSettings s, ZoneId zone, LocalDate day, Prayer p) {
        return Wilayas.find(s.wilaya()).flatMap(w -> {
            CalculationParameters params = new CalculationParameters(18.0, 17.0);
            params.madhab = Madhab.SHAFI;
            // Explicit date components: DateComponents.from(Date) would read the server's default time zone.
            var date = new DateComponents(day.getYear(), day.getMonthValue(), day.getDayOfMonth());
            var times = new PrayerTimes(new Coordinates(w.lat(), w.lon()), date, params);
            Date raw = switch (p) {
                case FAJR -> times.fajr;
                case DHUHR -> times.dhuhr;
                case ASR -> times.asr;
                case MAGHRIB -> times.maghrib;
                case ISHA -> times.isha;
            };
            int offset = (p == Prayer.MAGHRIB ? MAGHRIB_OFFSET_MINUTES : 0) + s.correction(p);
            return localMinute(raw, zone, offset);
        });
    }

    /**
     * The calculated instant as a local whole minute plus {@code offsetMinutes}; empty when the library produced none
     * (it leaves a prayer null where the sun never reaches the angle).
     */
    static Optional<LocalTime> localMinute(@Nullable Date raw, ZoneId zone, int offsetMinutes) {
        if (raw == null) {
            return Optional.empty();
        }
        // The library rounds to the minute but leaves milliseconds behind; cut them off.
        return Optional.of(raw.toInstant().atZone(zone).toLocalTime().truncatedTo(ChronoUnit.MINUTES)
            .plusMinutes(offsetMinutes));
    }
}
