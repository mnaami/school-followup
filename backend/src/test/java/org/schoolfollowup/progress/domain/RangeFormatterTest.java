package org.schoolfollowup.progress.domain;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranCsvLoader;
import org.schoolfollowup.roster.domain.TrackingUnit;
import org.springframework.core.io.DefaultResourceLoader;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

class RangeFormatterTest {

    private static final Path FIXTURE = Path.of("../fixtures/range-format.json");
    private static final Map<Riwaya, QuranStructure> STRUCTURES = new EnumMap<>(Riwaya.class);

    static {
        DefaultResourceLoader loader = new DefaultResourceLoader();
        for (Riwaya r : Riwaya.values()) {
            STRUCTURES.put(r, QuranCsvLoader.load(r, loader));
        }
    }

    record Case(String riwaya, String unit, int fromIdx, int toIdx, String expected, String expectedEn, String note) {
        @Override
        public String toString() {
            return riwaya + " " + unit + " " + fromIdx + ".." + toIdx + " (" + note + ")";
        }
    }

    static Stream<Case> cases() throws IOException {
        if (!Files.exists(FIXTURE)) {
            throw new IllegalStateException("Missing shared fixture " + FIXTURE.toAbsolutePath()
                + " (tests must run with working directory backend/)");
        }
        JsonNode root = new ObjectMapper().readTree(Files.readString(FIXTURE));
        return root.valueStream().map(n -> new Case(n.get("riwaya").asString(), n.get("unit").asString(),
            n.get("fromIdx").asInt(), n.get("toIdx").asInt(), n.get("expected").asString(),
            n.get("expectedEn").asString(), n.get("note").asString()));
    }

    @ParameterizedTest
    @MethodSource("cases")
    void formatsFixtureRow(Case c) {
        QuranStructure q = STRUCTURES.get(Riwaya.valueOf(c.riwaya()));
        TrackingUnit unit = TrackingUnit.valueOf(c.unit());
        AyahRange range = new AyahRange(c.fromIdx(), c.toIdx());
        assertThat(RangeFormatter.format(q, unit, range, AppLanguage.AR)).isEqualTo(c.expected());
        assertThat(RangeFormatter.format(q, unit, range, AppLanguage.EN)).isEqualTo(c.expectedEn());
    }

    @Test
    void fixtureCoversEveryUnitAndRiwaya() throws IOException {
        List<Case> all = cases().toList();
        for (TrackingUnit u : TrackingUnit.values()) {
            assertThat(all).anyMatch(c -> c.unit().equals(u.name()));
        }
        for (Riwaya r : Riwaya.values()) {
            assertThat(all).anyMatch(c -> c.riwaya().equals(r.name()));
        }
    }

    @Test
    void rejectsRangeBeyondAyahCount() {
        QuranStructure q = STRUCTURES.get(Riwaya.WARSH);
        assertThatThrownBy(() -> RangeFormatter.format(q, TrackingUnit.SURAH, new AyahRange(1, q.ayahCount() + 1),
            AppLanguage.AR))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
