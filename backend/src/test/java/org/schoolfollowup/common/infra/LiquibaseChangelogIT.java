package org.schoolfollowup.common.infra;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;

@SpringBootTest
@Import(TestcontainersConfiguration.class)
class LiquibaseChangelogIT {

    @Autowired
    JdbcTemplate jdbc;

    @Test
    void allChangesetsApplied() {
        List<String> ids = jdbc.queryForList("select id from databasechangelog order by orderexecuted", String.class);
        assertThat(ids).containsExactly("001-quran-reference", "002-seed-quran-reference", "003-identity", "004-tenancy", "005-roster", "006-roster-indexes", "007-sessions", "008-entry-lookup-index", "009-session-tombstones");
    }

    @Test
    void noFlywayHistory() {
        String reg = jdbc.queryForObject("select to_regclass('public.flyway_schema_history')::text", String.class);
        assertThat(reg).isNull();
    }
}
