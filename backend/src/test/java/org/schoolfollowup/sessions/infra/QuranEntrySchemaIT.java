package org.schoolfollowup.sessions.infra;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.sessions.domain.BuiltInSubjects;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;

@SpringBootTest
@Import(TestcontainersConfiguration.class)
class QuranEntrySchemaIT {

    @Autowired
    JdbcTemplate jdbc;

    private static final String INSERT = "insert into quran_entry (id, institution_id, student_id, session_id, kind, riwaya,"
        + " from_idx, to_idx, rating_level_id, entry_date, recorded_by, recorded_at)"
        + " values (?, ?, ?, ?, ?, 'WARSH', 1, 5, ?, current_date, ?, now())";

    @Test
    void kindSessionAndRatingMustAgree() {
        UUID user = UUID.randomUUID();
        UUID inst = UUID.randomUUID();
        UUID student = UUID.randomUUID();
        UUID cls = UUID.randomUUID();
        UUID session = UUID.randomUUID();
        UUID level = UUID.randomUUID();
        jdbc.update("insert into app_user (id, email, display_name, created_at) values (?, ?, 'T', now())", user,
            "schema-" + user + "@example.com");
        jdbc.update("insert into institution (id, name, kind, timezone, default_riwaya, revision_interval_days, created_by,"
            + " created_at) values (?, 'I', 'MOSQUE', 'Africa/Algiers', 'WARSH', 14, ?, now())", inst, user);
        jdbc.update("insert into student (id, institution_id, first_name, last_name, gender, created_at)"
            + " values (?, ?, 'A', 'B', 'MALE', now())", student, inst);
        jdbc.update("insert into class_group (id, institution_id, name) values (?, ?, 'C')", cls, inst);
        jdbc.update("insert into rating_scale_level (id, institution_id, rank, label_ar, counts_as_memorized,"
            + " flags_revision, color) values (?, ?, 1, 'x', true, false, '#112233')", level, inst);
        jdbc.update("insert into session (id, institution_id, class_id, subject_id, teacher_id, date, created_at, updated_at)"
            + " values (?, ?, ?, ?, ?, current_date, now(), now())", session, inst, cls, BuiltInSubjects.QURAN_ID, user);

        assertThatThrownBy(() -> jdbc.update(INSERT, UUID.randomUUID(), inst, student, null, "NEW", level, user))
            .as("NEW without session").isInstanceOf(DataIntegrityViolationException.class);
        assertThatThrownBy(() -> jdbc.update(INSERT, UUID.randomUUID(), inst, student, session, "NEW", null, user))
            .as("NEW without rating").isInstanceOf(DataIntegrityViolationException.class);
        assertThatThrownBy(() -> jdbc.update(INSERT, UUID.randomUUID(), inst, student, session, "BASELINE", null, user))
            .as("BASELINE with session").isInstanceOf(DataIntegrityViolationException.class);
        assertThatThrownBy(() -> jdbc.update(INSERT, UUID.randomUUID(), inst, student, null, "BASELINE", level, user))
            .as("BASELINE with rating").isInstanceOf(DataIntegrityViolationException.class);

        assertThat(jdbc.update(INSERT, UUID.randomUUID(), inst, student, null, "BASELINE", null, user)).isEqualTo(1);
        assertThat(jdbc.update(INSERT, UUID.randomUUID(), inst, student, session, "NEW", level, user)).isEqualTo(1);
    }
}
