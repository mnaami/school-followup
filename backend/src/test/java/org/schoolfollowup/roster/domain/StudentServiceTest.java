package org.schoolfollowup.roster.domain;

import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.junit.jupiter.api.Test;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.quran.domain.Riwaya;

class StudentServiceTest {

    @Test
    void targetValidation() {
        int warsh = Riwaya.WARSH.expectedAyahCount();
        int hafs = Riwaya.HAFS.expectedAyahCount();
        assertThatCode(() -> StudentService.validateTarget(null, null, warsh)).doesNotThrowAnyException();
        assertThatCode(() -> StudentService.validateTarget(1, 6214, warsh)).doesNotThrowAnyException();
        assertThatCode(() -> StudentService.validateTarget(1, 6236, hafs)).doesNotThrowAnyException();
        assertThatCode(() -> StudentService.validateTarget(7, 7, warsh)).doesNotThrowAnyException();
        assertThatThrownBy(() -> StudentService.validateTarget(1, 6215, warsh))
            .isInstanceOf(BadRequestException.class).hasMessage("Invalid target range");
        assertThatThrownBy(() -> StudentService.validateTarget(10, 5, warsh)).isInstanceOf(BadRequestException.class);
        assertThatThrownBy(() -> StudentService.validateTarget(5, null, warsh)).isInstanceOf(BadRequestException.class);
        assertThatThrownBy(() -> StudentService.validateTarget(null, 5, warsh)).isInstanceOf(BadRequestException.class);
        assertThatThrownBy(() -> StudentService.validateTarget(0, 5, warsh)).isInstanceOf(BadRequestException.class);
    }
}
