package org.schoolfollowup.quran.infra;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.io.IOException;
import java.io.StringReader;
import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.quran.domain.DivisionKind;
import org.schoolfollowup.quran.domain.QuranDataException;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.springframework.core.io.ClassPathResource;

class QuranCsvLoaderTest {

    private static String read(String path) throws IOException {
        return new ClassPathResource(path).getContentAsString(StandardCharsets.UTF_8);
    }

    private static QuranStructure load(String surahs, String ayahs, String divisions) {
        return QuranCsvLoader.load(Riwaya.WARSH, new StringReader(surahs), new StringReader(ayahs),
            new StringReader(divisions));
    }

    @Test
    void toleratesBomCrlfAndTrailingBlankLine() throws IOException {
        String s = read("quran/surahs.csv");
        String a = read("quran/warsh/surah_ayahs.csv");
        String d = read("quran/warsh/divisions.csv");
        QuranStructure plain = load(s, a, d);
        QuranStructure messy = load(messy(s), messy(a), messy(d));
        assertThat(messy.surahs()).isEqualTo(plain.surahs());
        for (DivisionKind k : new DivisionKind[] {DivisionKind.JUZ, DivisionKind.HIZB, DivisionKind.THUMN}) {
            assertThat(messy.divisions(k)).isEqualTo(plain.divisions(k));
        }
    }

    private static String messy(String text) {
        return "\uFEFF" + text.replace("\r\n", "\n").replace("\n", "\r\n") + "\r\n\r\n";
    }

    @Test
    void rejectsGapInDivisions() throws IOException {
        String d = read("quran/warsh/divisions.csv");
        String broken = d.replaceFirst("(?m)^THUMN,100,.*\\R", "");
        assertThat(broken).isNotEqualTo(d);
        assertThatThrownBy(() -> load(read("quran/surahs.csv"), read("quran/warsh/surah_ayahs.csv"), broken))
            .isInstanceOf(QuranDataException.class)
            .hasMessageContaining("THUMN");
    }

    @Test
    void rejectsWrongTotal() throws IOException {
        String a = read("quran/warsh/surah_ayahs.csv");
        String broken = a.replaceFirst("(?m)^1,7\\b", "1,8");
        assertThat(broken).isNotEqualTo(a);
        assertThatThrownBy(() -> load(read("quran/surahs.csv"), broken, read("quran/warsh/divisions.csv")))
            .isInstanceOf(QuranDataException.class)
            .hasMessageContaining("6214");
    }
}
