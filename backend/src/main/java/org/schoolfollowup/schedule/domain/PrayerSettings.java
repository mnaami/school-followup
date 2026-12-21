package org.schoolfollowup.schedule.domain;

import java.util.Map;
import org.jspecify.annotations.Nullable;

/** An institution's prayer-hour inputs: its wilaya code ("01".."69", or null) and a per-prayer correction in minutes. */
public record PrayerSettings(@Nullable String wilaya, Map<Prayer, Integer> corrections) {

    public static final int MAX_CORRECTION = 15;

    public PrayerSettings {
        corrections = Map.copyOf(corrections);
    }

    public int correction(Prayer p) {
        return corrections.getOrDefault(p, 0);
    }
}
