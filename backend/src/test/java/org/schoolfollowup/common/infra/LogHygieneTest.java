package org.schoolfollowup.common.infra;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;

import ch.qos.logback.classic.Level;
import ch.qos.logback.classic.Logger;
import ch.qos.logback.classic.spi.ILoggingEvent;
import ch.qos.logback.classic.spi.ThrowableProxyUtil;
import ch.qos.logback.core.read.ListAppender;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.sessions.domain.BuiltInSubjects;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.CapturingMailer;
import org.schoolfollowup.support.PushExecutorDrain;
import org.schoolfollowup.support.TestParents;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mail.MailSendException;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor;

/** Student data is about minors: whatever the flows log, it never contains emails, names or notes. */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class LogHygieneTest {

    private static final String NAME = "Sentinelname";
    private static final String STUDENT = "Sentinelchild";
    private static final String NOTE = "sentinel-private-note-text";

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    @Qualifier("pushExecutor")
    ThreadPoolTaskExecutor pushExecutor;

    @Autowired
    @Qualifier("notificationExecutor")
    ThreadPoolTaskExecutor notificationExecutor;

    private final ListAppender<ILoggingEvent> logs = new ListAppender<>();
    private final Logger root = (Logger) LoggerFactory.getLogger(Logger.ROOT_LOGGER_NAME);
    private Level previous;

    @BeforeEach
    void attach() {
        previous = root.getLevel();
        root.setLevel(Level.INFO); // the production level; framework DEBUG traces are not shipped
        logs.start();
        root.addAppender(logs);
    }

    @AfterEach
    void detach() {
        root.detachAppender(logs);
        root.setLevel(previous);
    }

    private String everything() {
        StringBuilder sb = new StringBuilder();
        List<ILoggingEvent> events = List.copyOf(logs.list);
        for (ILoggingEvent e : events) {
            sb.append(e.getFormattedMessage()).append('\n');
            if (e.getThrowableProxy() != null) {
                sb.append(ThrowableProxyUtil.asString(e.getThrowableProxy())).append('\n');
            }
        }
        return sb.toString();
    }

    @Test
    void registerInviteSessionSaveAndNotificationLogNoPersonalData() throws Exception {
        Api api = new Api(port);
        String adminEmail = "hyg-admin-" + UUID.randomUUID() + "@example.com";
        var reg = api.post("/api/v1/auth/register", null,
            "{\"email\":\"" + adminEmail + "\",\"password\":\"password123\",\"displayName\":\"" + NAME + "\"}");
        assertThat(reg.statusCode()).as(reg.body()).isEqualTo(201);
        String token = api.json(reg).get("accessToken").asText();
        var inst = api.post("/api/v1/institutions", token, "{\"name\":\"Hyg " + UUID.randomUUID() + "\",\"kind\":\"MOSQUE\"}");
        assertThat(inst.statusCode()).as(inst.body()).isEqualTo(201);
        UUID iid = UUID.fromString(api.json(inst).get("id").asText());
        var cls = api.post("/api/v1/institutions/" + iid + "/classes", token, "{\"name\":\"Class " + UUID.randomUUID() + "\"}");
        UUID cid = UUID.fromString(api.json(cls).get("id").asText());
        var levels = api.json(api.get("/api/v1/institutions/" + iid + "/rating-scale", token));
        String level = levels.get(0).get("id").asText();

        String inviteEmail = "hyg-invitee-" + UUID.randomUUID() + "@example.com";
        var inv = api.post("/api/v1/institutions/" + iid + "/invitations", token,
            "{\"email\":\"" + inviteEmail + "\",\"role\":\"TEACHER\"}");
        assertThat(inv.statusCode()).as(inv.body()).isEqualTo(201);

        var st = api.post("/api/v1/institutions/" + iid + "/students", token,
            "{\"firstName\":\"" + STUDENT + "\",\"lastName\":\"Bakri\",\"gender\":\"MALE\",\"classId\":\"" + cid + "\"}");
        assertThat(st.statusCode()).as(st.body()).isEqualTo(201);
        UUID sid = UUID.fromString(api.json(st).get("id").asText());
        jdbc.update("update enrollment set start_date = start_date - 30 where student_id = ?", sid);

        TestUser parent = TestUsers.register(api, "hyg-parent");
        jdbc.update("update app_user set email_verified = true where id = ?", parent.id());
        assertThat(TestParents.add(api, token, iid, sid, parent.email(), "FATHER")).isEqualTo("LINKED");

        var dev = api.put("/api/v1/me/device-tokens", parent.accessToken(),
            "{\"platform\":\"ANDROID\",\"token\":\"fcm:" + UUID.randomUUID() + "/" + "x".repeat(150) + "\"}");
        assertThat(dev.statusCode()).as(dev.body()).isIn(200, 204);

        String tz = jdbc.queryForObject("select timezone from institution where id = ?", String.class, iid);
        var put = api.put("/api/v1/institutions/" + iid + "/sessions/" + UUID.randomUUID(), token,
            "{\"classId\":\"" + cid + "\",\"subjectId\":\"" + BuiltInSubjects.QURAN_ID + "\",\"date\":\""
                + LocalDate.now(ZoneId.of(tz)) + "\",\"note\":\"" + NOTE + "\",\"students\":[{\"studentId\":\"" + sid
                + "\",\"attendance\":\"PRESENT\",\"teacherNote\":\"" + NOTE + "\",\"privateNote\":\"" + NOTE
                + "\",\"entries\":[{\"id\":\"" + UUID.randomUUID() + "\",\"kind\":\"NEW\",\"fromIdx\":5219,\"toIdx\":5233,"
                + "\"ratingLevelId\":\"" + level + "\",\"mistakesNote\":\"" + NOTE + "\",\"privateNote\":\"" + NOTE
                + "\"}]}]}");
        assertThat(put.statusCode()).as(put.body()).isEqualTo(200);
        PushExecutorDrain.idle(notificationExecutor, pushExecutor);
        Thread.sleep(300);

        String out = everything();
        assertThat(logs.list).as("the flow must log something, or this test proves nothing").isNotEmpty();
        assertThat(out).as("a known id-only line is captured").contains("Push (not sent, FCM is off) for user "
            + parent.id());
        assertThat(out).doesNotContain(adminEmail, inviteEmail, parent.email(), NAME, STUDENT, NOTE);
    }

    @Test
    void failedMailSendDoesNotLogTheRecipient() {
        String email = "victim-" + UUID.randomUUID() + "@example.com";
        JavaMailSender sender = mock(JavaMailSender.class);
        doThrow(new MailSendException("Invalid Addresses: " + email)).when(sender).send(any(SimpleMailMessage.class));

        new SmtpMailer(sender, "no-reply@school-followup.local").send(email, "subject", "body " + NOTE);

        assertThat(everything()).contains("Failed to send email").doesNotContain(email, NOTE);
    }
}
