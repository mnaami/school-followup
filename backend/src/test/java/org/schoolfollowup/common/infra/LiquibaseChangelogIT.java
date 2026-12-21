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
        assertThat(ids).containsExactly("001-quran-reference", "002-seed-quran-reference", "003-identity", "004-tenancy", "005-roster", "006-roster-indexes", "007-sessions", "008-entry-lookup-index", "009-session-tombstones", "010-parents", "011-parent-invitation-relation", "012-notifications", "013-refresh-grace", "014-prayer-settings", "015-class-slot");
    }

    @Test
    void parentTablesAndInvitationChecks() {
        assertThat(jdbc.queryForObject("select to_regclass('public.parent_student')::text", String.class))
            .isEqualTo("parent_student");
        assertThat(jdbc.queryForObject("select to_regclass('public.invitation_student')::text", String.class))
            .isEqualTo("invitation_student");
        assertThat(jdbc.queryForObject("select to_regclass('public.parent_student_student_idx')::text", String.class))
            .isEqualTo("parent_student_student_idx");
        List<String> checks = jdbc.queryForList("select pg_get_constraintdef(oid) from pg_constraint"
            + " where conrelid = 'invitation'::regclass and contype = 'c'", String.class);
        assertThat(String.join("\n", checks)).contains("'PARENT'").doesNotContain("'GUARDIAN'");
    }

    @Test
    void invitationRelationLivesOnEachStudent() {
        String columns = "select is_nullable from information_schema.columns"
            + " where table_schema = 'public' and table_name = ? and column_name = 'relation'";
        assertThat(jdbc.queryForList(columns, String.class, "invitation_student")).containsExactly("NO");
        assertThat(jdbc.queryForList(columns, String.class, "invitation")).isEmpty();
        List<String> checks = jdbc.queryForList("select pg_get_constraintdef(oid) from pg_constraint"
            + " where conrelid = 'invitation_student'::regclass and contype = 'c'", String.class);
        assertThat(String.join("\n", checks)).contains("'FATHER'").contains("'MOTHER'").contains("'GUARDIAN'");
    }

    @Test
    void noFlywayHistory() {
        String reg = jdbc.queryForObject("select to_regclass('public.flyway_schema_history')::text", String.class);
        assertThat(reg).isNull();
    }
}
