package org.schoolfollowup.quran.domain;

/** Inclusive range of 1-based global ayah indexes. */
public record AyahRange(int from, int to) {
    public AyahRange {
        if (from < 1 || to < from) {
            throw new IllegalArgumentException("Invalid ayah range: " + from + ".." + to);
        }
    }

    public int length() {
        return to - from + 1;
    }

    public boolean contains(int idx) {
        return idx >= from && idx <= to;
    }

    public void requireWithin(QuranStructure q) {
        if (to > q.ayahCount()) {
            throw new IllegalArgumentException(
                "Ayah range " + from + ".." + to + " exceeds ayah count " + q.ayahCount());
        }
    }

    public static AyahRange of(Division d) {
        return new AyahRange(d.startIdx(), d.endIdx());
    }
}
