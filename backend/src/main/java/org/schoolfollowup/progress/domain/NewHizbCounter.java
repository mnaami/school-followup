package org.schoolfollowup.progress.domain;

import java.time.LocalDate;
import java.util.List;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.RangeSet;

/** Counts hizb newly memorized in a month: only ayahs first covered by a NEW entry, baselines excluded. */
public final class NewHizbCounter {

    private static final int HIZB_PER_QURAN = 60;

    private NewHizbCounter() {
    }

    public record Segment(int fromIdx, int toIdx, LocalDate memorizedOn) {
    }

    /** A NEW entry whose level counts as memorized. */
    public record NewEntry(int fromIdx, int toIdx, LocalDate entryDate) {
    }

    /** Unrounded; callers round the total to one decimal. */
    public static double hizb(QuranStructure q, List<Segment> segments, List<NewEntry> entries,
                              LocalDate monthStart, LocalDate today) {
        double total = 0;
        for (Segment s : segments) {
            if (s.memorizedOn().isBefore(monthStart) || s.memorizedOn().isAfter(today)) {
                continue;
            }
            AyahRange seg = new AyahRange(s.fromIdx(), s.toIdx());
            RangeSet covered = RangeSet.empty();
            for (NewEntry e : entries) {
                if (e.entryDate().equals(s.memorizedOn())) {
                    covered = covered.union(new AyahRange(e.fromIdx(), e.toIdx()));
                }
            }
            total += covered.intersect(seg).weight(q) * HIZB_PER_QURAN;
        }
        return total;
    }
}
