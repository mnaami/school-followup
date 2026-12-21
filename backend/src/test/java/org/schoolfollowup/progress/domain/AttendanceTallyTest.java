package org.schoolfollowup.progress.domain;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class AttendanceTallyTest {

    @Test
    void rateIsPresentOverPresentPlusAbsent() {
        assertThat(new AttendanceTally(9, 1).rate()).isEqualTo(0.9);
    }

    @Test
    void rateNullWhenNothingCountable() {
        assertThat(new AttendanceTally(0, 0).rate()).isNull();
    }

    @Test
    void plusAdds() {
        assertThat(new AttendanceTally(3, 1).plus(new AttendanceTally(2, 4))).isEqualTo(new AttendanceTally(5, 5));
    }
}
