package org.schoolfollowup.progress.domain;

import static org.assertj.core.api.Assertions.assertThat;
import static org.schoolfollowup.sessions.domain.Attendance.ABSENT;
import static org.schoolfollowup.sessions.domain.Attendance.EXCUSED;
import static org.schoolfollowup.sessions.domain.Attendance.LATE;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.sessions.domain.Attendance;

class FollowUpRulesTest {

    static final LocalDate T = LocalDate.of(2026, 12, 22);

    static Optional<FollowUpReason> eval(List<Attendance> last, List<LocalDate> attended, LocalDate lastNew,
                                         LocalDate enrolled, boolean weak) {
        return FollowUpRules.evaluate(new FollowUpRules.Input(last, attended, lastNew, enrolled, weak), T);
    }

    static Optional<FollowUpReason> att(List<Attendance> last) {
        return eval(last, List.of(), null, T.minusDays(30), false);
    }

    static Optional<FollowUpReason> noNew(List<LocalDate> attended, LocalDate lastNew, LocalDate enrolled) {
        return eval(List.of(), attended, lastNew, enrolled, false);
    }

    @Test
    void absentInLastTwoRecordsFlags() {
        assertThat(att(List.of(ABSENT, ABSENT))).contains(FollowUpReason.ABSENT_TWICE);
    }

    @Test
    void excusedIsNeverAbsent() {
        assertThat(att(List.of(ABSENT, EXCUSED))).isEmpty();
        assertThat(att(List.of(EXCUSED, ABSENT))).isEmpty();
    }

    @Test
    void lateBreaksTheAbsenceRun() {
        assertThat(att(List.of(ABSENT, LATE))).isEmpty();
    }

    @Test
    void fewerThanTwoRecordsNeverFlaggedForAbsence() {
        assertThat(att(List.of(ABSENT))).isEmpty();
    }

    @Test
    void weakRevisionFlags() {
        assertThat(eval(List.of(), List.of(), null, T.minusDays(30), true)).contains(FollowUpReason.WEAK_REVISION);
    }

    @Test
    void attendingWithoutNewFor14DaysFlags() {
        assertThat(noNew(List.of(T.minusDays(13)), T.minusDays(14), T.minusDays(30)))
            .contains(FollowUpReason.NO_NEW_MEMORIZATION);
    }

    @Test
    void newEntryOnDay14Clears() {
        assertThat(noNew(List.of(T.minusDays(13)), T.minusDays(13), T.minusDays(30))).isEmpty();
    }

    @Test
    void attendanceOutsideWindowDoesNotCount() {
        assertThat(noNew(List.of(T.minusDays(14)), null, T.minusDays(30))).isEmpty();
    }

    @Test
    void neverAttendingIsNotFlaggedForNoNew() {
        assertThat(noNew(List.of(), null, T.minusDays(30))).isEmpty();
    }

    @Test
    void enrolledUnder14DaysSkipped() {
        assertThat(noNew(List.of(T), null, T.minusDays(13))).isEmpty();
        assertThat(noNew(List.of(T), null, T.minusDays(14))).contains(FollowUpReason.NO_NEW_MEMORIZATION);
    }

    @Test
    void firstReasonWins() {
        List<LocalDate> attended = List.of(T);
        assertThat(eval(List.of(ABSENT, ABSENT), attended, null, T.minusDays(30), true))
            .contains(FollowUpReason.ABSENT_TWICE);
        assertThat(eval(List.of(LATE), attended, null, T.minusDays(30), true))
            .contains(FollowUpReason.WEAK_REVISION);
    }
}
