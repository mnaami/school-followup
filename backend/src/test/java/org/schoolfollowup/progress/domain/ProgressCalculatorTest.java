package org.schoolfollowup.progress.domain;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.within;
import static org.schoolfollowup.progress.domain.StateBuilderTest.DEC1;
import static org.schoolfollowup.progress.domain.StateBuilderTest.DEC10;
import static org.schoolfollowup.progress.domain.StateBuilderTest.GOOD;
import static org.schoolfollowup.progress.domain.StateBuilderTest.Q;
import static org.schoolfollowup.progress.domain.StateBuilderTest.WEAK;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranCsvLoader;
import org.schoolfollowup.roster.domain.Direction;
import org.schoolfollowup.roster.domain.TrackingUnit;
import org.springframework.core.io.DefaultResourceLoader;

class ProgressCalculatorTest {

    static final LocalDate TODAY = LocalDate.of(2026, 12, 19);
    static final UUID E1 = UUID.fromString("00000000-0000-0000-0000-000000000101");

    static SegmentState seg(int from, int to, LocalDate memorized, LocalDate revised, boolean weak) {
        return new SegmentState(from, to, memorized, revised, GOOD, weak, E1);
    }

    static Progress run(List<SegmentState> segs, Direction dir, TrackingUnit unit, AyahRange target,
                        LocalDate today, int interval) {
        return ProgressCalculator.compute(Q, segs, List.of(), dir, unit, target, today, interval);
    }

    static Progress next(List<SegmentState> segs, Direction dir, AyahRange target) {
        return run(segs, dir, TrackingUnit.SMALL, target, TODAY, 14);
    }

    @Test
    void percentOfWholeQuranIsOneWhenAllMemorized() {
        Progress p = run(List.of(seg(1, 6214, TODAY, null, false)), Direction.FORWARD, TrackingUnit.SMALL,
            new AyahRange(1, 7), TODAY, 14);
        assertThat(p.percent()).isEqualTo(1.0);
        assertThat(p.targetPercent()).isCloseTo(1.0, within(1e-9));
        assertThat(p.nextNew()).isNull();
        assertThat(p.needsRevision()).isEmpty();
    }

    @Test
    void emptyStateIsZeroWithNullTargetPercent() {
        Progress p = next(List.of(), Direction.FORWARD, null);
        assertThat(p.percent()).isZero();
        assertThat(p.targetPercent()).isNull();
        assertThat(p.reached()).isNull();
        assertThat(p.memorized().isEmpty()).isTrue();
    }

    @Test
    void percentIsWeightedBySmallDivision() {
        // thumn 1 = ayahs 1..22 = exactly 1/480 of the Quran
        Progress p = next(List.of(seg(1, 22, DEC1, null, false)), Direction.FORWARD, new AyahRange(1, 44));
        assertThat(p.percent()).isCloseTo(1.0 / 480, within(1e-12));
        assertThat(p.targetPercent()).isNotNull();
    }

    @Test
    void backwardSuggestsLastSmallDivisionFirst() {
        Progress p = next(List.of(), Direction.BACKWARD, null);
        assertThat(p.nextNew()).isEqualTo(new AyahRange(Q.indexOf(106, 1), 6214));
    }

    @Test
    void forwardSuggestsFirst() {
        assertThat(next(List.of(), Direction.FORWARD, null).nextNew()).isEqualTo(new AyahRange(1, 22));
    }

    @Test
    void suggestionSkipsMemorizedAndFillsGap() {
        // thumn 2 is 23..31: with 23..25 memorized the gap is 26..31
        assertThat(next(List.of(seg(1, 25, DEC1, null, false)), Direction.FORWARD, null).nextNew())
            .isEqualTo(new AyahRange(26, 31));
        // with 1..22 and 26..31 memorized the gap 23..25 comes before moving on
        assertThat(next(List.of(seg(1, 22, DEC1, null, false), seg(26, 31, DEC1, null, false)),
            Direction.FORWARD, null).nextNew()).isEqualTo(new AyahRange(23, 25));
    }

    @Test
    void backwardMovesDownwardButKeepsAyahOrderInside() {
        // thumn 480 = 6172..6214 (106:1), thumn 479 = 6134..6171 (100:9)
        Progress p = next(List.of(seg(6172, 6214, DEC1, null, false)), Direction.BACKWARD, null);
        assertThat(p.nextNew()).isEqualTo(new AyahRange(6134, 6171));
    }

    @Test
    void backwardInPartlyMemorizedLastDivisionSuggestsFirstGapInAyahOrder() {
        assertThat(next(List.of(seg(6172, 6192, DEC1, null, false)), Direction.BACKWARD, null).nextNew())
            .isEqualTo(new AyahRange(6193, 6214));
        assertThat(next(List.of(seg(6193, 6214, DEC1, null, false)), Direction.BACKWARD, null).nextNew())
            .isEqualTo(new AyahRange(6172, 6192));
    }

    @Test
    void suggestionClippedToTarget() {
        AyahRange target = new AyahRange(25, 32);
        assertThat(next(List.of(), Direction.FORWARD, target).nextNew()).isEqualTo(new AyahRange(25, 31));
        assertThat(next(List.of(seg(25, 31, DEC1, null, false)), Direction.FORWARD, target).nextNew())
            .isEqualTo(new AyahRange(32, 32));
        assertThat(next(List.of(), Direction.BACKWARD, target).nextNew().from()).isEqualTo(32);
        assertThat(next(List.of(seg(25, 32, DEC1, null, false)), Direction.FORWARD, target).nextNew()).isNull();
    }

