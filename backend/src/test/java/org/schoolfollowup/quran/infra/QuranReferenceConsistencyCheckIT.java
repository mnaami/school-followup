package org.schoolfollowup.quran.infra;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;

@SpringBootTest
@Import(TestcontainersConfiguration.class)
class QuranReferenceConsistencyCheckIT {

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    QuranReference reference;

    @Test
    void seededDataIsConsistent() {
        assertThatCode(() -> new QuranReferenceConsistencyCheck(jdbc, reference).check()).doesNotThrowAnyException();
    }

    @Test
    void tamperedDivisionFailsNamingKindAndNumber() {
        var check = new QuranReferenceConsistencyCheck(jdbc, reference);
        String where = "where riwaya='WARSH' and kind='THUMN' and number=10";
        jdbc.update("update division set start_idx = start_idx + 1 " + where);
        try {
            assertThatThrownBy(check::check)
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("WARSH")
                .hasMessageContaining("THUMN 10");
        } finally {
            jdbc.update("update division set start_idx = start_idx - 1 " + where);
        }
        assertThatCode(check::check).doesNotThrowAnyException();
    }

    @Test
    void tamperedWeightFailsNamingDivision() {
        var check = new QuranReferenceConsistencyCheck(jdbc, reference);
        Double original = jdbc.queryForObject(
            "select weight from ayah where riwaya='HAFS' and idx=1", Double.class);
        jdbc.update("update ayah set weight = weight * 2 where riwaya='HAFS' and idx=1");
        try {
            assertThatThrownBy(check::check)
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("HAFS")
                .hasMessageContaining("RUB 1 weight");
        } finally {
            jdbc.update("update ayah set weight = ? where riwaya='HAFS' and idx=1", original);
        }
        assertThat(original).isPositive();
        assertThatCode(check::check).doesNotThrowAnyException();
    }
}
