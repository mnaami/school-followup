package org.schoolfollowup.notifications.domain;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;

import ch.qos.logback.classic.Logger;
import ch.qos.logback.classic.spi.ILoggingEvent;
import ch.qos.logback.core.read.ListAppender;
import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Executor;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.notifications.infra.DeviceTokenRepository;
import org.schoolfollowup.notifications.infra.NotificationRepository;
import org.slf4j.LoggerFactory;
import org.springframework.core.task.TaskRejectedException;
import org.springframework.transaction.PlatformTransactionManager;

/** A full queue throws at the submitter; it logs the ids (never text) and nothing propagates to the caller. */
class DroppedWorkLoggingTest {

    private static final Executor FULL = r -> {
        throw new TaskRejectedException("queue full");
    };

    private final ListAppender<ILoggingEvent> logs = new ListAppender<>();
    private final Logger root = (Logger) LoggerFactory.getLogger("org.schoolfollowup.notifications");

    @BeforeEach
    void attach() {
        logs.start();
        root.addAppender(logs);
    }

    @AfterEach
    void detach() {
        root.detachAppender(logs);
    }

    @Test
    void rejectedNotificationCreationLogsSessionAndInstitution() {
        NotificationService service = new NotificationService(null, mock(DeviceTokenRepository.class), null, null, null,
            null, null, null, null, null, null, null, mock(PlatformTransactionManager.class), Clock.systemUTC(), FULL);
        UUID session = UUID.randomUUID();
        UUID institution = UUID.randomUUID();

        service.on(new org.schoolfollowup.sessions.domain.SessionSaved(institution, session, UUID.randomUUID(),
            LocalDate.now(), List.of()));

        assertThat(logs.list).singleElement().satisfies(e -> {
            assertThat(e.getFormattedMessage()).contains(session.toString(), institution.toString(), "dropped");
        });
    }

    @Test
    void rejectedPushLogsNotificationIds() {
        PushDispatcher dispatcher = new PushDispatcher(mock(NotificationRepository.class),
            mock(DeviceTokenRepository.class), m -> { }, FULL);
        UUID a = UUID.randomUUID();
        UUID b = UUID.randomUUID();

        dispatcher.on(new NotificationCreated(List.of(a, b)));

        assertThat(logs.list).singleElement().satisfies(e ->
            assertThat(e.getFormattedMessage()).contains(a.toString(), b.toString(), "dropped"));
    }
}