    @Test
    void targetPercentIsMemorizedShareOfTarget() {
        Progress p = next(List.of(seg(1, 10, DEC1, null, false)), Direction.FORWARD, new AyahRange(1, 22));
        assertThat(p.targetPercent()).isCloseTo(
            RangeSetWeights.of(1, 10) / RangeSetWeights.of(1, 22), within(1e-12));
    }

    @Test
    void reachedIsNewestCountingNewEntry() {
        EntryEvent failed = StateBuilderTest.ev(3, EntryKind.NEW, 50, 60, DEC10, StateBuilderTest.at(DEC10),
            StateBuilderTest.FAIL, false, false);
        EntryEvent counted = StateBuilderTest.good(2, EntryKind.NEW, 23, 31, DEC1);
        Progress p = ProgressCalculator.compute(Q, List.of(), List.of(failed, counted), Direction.FORWARD,
            TrackingUnit.SMALL, null, TODAY, 14);
        assertThat(p.reached()).isEqualTo(new AyahRange(23, 31));
    }

    @Test
    void dueAfterInterval() {
        List<SegmentState> s = List.of(seg(1, 10, DEC1, null, false));
        assertThat(run(s, Direction.FORWARD, TrackingUnit.SMALL, null, DEC1.plusDays(14), 14).needsRevision())
            .isEmpty();
        List<RevisionItem> due = run(s, Direction.FORWARD, TrackingUnit.SMALL, null, DEC1.plusDays(15), 14)
            .needsRevision();
        assertThat(due).containsExactly(new RevisionItem(new AyahRange(1, 10), DEC1, false));
    }

    @Test
    void lastRevisedResetsTheClock() {
        List<SegmentState> s = List.of(seg(1, 10, DEC1, DEC10, false));
        assertThat(run(s, Direction.FORWARD, TrackingUnit.SMALL, null, TODAY, 14).needsRevision()).isEmpty();
    }

    @Test
    void weakComesFirst() {
        List<SegmentState> s = List.of(seg(1, 7, DEC1, null, false), seg(8, 20, DEC10, null, true));
        List<RevisionItem> items = run(s, Direction.FORWARD, TrackingUnit.SURAH, null, TODAY, 7).needsRevision();
        assertThat(items).containsExactly(
            new RevisionItem(new AyahRange(8, 20), DEC10, true),
            new RevisionItem(new AyahRange(1, 7), DEC1, false));
    }

    @Test
    void weakIsListedEvenWhenNotDue() {
        List<SegmentState> s = List.of(seg(1, 7, DEC10, null, true));
        assertThat(run(s, Direction.FORWARD, TrackingUnit.SURAH, null, TODAY, 30).needsRevision())
            .containsExactly(new RevisionItem(new AyahRange(1, 7), DEC10, true));
    }

    @Test
    void groupedByHizbUnit() {
        // hizb 1 = 1..81, hizb 2 starts at 2:75 = 82
        List<SegmentState> s = List.of(seg(70, 90, DEC1, null, false));
        assertThat(run(s, Direction.FORWARD, TrackingUnit.HIZB, null, TODAY, 14).needsRevision())
            .containsExactly(new RevisionItem(new AyahRange(70, 81), DEC1, false),
                new RevisionItem(new AyahRange(82, 90), DEC1, false));
        assertThat(run(s, Direction.FORWARD, TrackingUnit.JUZ, null, TODAY, 14).needsRevision())
            .containsExactly(new RevisionItem(new AyahRange(70, 90), DEC1, false));
        List<SegmentState> two = List.of(seg(1, 3, DEC1, null, false), seg(10, 12, DEC10, null, false));
        assertThat(run(two, Direction.FORWARD, TrackingUnit.SURAH, null, TODAY, 5).needsRevision())
            .containsExactly(new RevisionItem(new AyahRange(1, 3), DEC1, false),
                new RevisionItem(new AyahRange(10, 12), DEC10, false));
        assertThat(run(two, Direction.FORWARD, TrackingUnit.CUSTOM, null, TODAY, 5).needsRevision())
            .containsExactly(new RevisionItem(new AyahRange(1, 12), DEC1, false));
    }

    @Test
    void hizbMapHas60() {
        List<SegmentState> s = List.of(seg(1, 81, DEC10, null, false), seg(82, 90, DEC1, null, false));
        List<HizbStatus> h = run(s, Direction.FORWARD, TrackingUnit.HIZB, null, TODAY, 14).hizbs();
        assertThat(h).hasSize(60);
        assertThat(h.get(0).number()).isEqualTo(1);
        assertThat(h.get(59).number()).isEqualTo(60);
        assertThat(h.get(0)).isEqualTo(new HizbStatus(1, 1.0, false));
        assertThat(h.get(1).memorizedFraction()).isCloseTo(9.0 / 66, within(1e-12));
        assertThat(h.get(1).needsRevision()).isTrue();
        assertThat(h.get(2)).isEqualTo(new HizbStatus(3, 0.0, false));
    }

    @Test
    void hafsUsesRub() {
        QuranStructure hafs = QuranCsvLoader.load(Riwaya.HAFS, new DefaultResourceLoader());
        Progress p = ProgressCalculator.compute(hafs, List.of(), List.of(), Direction.FORWARD,
            TrackingUnit.SMALL, null, TODAY, 14);
        assertThat(p.nextNew()).isEqualTo(new AyahRange(1, 32));
        assertThat(p.hizbs()).hasSize(60);
    }

    /** Weight of an ayah range under the real Warsh structure, summed ayah by ayah. */
    static final class RangeSetWeights {
        static double of(int from, int to) {
            double w = 0;
            for (int i = from; i <= to; i++) {
                w += Q.weight(i);
            }
            return w;
        }
    }
}
