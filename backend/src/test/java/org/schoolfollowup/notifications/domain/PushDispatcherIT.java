package org.schoolfollowup.notifications.domain;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CopyOnWriteArrayList;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.PushExecutorDrain;
import org.schoolfollowup.support.TestParents;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor;

/** {@link NotificationCreated} becomes one push per notification, for users who have an Android or web token. */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import({TestcontainersConfiguration.class, PushDispatcherIT.Recorder.class})
class PushDispatcherIT {

    static final List<PushMessage> SENT = new CopyOnWriteArrayList<>();

    @TestConfiguration
    static class Recorder {
        @Bean
        @Primary
        PushSender recordingPushSender() {
            return message -> {
                if ("a".equals(message.title())) {
                    throw new IllegalStateException("sender exploded");
                }
                SENT.add(message);
            };
        }
    }

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    ApplicationEventPublisher events;

    @Autowired
    @Qualifier("pushExecutor")
    ThreadPoolTaskExecutor executor;

    @Autowired
    @Qualifier("notificationExecutor")
    ThreadPoolTaskExecutor notificationExecutor;

    @BeforeEach
    void clear() {
        PushExecutorDrain.idle(notificationExecutor, executor);
        SENT.clear();
    }

    private UUID notification(UUID userId, UUID studentId, String title, String body) {
        UUID id = UUID.randomUUID();
        jdbc.update("insert into notification (id, user_id, type, student_id, session_id, institution_id, title_ar,"
                + " body_ar, created_at) values (?, ?, 'SESSION_RECORDED', ?, ?, ?, ?, ?, ?)",
            id, userId, studentId, UUID.randomUUID(), UUID.randomUUID(), title, body,
            java.sql.Timestamp.from(Instant.now()));
        return id;
    }

    private void token(UUID userId, String platform) {
        jdbc.update("insert into device_token (id, user_id, platform, token, last_seen_at) values (?, ?, ?, ?, now())",
            UUID.randomUUID(), userId, platform, "tok-" + UUID.randomUUID());
    }

    private record Fixture(TestUser parent, UUID studentId) {}

    private Fixture fixture() throws Exception {
        Api api = new Api(port);
        TestUser admin = TestUsers.register(api, "push-admin");
        UUID iid = TestTenants.institution(api, admin);
        UUID studentId = TestParents.student(api, admin, iid, "Zaid");
        return new Fixture(TestUsers.register(api, "push-parent"), studentId);
    }

    private void publish(UUID... ids) {
        events.publishEvent(new NotificationCreated(List.of(ids)));
        PushExecutorDrain.idle(notificationExecutor, executor);
    }

    @Test
    void androidAndWebTokensPush() throws Exception {
        Fixture f = fixture();
        token(f.parent().id(), "ANDROID");
        UUID n = notification(f.parent().id(), f.studentId(), "Zaid — حصة تحفيظ", "حاضر");

        publish(n);

        assertThat(SENT).hasSize(1);
        PushMessage m = SENT.get(0);
        assertThat(m.userId()).isEqualTo(f.parent().id());
        assertThat(m.title()).isEqualTo("Zaid — حصة تحفيظ");
        assertThat(m.body()).isEqualTo("حاضر");
    }

    @Test
    void macosTokensSkipped() throws Exception {
        Fixture f = fixture();
        token(f.parent().id(), "MACOS");
        UUID n = notification(f.parent().id(), f.studentId(), "t", "b");

        publish(n);

        assertThat(SENT).isEmpty();
    }

    @Test
    void noTokensNoCall() throws Exception {
        Fixture f = fixture();
        UUID n = notification(f.parent().id(), f.studentId(), "t", "b");

        publish(n);

        assertThat(SENT).isEmpty();
    }

    @Test
    void payloadHasNoNotes() throws Exception {
        Fixture f = fixture();
        token(f.parent().id(), "WEB");
        UUID n = notification(f.parent().id(), f.studentId(), "t", "b");

        publish(n);

        assertThat(SENT).hasSize(1);
        assertThat(SENT.get(0).data()).containsOnly(Map.entry("notificationId", n.toString()),
            Map.entry("studentId", f.studentId().toString()));
    }

    @Test
    void aThrowingSenderDoesNotStopTheRest() throws Exception {
        Fixture f = fixture();
        token(f.parent().id(), "ANDROID");
        UUID a = notification(f.parent().id(), f.studentId(), "a", "b");
        UUID b = notification(f.parent().id(), f.studentId(), "c", "d");

        publish(a, b);

        assertThat(SENT).as("\"a\" threw, \"c\" still went out").extracting(PushMessage::title)
            .containsExactly("c");
    }
}
