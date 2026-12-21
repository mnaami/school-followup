package org.schoolfollowup.schedule.domain;

import java.time.ZoneId;
import java.util.EnumMap;
import java.util.Map;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.tenancy.domain.Institution;
import org.schoolfollowup.tenancy.infra.InstitutionRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class PrayerSettingsService {

    private final InstitutionRepository institutions;

    public PrayerSettingsService(InstitutionRepository institutions) {
        this.institutions = institutions;
    }

    @Transactional(readOnly = true)
    public PrayerSettings get(UUID institutionId) {
        return of(institutions.findById(institutionId).orElseThrow(() -> new NotFoundException("Institution not found")));
    }

    /** PUT semantics: the wilaya (null clears it) and all five corrections are replaced; a missing correction is 0. */
    @Transactional
    public PrayerSettings replace(UUID institutionId, @Nullable String wilaya, @Nullable Map<String, Integer> corrections) {
        String code = wilaya == null || wilaya.isBlank() ? null : wilaya.trim();
        if (code != null && Wilayas.find(code).isEmpty()) {
            throw new BadRequestException("wilaya is not a known wilaya code");
        }
        Map<Prayer, Integer> parsed = new EnumMap<>(Prayer.class);
        if (corrections != null) {
            corrections.forEach((key, value) -> {
                Prayer prayer;
                try {
                    prayer = Prayer.valueOf(key);
                } catch (IllegalArgumentException e) {
                    throw new BadRequestException("corrections has an unknown prayer: " + key);
                }
                if (value == null || value < -PrayerSettings.MAX_CORRECTION || value > PrayerSettings.MAX_CORRECTION) {
                    throw new BadRequestException("a correction must be between -15 and 15 minutes");
                }
                parsed.put(prayer, value);
            });
        }
        Institution institution = institutions.findByIdForUpdate(institutionId)
            .orElseThrow(() -> new NotFoundException("Institution not found"));
        institution.applyPrayerSettings(code, parsed.getOrDefault(Prayer.FAJR, 0), parsed.getOrDefault(Prayer.DHUHR, 0),
            parsed.getOrDefault(Prayer.ASR, 0), parsed.getOrDefault(Prayer.MAGHRIB, 0),
            parsed.getOrDefault(Prayer.ISHA, 0));
        return of(institution);
    }

    /** The institution's prayer hours for one request: its settings and time zone, with the hours cached per date. */
    @Transactional(readOnly = true)
    public PrayerCalendar calendar(UUID institutionId) {
        return calendar(institutions.findById(institutionId)
            .orElseThrow(() -> new NotFoundException("Institution not found")));
    }

    public static PrayerCalendar calendar(Institution i) {
        return new PrayerCalendar(of(i), ZoneId.of(i.getTimezone()));
    }

    private static PrayerSettings of(Institution i) {
        Map<Prayer, Integer> c = new EnumMap<>(Prayer.class);
        c.put(Prayer.FAJR, i.getPrayerFajrCorrection());
        c.put(Prayer.DHUHR, i.getPrayerDhuhrCorrection());
        c.put(Prayer.ASR, i.getPrayerAsrCorrection());
        c.put(Prayer.MAGHRIB, i.getPrayerMaghribCorrection());
        c.put(Prayer.ISHA, i.getPrayerIshaCorrection());
        return new PrayerSettings(i.getPrayerWilaya(), c);
    }
}
