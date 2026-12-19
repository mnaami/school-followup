package org.schoolfollowup.progress.domain;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.quran.domain.Division;
import org.schoolfollowup.quran.domain.DivisionKind;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.RangeSet;
import org.schoolfollowup.quran.domain.SurahInfo;
import org.schoolfollowup.roster.domain.Direction;
import org.schoolfollowup.roster.domain.TrackingUnit;

/** Derives progress, the next range to memorize and the revision list from replayed state. */
public final class ProgressCalculator {

    private ProgressCalculator() {
    }

    public static Progress compute(QuranStructure q, List<SegmentState> segs, List<EntryEvent> newestNewFirst,
                                   Direction dir, TrackingUnit unit, AyahRange target, LocalDate today,
                                   int revisionIntervalDays) {
        RangeSet memorized = memorizedSet(segs);
        double percent = memorized.ayahCount() == q.ayahCount()
            ? 1.0 : Math.min(1.0, Math.max(0.0, memorized.weight(q)));
        Double targetPercent = null;
        if (target != null) {
            target.requireWithin(q);
            targetPercent = memorized.intersect(target).weight(q) / RangeSet.of(target).weight(q);
        }
        AyahRange reached = null;
        for (EntryEvent e : newestNewFirst) {
            if (e.countsAsMemorized()) {
                reached = new AyahRange(e.fromIdx(), e.toIdx());
                break;
            }
        }
        List<SegmentState> needing = new ArrayList<>();
        for (SegmentState s : segs) {
            if (s.lastFlagsRevision() || ChronoUnit.DAYS.between(since(s), today) > revisionIntervalDays) {
                needing.add(s);
            }
        }
        return new Progress(memorized, percent, targetPercent, reached, nextNew(q, memorized, dir, target),
            revisionItems(q, needing, unit), hizbs(q, memorized, needing));
    }

    private static RangeSet memorizedSet(List<SegmentState> segs) {
        AyahRange[] ranges = new AyahRange[segs.size()];
        for (int i = 0; i < ranges.length; i++) {
            ranges[i] = new AyahRange(segs.get(i).fromIdx(), segs.get(i).toIdx());
        }
        return RangeSet.of(ranges);
    }

    private static LocalDate since(SegmentState s) {
        return s.lastRevisedOn() != null ? s.lastRevisedOn() : s.memorizedOn();
    }

    private static AyahRange nextNew(QuranStructure q, RangeSet memorized, Direction dir, AyahRange target) {
        List<Division> small = q.divisions(q.riwaya().smallDivision());
        int size = small.size();
        for (int k = 0; k < size; k++) {
            Division d = small.get(dir == Direction.FORWARD ? k : size - 1 - k);
            AyahRange region = AyahRange.of(d);
            if (target != null) {
                int from = Math.max(region.from(), target.from());
                int to = Math.min(region.to(), target.to());
                if (from > to) {
                    continue;
                }
                region = new AyahRange(from, to);
            }
            List<AyahRange> gaps = memorized.complementWithin(region).ranges();
            if (!gaps.isEmpty()) {
                return gaps.getFirst();
            }
        }
        return null;
    }

    private static List<int[]> unitBounds(QuranStructure q, TrackingUnit unit) {
        List<int[]> bounds = new ArrayList<>();
        if (unit == TrackingUnit.SURAH) {
            for (SurahInfo s : q.surahs()) {
                bounds.add(new int[] {s.firstIdx(), s.firstIdx() + s.ayahCount() - 1});
            }
            return bounds;
        }
        DivisionKind kind = switch (unit) {
            case JUZ -> DivisionKind.JUZ;
            case HIZB -> DivisionKind.HIZB;
            default -> q.riwaya().smallDivision();
        };
        for (Division d : q.divisions(kind)) {
            bounds.add(new int[] {d.startIdx(), d.endIdx()});
        }
        return bounds;
    }

    private static int unitIndexOf(List<int[]> bounds, int idx) {
        int lo = 0;
        int hi = bounds.size() - 1;
        while (lo < hi) {
            int mid = (lo + hi + 1) >>> 1;
            if (bounds.get(mid)[0] <= idx) {
                lo = mid;
            } else {
                hi = mid - 1;
            }
        }
        return lo;
    }

    private static List<RevisionItem> revisionItems(QuranStructure q, List<SegmentState> needing,
                                                    TrackingUnit unit) {
        List<int[]> bounds = unitBounds(q, unit);
        Map<Integer, int[]> span = new LinkedHashMap<>();
        Map<Integer, LocalDate> sinceByUnit = new LinkedHashMap<>();
        Map<Integer, Boolean> weakByUnit = new LinkedHashMap<>();
        for (SegmentState s : needing) {
            for (int u = unitIndexOf(bounds, s.fromIdx()); u < bounds.size() && bounds.get(u)[0] <= s.toIdx(); u++) {
                int from = Math.max(s.fromIdx(), bounds.get(u)[0]);
                int to = Math.min(s.toIdx(), bounds.get(u)[1]);
                span.merge(u, new int[] {from, to}, (a, b) -> new int[] {Math.min(a[0], b[0]), Math.max(a[1], b[1])});
                sinceByUnit.merge(u, since(s), (a, b) -> a.isBefore(b) ? a : b);
                weakByUnit.merge(u, s.lastFlagsRevision(), Boolean::logicalOr);
            }
        }
        List<RevisionItem> items = new ArrayList<>();
        for (Map.Entry<Integer, int[]> e : span.entrySet()) {
            items.add(new RevisionItem(new AyahRange(e.getValue()[0], e.getValue()[1]),
                sinceByUnit.get(e.getKey()), weakByUnit.get(e.getKey())));
        }
        items.sort(Comparator.comparing((RevisionItem r) -> !r.weak())
            .thenComparing(RevisionItem::since)
            .thenComparingInt(r -> r.range().from()));
        return items;
    }

    private static List<HizbStatus> hizbs(QuranStructure q, RangeSet memorized, List<SegmentState> needing) {
        List<HizbStatus> out = new ArrayList<>();
        for (Division d : q.divisions(DivisionKind.HIZB)) {
            double fraction = (double) memorized.intersect(AyahRange.of(d)).ayahCount() / d.ayahCount();
            boolean needs = false;
            for (SegmentState s : needing) {
                if (s.fromIdx() <= d.endIdx() && s.toIdx() >= d.startIdx()) {
                    needs = true;
                    break;
                }
            }
            out.add(new HizbStatus(d.number(), fraction, needs));
        }
        return out;
    }
}
