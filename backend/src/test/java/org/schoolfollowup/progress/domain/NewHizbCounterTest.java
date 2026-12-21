package org.schoolfollowup.progress.domain;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.within;

import java.time.LocalDate;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.quran.domain.Division;
import org.schoolfollowup.quran.domain.DivisionKind;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranCsvLoader;
import org.springframework.core.io.DefaultResourceLoader;

class NewHizbCounterTest {

    static final QuranStructure Q = QuranCsvLoader.load(Riwaya.HAFS, new DefaultResourceLoader());
    static final LocalDate T = LocalDate.of(2026, 12, 22);
    static final LocalDate MONTH = LocalDate.of(2026, 12, 1);
    static final LocalDate LAST_MONTH = LocalDate.of(2026, 11, 20);
    static final Division H2 = Q.divisions(DivisionKind.HIZB).get(1);

    static double hizb(List<NewHizbCounter.Segment> s, List<NewHizbCounter.NewEntry> e) {
        return NewHizbCounter.hizb(Q, s, e, MONTH, T);
    }

    @Test
    void wholeHizbIsOne() {
        LocalDate d = T.minusDays(1);
        assertThat(hizb(List.of(new NewHizbCounter.Segment(H2.startIdx(), H2.endIdx(), d)),
            List.of(new NewHizbCounter.NewEntry(H2.startIdx(), H2.endIdx(), d))))
            .isCloseTo(1.0, within(1e-9));
    }

    @Test
    void rememorizedRangeCountsZero() {
        assertThat(hizb(List.of(new NewHizbCounter.Segment(H2.startIdx(), H2.endIdx(), LAST_MONTH)),
            List.of(new NewHizbCounter.NewEntry(H2.startIdx(), H2.endIdx(), T.minusDays(1)))))
            .isZero();
    }

    @Test
    void baselineCountsZero() {
        assertThat(hizb(List.of(new NewHizbCounter.Segment(H2.startIdx(), H2.endIdx(), T.minusDays(2))), List.of()))
            .isZero();
    }

    @Test
    void onlyNewlyCoveredPart() {
        List<Division> rubs = Q.divisions(DivisionKind.RUB).stream()
            .filter(r -> r.startIdx() >= H2.startIdx() && r.endIdx() <= H2.endIdx()).toList();
        int mid = rubs.get(1).endIdx();
        LocalDate d = T.minusDays(1);
        double h = hizb(List.of(
                new NewHizbCounter.Segment(H2.startIdx(), mid, LAST_MONTH),
                new NewHizbCounter.Segment(mid + 1, H2.endIdx(), d)),
            List.of(new NewHizbCounter.NewEntry(H2.startIdx(), H2.endIdx(), d)));
        assertThat(rubs).hasSize(4);
        assertThat(h).isCloseTo(0.5, within(1e-9));
    }

    @Test
    void segmentsBeforeMonthStartIgnored() {
        LocalDate d = MONTH.minusDays(1);
        assertThat(hizb(List.of(new NewHizbCounter.Segment(H2.startIdx(), H2.endIdx(), d)),
            List.of(new NewHizbCounter.NewEntry(H2.startIdx(), H2.endIdx(), d)))).isZero();
    }
}
