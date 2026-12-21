package org.schoolfollowup.notifications.api;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.clearInvocations;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.notifications.domain.NotificationCreated;
import org.schoolfollowup.notifications.domain.NotificationText;
import org.schoolfollowup.notifications.domain.PushDispatcher;
import org.schoolfollowup.sessions.domain.BuiltInSubjects;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.PushExecutorDrain;
import org.schoolfollowup.support.TestParents;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor;
import org.springframework.test.context.bean.override.mockito.MockitoSpyBean;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** Session saves notify linked parents once per (parent, session, student); the inbox API. */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class NotificationsIT {

    private static final JsonMapper MAPPER = new JsonMapper();
    private static final String MULK_1_15_TOP_HIZB_60_SECOND = "حفظ: الملك 1–15 (ممتاز) · مراجعة: الحزب 60 (جيد)";

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    @MockitoSpyBean
    NotificationText text;

    /** Watched to prove that a correction is not pushed again. */
    @MockitoSpyBean
    PushDispatcher dispatcher;

    /** Notifications are created off the request thread: tests wait for it after every save. */
    @Autowired
    @Qualifier("pushExecutor")
    ThreadPoolTaskExecutor pushExecutor;

    @Autowired
    @Qualifier("notificationExecutor")
    ThreadPoolTaskExecutor notificationExecutor;

    private Api api;

    private record School(TestUser admin, UUID iid, UUID cid, UUID top, UUID second) {
        String base() {
            return "/api/v1/institutions/" + iid;
        }
    }

    /** One entry line of a session body. */
    private record Entry(String kind, int fromIdx, int toIdx, UUID level) {}

    /** One student line of a session body. */
    private record Line(UUID studentId, String attendance, List<Entry> entries) {
        static Line of(UUID studentId, String attendance) {
            return new Line(studentId, attendance, List.of());
        }
    }

    private School school(String prefix) throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, prefix + "-admin");
        var inst = api.post("/api/v1/institutions", admin.accessToken(),
            "{\"name\":\"Institution " + UUID.randomUUID() + "\",\"kind\":\"MOSQUE\"}");
        assertThat(inst.statusCode()).as(inst.body()).isEqualTo(201);
        UUID iid = UUID.fromString(api.json(inst).get("id").asText());
        var c = api.post("/api/v1/institutions/" + iid + "/classes", admin.accessToken(),
            "{\"name\":\"Class " + UUID.randomUUID() + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        JsonNode levels = api.json(api.get("/api/v1/institutions/" + iid + "/rating-scale", admin.accessToken()));
        assertThat(levels.get(0).get("labelAr").asText()).isEqualTo("ممتاز");
        assertThat(levels.get(1).get("labelAr").asText()).isEqualTo("جيد");
        return new School(admin, iid, UUID.fromString(api.json(c).get("id").asText()),
            UUID.fromString(levels.get(0).get("id").asText()), UUID.fromString(levels.get(1).get("id").asText()));
    }

    private LocalDate today(School s) {
        String tz = jdbc.queryForObject("select timezone from institution where id = ?", String.class, s.iid());
        return LocalDate.now(ZoneId.of(tz));
    }

    private UUID student(School s, String firstName) throws Exception {
        var r = api.post(s.base() + "/students", s.admin().accessToken(),
            "{\"firstName\":\"" + firstName + "\",\"lastName\":\"Bakri\",\"gender\":\"MALE\",\"classId\":\""
                + s.cid() + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(201);
        UUID id = UUID.fromString(api.json(r).get("id").asText());
        jdbc.update("update enrollment set start_date = start_date - 30 where student_id = ?", id);
        return id;
    }

    private TestUser parent(School s, String prefix, UUID... children) throws Exception {
        TestUser u = TestUsers.register(api, prefix);
        jdbc.update("update app_user set email_verified = true where id = ?", u.id());
        for (UUID child : children) {
            assertThat(TestParents.add(api, s.admin().accessToken(), s.iid(), child, u.email(), "FATHER"))
                .isEqualTo("LINKED");
        }
        return u;
    }

    private void save(School s, UUID sessionId, UUID subjectId, LocalDate date, Line... lines) throws Exception {
        var r = api.put(s.base() + "/sessions/" + sessionId, s.admin().accessToken(), body(s, subjectId, date, lines));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        PushExecutorDrain.idle(notificationExecutor, pushExecutor);
    }

    private static String body(School s, UUID subjectId, LocalDate date, Line... lines) throws Exception {
        List<Object> students = new ArrayList<>();
        for (Line l : lines) {
            List<Object> entries = new ArrayList<>();
            for (Entry e : l.entries()) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("id", UUID.randomUUID().toString());
                m.put("kind", e.kind());
                m.put("fromIdx", e.fromIdx());
                m.put("toIdx", e.toIdx());
                m.put("ratingLevelId", e.level().toString());
                entries.add(m);
            }
            Map<String, Object> st = new LinkedHashMap<>();
            st.put("studentId", l.studentId().toString());
            st.put("attendance", l.attendance());
            st.put("entries", entries);
            students.add(st);
        }
        Map<String, Object> b = new LinkedHashMap<>();
        b.put("classId", s.cid().toString());
        b.put("subjectId", subjectId.toString());
        b.put("date", date.toString());
        b.put("students", students);
        return MAPPER.writeValueAsString(b);
    }

    /** A Quran session today where the student memorised Al-Mulk 1-15 and revised hizb 60. */
    private Line quranLine(School s, UUID sid) {
        return new Line(sid, "PRESENT", List.of(new Entry("NEW", 5219, 5233, s.top()),
            new Entry("REVISION", 5924, 6214, s.second())));
    }

    private JsonNode inbox(TestUser u, String query) throws Exception {
        var r = api.get("/api/v1/me/notifications" + query, u.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return api.json(r);
    }

    private JsonNode inbox(TestUser u) throws Exception {
        return inbox(u, "");
    }

    private void markRead(TestUser u, String notificationId) throws Exception {
        var r = api.post("/api/v1/me/notifications/" + notificationId + "/read", u.accessToken(), null);
        assertThat(r.statusCode()).as(r.body()).isEqualTo(204);
    }

    @Test
    void eachParentReadsTheirOwnLanguage() throws Exception {
        School s = school("notif-lang");
        UUID zaid = student(s, "Zaid");
        TestUser father = parent(s, "notif-lang-f", zaid);
        TestUser mother = parent(s, "notif-lang-m", zaid);
        assertThat(api.put("/api/v1/me/locale", mother.accessToken(), "{\"locale\":\"en\"}").statusCode())
            .isEqualTo(204);

        save(s, UUID.randomUUID(), BuiltInSubjects.QURAN_ID, today(s), quranLine(s, zaid));

        JsonNode ar = inbox(father).get("items").get(0);
        assertThat(ar.get("title").asText()).isEqualTo("Zaid — حصة تحفيظ");
        assertThat(ar.get("body").asText()).isEqualTo(MULK_1_15_TOP_HIZB_60_SECOND);
        JsonNode en = inbox(mother).get("items").get(0);
        assertThat(en.get("title").asText()).isEqualTo("Zaid — Memorization session");
        assertThat(en.get("body").asText())
            .isEqualTo("New: Al-Mulk 1–15 (Excellent) · Revision: Hizb 60 (Good)");
    }

    /** Range labels, ratings and subjects follow the request's language; the stored Arabic stays available. */
    @Test
    void responsesFollowTheRequestLanguage() throws Exception {
        School s = school("notif-api-lang");
        UUID zaid = student(s, "Zaid");
        save(s, UUID.randomUUID(), BuiltInSubjects.QURAN_ID, today(s), quranLine(s, zaid));
        String token = s.admin().accessToken();
        Api english = new Api(port, "en");

        JsonNode level = english.json(english.get(s.base() + "/rating-scale", token)).get(0);
        assertThat(level.get("label").asText()).isEqualTo("Excellent");
        assertThat(level.get("labelAr").asText()).isEqualTo("ممتاز");
        JsonNode subject = english.json(english.get(s.base() + "/subjects", token)).valueStream()
            .filter(n -> n.get("code").asText().equals("QURAN")).findFirst().orElseThrow();
        assertThat(subject.get("name").asText()).isEqualTo("Memorization");
        assertThat(subject.get("nameAr").asText()).isEqualTo("تحفيظ");

        String history = s.base() + "/students/" + zaid + "/history";
        assertThat(english.get(history, token).body()).contains("Al-Mulk 1–15", "Excellent").doesNotContain("الملك");
        assertThat(api.get(history, token).body()).contains("الملك 1–15", "ممتاز").doesNotContain("Al-Mulk");
    }

    @Test
    void sessionSaveNotifiesEachLinkedParent() throws Exception {
        School s = school("notif-each");
        UUID zaid = student(s, "Zaid");
        TestUser father = parent(s, "notif-each-f", zaid);
        TestUser mother = parent(s, "notif-each-m", zaid);
        UUID sessionId = UUID.randomUUID();

        save(s, sessionId, BuiltInSubjects.QURAN_ID, today(s), quranLine(s, zaid));

        for (TestUser p : List.of(father, mother)) {
            JsonNode page = inbox(p);
            assertThat(page.get("unreadCount").asInt()).isEqualTo(1);
            assertThat(page.get("items")).hasSize(1);
            JsonNode n = page.get("items").get(0);
            assertThat(n.get("type").asText()).isEqualTo("SESSION_RECORDED");
            assertThat(n.get("studentId").asText()).isEqualTo(zaid.toString());
            assertThat(n.get("sessionId").asText()).isEqualTo(sessionId.toString());
            assertThat(n.get("title").asText()).isEqualTo("Zaid — حصة تحفيظ");
            assertThat(n.get("body").asText()).isEqualTo(MULK_1_15_TOP_HIZB_60_SECOND);
            assertThat(n.get("readAt").isNull()).isTrue();
            assertThat(n.get("createdAt").asText()).isNotBlank();
        }
        assertThat(inbox(s.admin()).get("items")).as("staff are not parents").isEmpty();
    }

    @Test
    void absentStudentGetsAbsentNotification() throws Exception {
        School s = school("notif-absent");
        UUID zaid = student(s, "Zaid");
        TestUser p = parent(s, "notif-absent-p", zaid);
        LocalDate day = today(s).minusDays(1);

        save(s, UUID.randomUUID(), BuiltInSubjects.SIRA_ID, day, Line.of(zaid, "EXCUSED"));

        JsonNode n = inbox(p).get("items").get(0);
        assertThat(n.get("type").asText()).isEqualTo("ABSENT");
        assertThat(n.get("title").asText()).isEqualTo("Zaid — غياب");
        assertThat(n.get("body").asText()).isEqualTo("غاب بعذر عن حصة سيرة يوم " + day);
    }

    @Test
    void resaveDoesNotDuplicate() throws Exception {
        School s = school("notif-resave");
        UUID zaid = student(s, "Zaid");
        TestUser p = parent(s, "notif-resave-p", zaid);
        UUID sessionId = UUID.randomUUID();

        save(s, sessionId, BuiltInSubjects.QURAN_ID, today(s), quranLine(s, zaid));
        save(s, sessionId, BuiltInSubjects.QURAN_ID, today(s), Line.of(zaid, "ABSENT"));
        save(s, sessionId, BuiltInSubjects.QURAN_ID, today(s), quranLine(s, zaid));

        JsonNode page = inbox(p);
        assertThat(page.get("items")).hasSize(1);
        assertThat(page.get("items").get(0).get("type").asText()).isEqualTo("SESSION_RECORDED");
        assertThat(page.get("items").get(0).get("body").asText()).isEqualTo(MULK_1_15_TOP_HIZB_60_SECOND);
    }

    @Test
    void twoChildrenSameSessionTwoNotifications() throws Exception {
        School s = school("notif-two");
        UUID zaid = student(s, "Zaid");
        UUID amina = student(s, "Amina");
        TestUser p = parent(s, "notif-two-p", zaid, amina);
        UUID sessionId = UUID.randomUUID();

        save(s, sessionId, BuiltInSubjects.LESSON_ID, today(s), Line.of(zaid, "PRESENT"), Line.of(amina, "LATE"));

        JsonNode page = inbox(p);
        assertThat(page.get("unreadCount").asInt()).isEqualTo(2);
        Map<String, String> bodyByStudent = new LinkedHashMap<>();
        Map<String, String> titleByStudent = new LinkedHashMap<>();
        page.get("items").forEach(n -> {
            assertThat(n.get("sessionId").asText()).isEqualTo(sessionId.toString());
            bodyByStudent.put(n.get("studentId").asText(), n.get("body").asText());
            titleByStudent.put(n.get("studentId").asText(), n.get("title").asText());
        });
        assertThat(bodyByStudent).containsOnly(Map.entry(zaid.toString(), "حاضر"), Map.entry(amina.toString(), "متأخر"));
        assertThat(titleByStudent).containsOnly(Map.entry(zaid.toString(), "Zaid — حصة دروس"),
            Map.entry(amina.toString(), "Amina — حصة دروس"));
    }

    @Test
    void unlinkedParentNotNotified() throws Exception {
        School s = school("notif-unlinked");
        UUID zaid = student(s, "Zaid");
        UUID other = student(s, "Omar");
        TestUser unlinked = parent(s, "notif-unlinked-u", zaid);
        TestUser otherParent = parent(s, "notif-unlinked-o", other);
        TestUser invitedOnly = TestUsers.register(api, "notif-unlinked-i"); // unverified: invited, not linked
        assertThat(TestParents.add(api, s.admin().accessToken(), s.iid(), zaid, invitedOnly.email(), "MOTHER"))
            .isEqualTo("INVITED");
        var r = api.delete(s.base() + "/students/" + zaid + "/parents/" + unlinked.id(), s.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(204);

        save(s, UUID.randomUUID(), BuiltInSubjects.QURAN_ID, today(s), quranLine(s, zaid));

        assertThat(inbox(unlinked).get("items")).isEmpty();
        assertThat(inbox(invitedOnly).get("items")).isEmpty();
        assertThat(inbox(otherParent).get("items")).as("another child's parent").isEmpty();
    }

    @Test
    void oldSessionDoesNotNotify() throws Exception {
        School s = school("notif-old");
        UUID zaid = student(s, "Zaid");
        TestUser p = parent(s, "notif-old-p", zaid);

        save(s, UUID.randomUUID(), BuiltInSubjects.LESSON_ID, today(s).minusDays(3), Line.of(zaid, "PRESENT"));
        assertThat(inbox(p).get("items")).as("3 days old").isEmpty();

        UUID recent = UUID.randomUUID();
        save(s, recent, BuiltInSubjects.LESSON_ID, today(s).minusDays(2), Line.of(zaid, "PRESENT"));
        JsonNode items = inbox(p).get("items");
        assertThat(items).as("2 days old still notifies").hasSize(1);
        assertThat(items.get(0).get("sessionId").asText()).isEqualTo(recent.toString());
    }

    @Test
    void listNewestFirstWithUnreadCount() throws Exception {
        School s = school("notif-order");
        UUID zaid = student(s, "Zaid");
        TestUser p = parent(s, "notif-order-p", zaid);
        List<UUID> sessions = List.of(UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID());
        for (UUID id : sessions) {
            save(s, id, BuiltInSubjects.LESSON_ID, today(s), Line.of(zaid, "PRESENT"));
        }

        JsonNode page = inbox(p);
        assertThat(page.get("unreadCount").asInt()).isEqualTo(3);
        List<String> order = new ArrayList<>();
        page.get("items").forEach(n -> order.add(n.get("sessionId").asText()));
        assertThat(order).containsExactly(sessions.get(2).toString(), sessions.get(1).toString(),
            sessions.get(0).toString());

        String middle = page.get("items").get(1).get("id").asText();
        var r = api.post("/api/v1/me/notifications/" + middle + "/read", p.accessToken(), null);
        assertThat(r.statusCode()).as(r.body()).isEqualTo(204);
        JsonNode after = inbox(p);
        assertThat(after.get("unreadCount").asInt()).isEqualTo(2);
        assertThat(after.get("items").get(1).get("readAt").isNull()).isFalse();
        assertThat(after.get("items").get(0).get("readAt").isNull()).isTrue();
    }

    @Test
    void pagingWithBefore() throws Exception {
        School s = school("notif-page");
        UUID zaid = student(s, "Zaid");
        UUID amina = student(s, "Amina");
        TestUser p = parent(s, "notif-page-p", zaid, amina);
        // Two notifications from one save share a moment; paging must not lose either of them.
        save(s, UUID.randomUUID(), BuiltInSubjects.LESSON_ID, today(s), Line.of(zaid, "PRESENT"),
            Line.of(amina, "PRESENT"));
        save(s, UUID.randomUUID(), BuiltInSubjects.SIRA_ID, today(s), Line.of(zaid, "PRESENT"),
            Line.of(amina, "PRESENT"));
        List<String> all = new ArrayList<>();
        inbox(p).get("items").forEach(n -> all.add(n.get("id").asText()));
        assertThat(all).hasSize(4);

        List<String> walked = new ArrayList<>();
        JsonNode page = inbox(p, "?limit=3");
        assertThat(page.get("items")).hasSize(3);
        assertThat(page.get("unreadCount").asInt()).as("unread counts the whole inbox").isEqualTo(4);
        page.get("items").forEach(n -> walked.add(n.get("id").asText()));
        String before = page.get("items").get(2).get("createdAt").asText();
        JsonNode next = inbox(p, "?limit=3&before=" + before);
        next.get("items").forEach(n -> walked.add(n.get("id").asText()));
        assertThat(walked).containsExactlyElementsOf(all);

        assertThat(api.get("/api/v1/me/notifications?limit=0", p.accessToken()).statusCode()).isEqualTo(400);
        assertThat(api.get("/api/v1/me/notifications?limit=51", p.accessToken()).statusCode()).isEqualTo(400);
        assertThat(api.get("/api/v1/me/notifications?before=yesterday", p.accessToken()).statusCode())
            .isEqualTo(400);
        assertThat(inbox(p, "?limit=50").get("items")).hasSize(4);
    }

    @Test
    void markReadOthers404() throws Exception {
        School s = school("notif-404");
        UUID zaid = student(s, "Zaid");
        TestUser p = parent(s, "notif-404-p", zaid);
        TestUser other = parent(s, "notif-404-o", zaid);
        save(s, UUID.randomUUID(), BuiltInSubjects.LESSON_ID, today(s), Line.of(zaid, "PRESENT"));
        String mine = inbox(p).get("items").get(0).get("id").asText();

        assertThat(api.post("/api/v1/me/notifications/" + mine + "/read", other.accessToken(), null).statusCode())
            .isEqualTo(404);
        assertThat(api.post("/api/v1/me/notifications/" + UUID.randomUUID() + "/read", p.accessToken(), null)
            .statusCode()).isEqualTo(404);
        assertThat(inbox(p).get("unreadCount").asInt()).isEqualTo(1);
        assertThat(inbox(other).get("unreadCount").asInt()).isEqualTo(1);

        assertThat(api.post("/api/v1/me/notifications/" + mine + "/read", p.accessToken(), null).statusCode())
            .isEqualTo(204);
        assertThat(api.post("/api/v1/me/notifications/" + mine + "/read", p.accessToken(), null).statusCode())
            .as("idempotent").isEqualTo(204);
        assertThat(inbox(p).get("unreadCount").asInt()).isZero();
        assertThat(api.get("/api/v1/me/notifications", null).statusCode()).isEqualTo(401);
    }

    @Test
    void readAll() throws Exception {
        School s = school("notif-readall");
        UUID zaid = student(s, "Zaid");
        UUID amina = student(s, "Amina");
        TestUser p = parent(s, "notif-readall-p", zaid, amina);
        TestUser other = parent(s, "notif-readall-o", zaid);
        save(s, UUID.randomUUID(), BuiltInSubjects.LESSON_ID, today(s), Line.of(zaid, "PRESENT"),
            Line.of(amina, "ABSENT"));

        var r = api.post("/api/v1/me/notifications/read-all", p.accessToken(), null);
        assertThat(r.statusCode()).as(r.body()).isEqualTo(204);

        JsonNode page = inbox(p);
        assertThat(page.get("unreadCount").asInt()).isZero();
        page.get("items").forEach(n -> assertThat(n.get("readAt").isNull()).isFalse());
        assertThat(inbox(other).get("unreadCount").asInt()).as("only the caller's").isEqualTo(1);
    }

    @Test
    void unlinkDeletesThatChildsNotifications() throws Exception {
        School s = school("notif-unlink");
        UUID zaid = student(s, "Zaid");
        UUID amina = student(s, "Amina");
        TestUser p = parent(s, "notif-unlink-p", zaid, amina);
        TestUser other = parent(s, "notif-unlink-o", zaid);
        save(s, UUID.randomUUID(), BuiltInSubjects.LESSON_ID, today(s), Line.of(zaid, "PRESENT"),
            Line.of(amina, "PRESENT"));
        assertThat(inbox(p).get("items")).hasSize(2);

        var r = api.delete(s.base() + "/students/" + zaid + "/parents/" + p.id(), s.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(204);

        JsonNode items = inbox(p).get("items");
        assertThat(items).hasSize(1);
        assertThat(items.get(0).get("studentId").asText()).isEqualTo(amina.toString());
        assertThat(inbox(other).get("items")).as("another parent keeps theirs").hasSize(1);
    }

    @Test
    void listenerFailureDoesNotFailSave() throws Exception {
        School s = school("notif-fail");
        UUID zaid = student(s, "Zaid");
        TestUser p = parent(s, "notif-fail-p", zaid);
        doThrow(new IllegalStateException("text builder exploded"))
            .when(text).build(any(), any(), any(), any(), any(), any());
        UUID sessionId = UUID.randomUUID();

        var r = api.put(s.base() + "/sessions/" + sessionId, s.admin().accessToken(),
            body(s, BuiltInSubjects.LESSON_ID, today(s), Line.of(zaid, "PRESENT")));

        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        PushExecutorDrain.idle(notificationExecutor, pushExecutor);
        assertThat(api.get(s.base() + "/sessions/" + sessionId, s.admin().accessToken()).statusCode())
            .isEqualTo(200);
        assertThat(inbox(p).get("items")).isEmpty();
    }

    @Test
    void correctionAbsentToPresentUpdatesTheNotificationAndMarksItUnread() throws Exception {
        School s = school("notif-correct");
        UUID zaid = student(s, "Zaid");
        TestUser p = parent(s, "notif-correct-p", zaid);
        UUID sessionId = UUID.randomUUID();
        save(s, sessionId, BuiltInSubjects.QURAN_ID, today(s), Line.of(zaid, "ABSENT"));
        String id = inbox(p).get("items").get(0).get("id").asText();
        markRead(p, id);

        save(s, sessionId, BuiltInSubjects.QURAN_ID, today(s), quranLine(s, zaid));

        JsonNode page = inbox(p);
        assertThat(page.get("items")).hasSize(1);
        JsonNode n = page.get("items").get(0);
        assertThat(n.get("id").asText()).as("the same notification, corrected").isEqualTo(id);
        assertThat(n.get("type").asText()).isEqualTo("SESSION_RECORDED");
        assertThat(n.get("title").asText()).isEqualTo("Zaid — حصة تحفيظ");
        assertThat(n.get("body").asText()).isEqualTo(MULK_1_15_TOP_HIZB_60_SECOND);
        assertThat(n.get("readAt").isNull()).as("news of another kind: unread again").isTrue();
        assertThat(page.get("unreadCount").asInt()).isEqualTo(1);
    }

    @Test
    void addingRecitationsUpdatesTheBodyKeepsItReadAndSendsNoPush() throws Exception {
        School s = school("notif-amend");
        UUID zaid = student(s, "Zaid");
        TestUser p = parent(s, "notif-amend-p", zaid);
        UUID sessionId = UUID.randomUUID();
        save(s, sessionId, BuiltInSubjects.QURAN_ID, today(s), Line.of(zaid, "PRESENT"));
        JsonNode before = inbox(p).get("items").get(0);
        assertThat(before.get("body").asText()).isEqualTo("حاضر");
        markRead(p, before.get("id").asText());
        clearInvocations(dispatcher);

        save(s, sessionId, BuiltInSubjects.QURAN_ID, today(s), quranLine(s, zaid));

        JsonNode n = inbox(p).get("items").get(0);
        assertThat(n.get("id").asText()).isEqualTo(before.get("id").asText());
        assertThat(n.get("type").asText()).isEqualTo("SESSION_RECORDED");
        assertThat(n.get("body").asText()).isEqualTo(MULK_1_15_TOP_HIZB_60_SECOND);
        assertThat(n.get("readAt").isNull()).as("same kind of news: stays read").isFalse();
        verify(dispatcher, never()).on(any(NotificationCreated.class));
    }

    @Test
    void correctionsApplyToSessionsOutsideTheNotifyWindow() throws Exception {
        School s = school("notif-redate");
        UUID zaid = student(s, "Zaid");
        TestUser p = parent(s, "notif-redate-p", zaid);
        UUID sessionId = UUID.randomUUID();
        save(s, sessionId, BuiltInSubjects.SIRA_ID, today(s), Line.of(zaid, "ABSENT"));

        LocalDate earlier = today(s).minusDays(5);
        save(s, sessionId, BuiltInSubjects.SIRA_ID, earlier, Line.of(zaid, "ABSENT"));

        JsonNode items = inbox(p).get("items");
        assertThat(items).hasSize(1);
        assertThat(items.get(0).get("body").asText()).isEqualTo("غاب عن حصة سيرة يوم " + earlier);
    }

    @Test
    void deletingTheSessionDeletesItsNotifications() throws Exception {
        School s = school("notif-delete");
        UUID zaid = student(s, "Zaid");
        TestUser p = parent(s, "notif-delete-p", zaid);
        UUID doomed = UUID.randomUUID();
        UUID kept = UUID.randomUUID();
        save(s, doomed, BuiltInSubjects.LESSON_ID, today(s), Line.of(zaid, "PRESENT"));
        save(s, kept, BuiltInSubjects.SIRA_ID, today(s), Line.of(zaid, "PRESENT"));
        assertThat(inbox(p).get("items")).hasSize(2);

        var r = api.delete(s.base() + "/sessions/" + doomed, s.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(204);

        JsonNode items = inbox(p).get("items");
        assertThat(items).hasSize(1);
        assertThat(items.get(0).get("sessionId").asText()).isEqualTo(kept.toString());
    }

    @Test
    void aStudentRemovedFromTheSessionLosesTheirNotification() throws Exception {
        School s = school("notif-removed");
        UUID zaid = student(s, "Zaid");
        UUID amina = student(s, "Amina");
        TestUser zaidsParent = parent(s, "notif-removed-z", zaid);
        TestUser aminasParent = parent(s, "notif-removed-a", amina);
        UUID sessionId = UUID.randomUUID();
        save(s, sessionId, BuiltInSubjects.LESSON_ID, today(s), Line.of(zaid, "PRESENT"), Line.of(amina, "PRESENT"));
        assertThat(inbox(zaidsParent).get("items")).hasSize(1);

        save(s, sessionId, BuiltInSubjects.LESSON_ID, today(s), Line.of(amina, "PRESENT"));

        assertThat(inbox(zaidsParent).get("items")).isEmpty();
        assertThat(inbox(aminasParent).get("items")).hasSize(1);
    }
}
