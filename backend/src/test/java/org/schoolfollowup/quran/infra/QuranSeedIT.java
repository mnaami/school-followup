package org.schoolfollowup.quran.infra;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.within;

import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;

@SpringBootTest
@Import(TestcontainersConfiguration.class)
class QuranSeedIT {

    @Autowired
    JdbcTemplate jdbc;

    private int count(String sql) {
        return jdbc.queryForObject(sql, Integer.class);
    }

    @Test
    void seedsAyahs() {
        assertThat(count("select count(*) from ayah where riwaya='WARSH'")).isEqualTo(6214);
        assertThat(count("select count(*) from ayah where riwaya='HAFS'")).isEqualTo(6236);
    }

    @Test
    void seedsDivisions() {
        assertThat(count("select count(*) from division where riwaya='WARSH' and kind='THUMN'")).isEqualTo(480);
        assertThat(count("select count(*) from division where riwaya='HAFS' and kind='RUB'")).isEqualTo(240);
    }

    @Test
    void seedsSurahs() {
        assertThat(count("select count(*) from surah")).isEqualTo(114);
        assertThat(count("select ayah_count from riwaya_surah where riwaya='WARSH' and surah_no=2")).isEqualTo(285);
    }

    @Test
    void warshWeightsSumToOne() {
        Double sum = jdbc.queryForObject("select sum(weight) from ayah where riwaya='WARSH'", Double.class);
        assertThat(sum).isCloseTo(1.0, within(1e-9));
    }

    @Test
    void seedsJuzAndHizbForBothRiwayat() {
        for (String riwaya : new String[] {"WARSH", "HAFS"}) {
            assertThat(count("select count(*) from division where riwaya='" + riwaya + "' and kind='JUZ'"))
                .isEqualTo(30);
            assertThat(count("select count(*) from division where riwaya='" + riwaya + "' and kind='HIZB'"))
                .isEqualTo(60);
        }
    }

    @Test
    void hafsSurahTwoAndWeights() {
        assertThat(count("select ayah_count from riwaya_surah where riwaya='HAFS' and surah_no=2")).isEqualTo(286);
        Double sum = jdbc.queryForObject("select sum(weight) from ayah where riwaya='HAFS'", Double.class);
        assertThat(sum).isCloseTo(1.0, within(1e-9));
    }
}
