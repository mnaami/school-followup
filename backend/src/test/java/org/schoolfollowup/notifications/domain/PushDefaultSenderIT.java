package org.schoolfollowup.notifications.domain;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.notifications.infra.LogPushSender;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;

/** Without {@code app.push.fcm.credentials-file} the only sender is the logging one. */
@SpringBootTest
@Import(TestcontainersConfiguration.class)
class PushDefaultSenderIT {

    @Autowired
    PushSender sender;

    @Test
    void defaultIsLogSender() {
        assertThat(sender).isInstanceOf(LogPushSender.class);
    }
}
