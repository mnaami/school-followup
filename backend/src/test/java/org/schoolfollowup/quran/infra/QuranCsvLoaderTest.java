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

    private static String loadWithDivisions(String divisions) throws IOException {
        try {
            load(read("quran/surahs.csv"), read("quran/warsh/surah_ayahs.csv"), divisions);
            return "";
        } catch (QuranDataException e) {
            return e.getMessage();
        }
    }

    @Test
    void rejectsJuzThatIsNotAHizbStart() throws IOException {
        String d = read("quran/warsh/divisions.csv");
        String broken = d.replace("JUZ,2,2,141", "JUZ,2,2,142");
        assertThat(broken).isNotEqualTo(d);
        assertThat(loadWithDivisions(broken)).contains("JUZ");
    }

    @Test
    void rejectsOutOfOrderStarts() throws IOException {
        String d = read("quran/warsh/divisions.csv");
        String broken = d.replace("THUMN,100,5,108", "THUMN,100,5,113").replace("THUMN,101,5,113", "THUMN,101,5,108");
        assertThat(broken).isNotEqualTo(d);
        assertThat(loadWithDivisions(broken)).contains("THUMN");
    }

    @Test
    void rejectsDivisionKindNotDefinedForRiwaya() throws IOException {
        String d = read("quran/warsh/divisions.csv");
        String broken = d.stripTrailing() + "\nRUB,1,1,1\n";
        assertThat(loadWithDivisions(broken)).contains("RUB");
    }

    @Test
    void parsesKindCaseInsensitively() throws IOException {
        String d = read("quran/warsh/divisions.csv");
        QuranStructure q = load(read("quran/surahs.csv"), read("quran/warsh/surah_ayahs.csv"),
            d.replace("THUMN,", "thumn,"));
        assertThat(q.divisions(DivisionKind.THUMN)).hasSize(480);
    }
}
