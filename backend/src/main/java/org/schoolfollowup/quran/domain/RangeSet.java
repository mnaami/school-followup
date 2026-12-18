package org.schoolfollowup.quran.domain;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

/** Immutable set of ayah indexes stored as sorted, non-overlapping, non-adjacent ranges. */
public final class RangeSet {
    private static final RangeSet EMPTY = new RangeSet(List.of());

    private final List<AyahRange> ranges;

    private RangeSet(List<AyahRange> normalized) {
        this.ranges = List.copyOf(normalized);
    }

    public static RangeSet empty() {
        return EMPTY;
    }

    public static RangeSet of(AyahRange... rs) {
        return normalize(List.of(rs));
    }

    private static RangeSet normalize(List<AyahRange> input) {
        List<AyahRange> sorted = new ArrayList<>(input);
        sorted.sort(Comparator.comparingInt(AyahRange::from));
        List<AyahRange> out = new ArrayList<>();
        for (AyahRange r : sorted) {
            if (!out.isEmpty() && r.from() <= out.getLast().to() + 1) {
                AyahRange last = out.removeLast();
                out.add(new AyahRange(last.from(), Math.max(last.to(), r.to())));
            } else {
                out.add(r);
            }
        }
        return out.isEmpty() ? EMPTY : new RangeSet(out);
    }

    public RangeSet union(AyahRange r) {
        List<AyahRange> all = new ArrayList<>(ranges);
        all.add(r);
        return normalize(all);
    }

    public RangeSet union(RangeSet o) {
        List<AyahRange> all = new ArrayList<>(ranges);
        all.addAll(o.ranges);
        return normalize(all);
    }

    public RangeSet subtract(AyahRange r) {
        List<AyahRange> out = new ArrayList<>();
        for (AyahRange x : ranges) {
            if (x.to() < r.from() || x.from() > r.to()) {
                out.add(x);
                continue;
            }
            if (x.from() < r.from()) {
                out.add(new AyahRange(x.from(), r.from() - 1));
            }
            if (x.to() > r.to()) {
                out.add(new AyahRange(r.to() + 1, x.to()));
            }
        }
        return normalize(out);
    }

    public RangeSet intersect(AyahRange r) {
        List<AyahRange> out = new ArrayList<>();
        for (AyahRange x : ranges) {
            int from = Math.max(x.from(), r.from());
            int to = Math.min(x.to(), r.to());
            if (from <= to) {
                out.add(new AyahRange(from, to));
            }
        }
        return normalize(out);
    }

    public RangeSet complementWithin(AyahRange bounds) {
        return RangeSet.of(bounds).subtractAll(this);
    }

    private RangeSet subtractAll(RangeSet o) {
        RangeSet result = this;
        for (AyahRange r : o.ranges) {
            result = result.subtract(r);
        }
        return result;
    }

    public boolean containsAll(AyahRange r) {
        for (AyahRange x : ranges) {
            if (x.from() <= r.from() && x.to() >= r.to()) {
                return true;
            }
        }
        return false;
    }

    public int ayahCount() {
        int n = 0;
        for (AyahRange r : ranges) {
            n += r.length();
        }
        return n;
    }

    public double weight(QuranStructure q) {
        double w = 0;
        for (AyahRange r : ranges) {
            r.requireWithin(q);
            for (int i = r.from(); i <= r.to(); i++) {
                w += q.weight(i);
            }
        }
        return w;
    }

    public List<AyahRange> ranges() {
        return ranges;
    }

    public boolean isEmpty() {
        return ranges.isEmpty();
    }

    @Override
    public boolean equals(Object o) {
        return o instanceof RangeSet other && ranges.equals(other.ranges);
    }

    @Override
    public int hashCode() {
        return ranges.hashCode();
    }

    @Override
    public String toString() {
        return "RangeSet" + ranges;
    }
}
