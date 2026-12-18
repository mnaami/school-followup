package org.schoolfollowup.quran.domain;

import java.util.Collections;
import java.util.EnumMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

public final class QuranStructure {

    private final Riwaya riwaya;
    private final List<SurahInfo> surahs;
    private final Map<DivisionKind, List<Division>> divisions;
    private final int ayahCount;
    private final int[] surahOfIdx;
    private final int[] ayahOfIdx;
    private final double[] weights;

    /** Builds and validates a structure; the only way to create one (used by the loader). */
    public static QuranStructure of(Riwaya riwaya, List<SurahInfo> surahs,
                                    Map<DivisionKind, List<Division>> divisions) {
        QuranStructure structure = new QuranStructure(riwaya, surahs, divisions);
        structure.validate();
        return structure;
    }

    private QuranStructure(Riwaya riwaya, List<SurahInfo> surahs, Map<DivisionKind, List<Division>> divisions) {
        this.riwaya = riwaya;
        this.surahs = List.copyOf(surahs);
        EnumMap<DivisionKind, List<Division>> copy = new EnumMap<>(DivisionKind.class);
        divisions.forEach((k, v) -> copy.put(k, List.copyOf(v)));
        this.divisions = Collections.unmodifiableMap(copy);
        int total = this.surahs.stream().mapToInt(SurahInfo::ayahCount).sum();
        this.ayahCount = total;
        this.surahOfIdx = new int[total + 1];
        this.ayahOfIdx = new int[total + 1];
        for (SurahInfo s : this.surahs) {
            for (int a = 1; a <= s.ayahCount(); a++) {
                int idx = s.firstIdx() + a - 1;
                if (idx >= 1 && idx <= total) {
                    surahOfIdx[idx] = s.number();
                    ayahOfIdx[idx] = a;
                }
            }
        }
        this.weights = new double[total + 1];
        List<Division> small = this.divisions.get(riwaya.smallDivision());
        if (small != null) {
            double unit = 1.0 / small.size();
            for (Division d : small) {
                double w = unit / d.ayahCount();
                for (int i = Math.max(1, d.startIdx()); i <= Math.min(total, d.endIdx()); i++) {
                    weights[i] = w;
                }
            }
        }
    }

    public Riwaya riwaya() {
        return riwaya;
    }

    public int ayahCount() {
        return ayahCount;
    }

    public List<SurahInfo> surahs() {
        return surahs;
    }

    public SurahInfo surah(int number) {
        if (number < 1 || number > surahs.size()) {
            throw new IllegalArgumentException("No such surah: " + number);
        }
        return surahs.get(number - 1);
    }

    public int indexOf(int surah, int ayah) {
        if (surah < 1 || surah > surahs.size()) {
            throw new IllegalArgumentException("No such surah: " + surah);
        }
        SurahInfo s = surahs.get(surah - 1);
        if (ayah < 1 || ayah > s.ayahCount()) {
            throw new IllegalArgumentException("No such ayah: " + surah + ":" + ayah);
        }
        return s.firstIdx() + ayah - 1;
    }

    public AyahRef refOf(int idx) {
        checkIdx(idx);
        return new AyahRef(surahOfIdx[idx], ayahOfIdx[idx]);
    }

    public List<Division> divisions(DivisionKind kind) {
        List<Division> list = divisions.get(kind);
        if (list == null) {
            throw new IllegalArgumentException("Division kind " + kind + " is not defined for " + riwaya);
        }
        return list;
    }

    public Division divisionContaining(DivisionKind kind, int idx) {
        checkIdx(idx);
        List<Division> list = divisions(kind);
        int lo = 0;
        int hi = list.size() - 1;
        while (lo < hi) {
            int mid = (lo + hi + 1) >>> 1;
            if (list.get(mid).startIdx() <= idx) {
                lo = mid;
            } else {
                hi = mid - 1;
            }
        }
        return list.get(lo);
    }

    public double weight(int idx) {
        checkIdx(idx);
        return weights[idx];
    }

    private void checkIdx(int idx) {
        if (idx < 1 || idx > ayahCount) {
            throw new IllegalArgumentException("Ayah index out of range 1.." + ayahCount + ": " + idx);
        }
    }

    /** Throws {@link QuranDataException} describing the first broken invariant. */
    void validate() {
        if (surahs.size() != 114) {
            throw new QuranDataException(riwaya + ": expected 114 surahs but found " + surahs.size());
        }
        for (int i = 0; i < surahs.size(); i++) {
            if (surahs.get(i).number() != i + 1) {
                throw new QuranDataException(riwaya + ": surahs out of order at position " + (i + 1));
            }
        }
        if (ayahCount != riwaya.expectedAyahCount()) {
            throw new QuranDataException(riwaya + ": ayah counts sum to " + ayahCount
                + " but expected " + riwaya.expectedAyahCount());
        }
        for (DivisionKind kind : divisions.keySet()) {
            if (!requiredKinds().contains(kind)) {
                throw new QuranDataException(riwaya + ": division kind " + kind + " is not defined for " + riwaya);
            }
        }
        for (DivisionKind kind : requiredKinds()) {
            List<Division> list = divisions.get(kind);
            if (list == null || list.size() != kind.expectedCount()) {
                throw new QuranDataException(riwaya + ": expected " + kind.expectedCount() + " " + kind
                    + " divisions but found " + (list == null ? 0 : list.size()));
            }
            int expectedStart = 1;
            for (int i = 0; i < list.size(); i++) {
                Division d = list.get(i);
                if (d.number() != i + 1) {
                    throw new QuranDataException(riwaya + ": " + kind + " numbered " + d.number()
                        + " at position " + (i + 1));
                }
                if (d.startIdx() != expectedStart) {
                    throw new QuranDataException(riwaya + ": " + kind + " " + d.number()
                        + " starts at index " + d.startIdx() + " but expected " + expectedStart
                        + " (gap or overlap)");
                }
                if (d.endIdx() < d.startIdx()) {
                    throw new QuranDataException(riwaya + ": " + kind + " " + d.number() + " is empty");
                }
                expectedStart = d.endIdx() + 1;
            }
            if (expectedStart != ayahCount + 1) {
                throw new QuranDataException(riwaya + ": " + kind + " divisions do not end at the last ayah");
            }
        }
        requireNested(DivisionKind.JUZ, DivisionKind.HIZB);
        requireNested(DivisionKind.HIZB, riwaya.smallDivision());
    }

    private List<DivisionKind> requiredKinds() {
        return List.of(DivisionKind.JUZ, DivisionKind.HIZB, riwaya.smallDivision());
    }

    private void requireNested(DivisionKind outer, DivisionKind inner) {
        Set<Integer> innerStarts = new HashSet<>();
        divisions.get(inner).forEach(d -> innerStarts.add(d.startIdx()));
        for (Division d : divisions.get(outer)) {
            if (!innerStarts.contains(d.startIdx())) {
                throw new QuranDataException(riwaya + ": " + outer + " " + d.number()
                    + " start is not a " + inner + " start");
            }
        }
    }
}
