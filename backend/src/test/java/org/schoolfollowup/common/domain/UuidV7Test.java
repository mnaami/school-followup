package org.schoolfollowup.common.domain;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.UUID;
import org.junit.jupiter.api.Test;

class UuidV7Test {

    @Test
    void versionAndVariant() {
        for (int i = 0; i < 100; i++) {
            UUID id = UuidV7.next();
            assertThat(id.version()).isEqualTo(7);
            assertThat(id.variant()).isEqualTo(2);
        }
    }

    @Test
    void orderedAcrossMilliseconds() throws Exception {
        UUID first = UuidV7.next();
        Thread.sleep(2);
        UUID second = UuidV7.next();
        assertThat(first.toString()).isLessThan(second.toString());
    }
}
