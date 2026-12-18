package org.schoolfollowup.quran.domain;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.within;

import java.util.List;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.quran.infra.QuranCsvLoader;
import org.springframework.core.io.DefaultResourceLoader;

class RangeSetTest {

    private static QuranStructure warsh;

    @BeforeAll
    static void load() {
        warsh = QuranCsvLoader.load(Riwaya.WARSH, new DefaultResourceLoader());
    }

    private static AyahRange r(int a, int b) {
        return new AyahRange(a, b);
    }

    @Test
    void adjacentRangesMerge() {
        assertThat(RangeSet.of(r(1, 5), r(6, 10)).ranges()).containsExactly(r(1, 10));
    }

    @Test
    void overlappingRangesMerge() {
        assertThat(RangeSet.of(r(1, 5), r(3, 8), r(20, 25)).ranges())
            .containsExactly(r(1, 8), r(20, 25));
    }

    @Test
    void unionIsOrderIndependent() {
        assertThat(RangeSet.of(r(20, 25), r(1, 5))).isEqualTo(RangeSet.of(r(1, 5), r(20, 25)));
        assertThat(RangeSet.of(r(1, 5)).union(RangeSet.of(r(6, 7))).ranges()).containsExactly(r(1, 7));
        assertThat(RangeSet.of(r(1, 5)).union(r(9, 9)).ranges()).containsExactly(r(1, 5), r(9, 9));
    }

    @Test
    void subtractSplits() {
        assertThat(RangeSet.of(r(1, 10)).subtract(r(4, 6)).ranges()).containsExactly(r(1, 3), r(7, 10));
    }

    @Test
    void subtractEdges() {
        assertThat(RangeSet.of(r(1, 10)).subtract(r(1, 10)).isEmpty()).isTrue();
        assertThat(RangeSet.of(r(1, 10)).subtract(r(11, 20))).isEqualTo(RangeSet.of(r(1, 10)));
    }

    @Test
    void intersect() {
        assertThat(RangeSet.of(r(1, 5), r(10, 15)).intersect(r(4, 11)).ranges())
            .containsExactly(r(4, 5), r(10, 11));
    }

    @Test
    void complementWithin() {
        assertThat(RangeSet.of(r(3, 4), r(8, 9)).complementWithin(r(1, 10)).ranges())
            .containsExactly(r(1, 2), r(5, 7), r(10, 10));
    }

    @Test
    void containsAll() {
        assertThat(RangeSet.of(r(1, 10)).containsAll(r(2, 9))).isTrue();
        assertThat(RangeSet.of(r(1, 5), r(7, 10)).containsAll(r(4, 8))).isFalse();
    }

    @Test
    void invalidRangesRejected() {
        assertThatThrownBy(() -> r(0, 3)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> r(5, 4)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> r(6200, 6215).requireWithin(warsh))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void weightOfWholeQuranIsOne() {
        assertThat(RangeSet.of(r(1, warsh.ayahCount())).weight(warsh)).isCloseTo(1.0, within(1e-9));
    }

    @Test
    void weightOfOneThumn() {
        Division d = warsh.divisions(DivisionKind.THUMN).get(0);
        assertThat(RangeSet.of(AyahRange.of(d)).weight(warsh)).isCloseTo(1.0 / 480, within(1e-12));
    }

    @Test
    void ayahCount() {
        assertThat(RangeSet.of(r(1, 5), r(10, 12)).ayahCount()).isEqualTo(8);
    }

    @Test
    void rangesViewIsUnmodifiable() {
        List<AyahRange> rs = RangeSet.of(r(1, 2)).ranges();
        assertThatThrownBy(() -> rs.add(r(5, 6))).isInstanceOf(UnsupportedOperationException.class);
    }

    @Test
    void weightRejectsRangeBeyondStructure() {
        assertThatThrownBy(() -> RangeSet.of(r(6200, 6215)).weight(warsh))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
