package org.schoolfollowup.quran.domain;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.within;

import org.junit.jupiter.api.Test;
import org.schoolfollowup.quran.infra.QuranCsvLoader;
import org.springframework.core.io.DefaultResourceLoader;

class QuranStructureTest {

    private static final DefaultResourceLoader RL = new DefaultResourceLoader();
    private final QuranStructure warsh = QuranCsvLoader.load(Riwaya.WARSH, RL);
    private final QuranStructure hafs = QuranCsvLoader.load(Riwaya.HAFS, RL);

    @Test
    void warshTotals() {
        assertThat(warsh.ayahCount()).isEqualTo(6214);
        assertThat(warsh.surah(1).ayahCount()).isEqualTo(7);
        assertThat(warsh.surah(2).ayahCount()).isEqualTo(285);
        assertThat(warsh.divisions(DivisionKind.THUMN)).hasSize(480);
    }

    @Test
    void hafsTotals() {
        assertThat(hafs.ayahCount()).isEqualTo(6236);
        assertThat(hafs.surah(2).ayahCount()).isEqualTo(286);
        assertThat(hafs.divisions(DivisionKind.RUB)).hasSize(240);
    }

    @Test
    void indexRoundTrip() {
        for (QuranStructure q : new QuranStructure[] {warsh, hafs}) {
            for (int idx = 1; idx <= q.ayahCount(); idx++) {
                AyahRef ref = q.refOf(idx);
                assertThat(q.indexOf(ref.surah(), ref.ayah())).isEqualTo(idx);
            }
        }
    }

    @Test
    void hafsKnownAnchors() {
        assertThat(hafs.divisions(DivisionKind.JUZ).get(1).startIdx()).isEqualTo(hafs.indexOf(2, 142));
        assertThat(hafs.divisions(DivisionKind.JUZ).get(29).startIdx()).isEqualTo(hafs.indexOf(78, 1));
        assertThat(hafs.refOf(6236)).isEqualTo(new AyahRef(114, 6));
    }

    @Test
    void warshJuz30StartsAtAnNaba() {
        assertThat(warsh.divisions(DivisionKind.JUZ).get(29).startIdx()).isEqualTo(warsh.indexOf(78, 1));
    }

    @Test
    void boundaryDivisions() {
        for (QuranStructure q : new QuranStructure[] {warsh, hafs}) {
            assertThat(q.divisionContaining(DivisionKind.JUZ, 1).number()).isEqualTo(1);
            assertThat(q.divisionContaining(DivisionKind.JUZ, q.ayahCount()).number()).isEqualTo(30);
        }
    }

    @Test
    void weightsSumToOne() {
        for (QuranStructure q : new QuranStructure[] {warsh, hafs}) {
            double sum = 0;
            for (int i = 1; i <= q.ayahCount(); i++) {
                sum += q.weight(i);
            }
            assertThat(sum).isCloseTo(1.0, within(1e-9));
        }
    }

    @Test
    void smallDivisionsWeighEqually() {
        for (QuranStructure q : new QuranStructure[] {warsh, hafs}) {
            DivisionKind small = q.riwaya().smallDivision();
            var divs = q.divisions(small);
            for (Division d : divs) {
                double sum = 0;
                for (int i = d.startIdx(); i <= d.endIdx(); i++) {
                    sum += q.weight(i);
                }
                assertThat(sum).isCloseTo(1.0 / divs.size(), within(1e-12));
            }
        }
    }

    @Test
    void rejectsOutOfRange() {
        assertThatThrownBy(() -> warsh.refOf(0)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> warsh.refOf(warsh.ayahCount() + 1)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> warsh.indexOf(1, 8)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> warsh.divisions(DivisionKind.RUB)).isInstanceOf(IllegalArgumentException.class);
    }
}
