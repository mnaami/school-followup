package org.schoolfollowup.progress.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.progress.domain.RangeFormatter;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.quran.domain.Division;
import org.schoolfollowup.quran.domain.DivisionKind;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranReference;
import org.schoolfollowup.roster.domain.TrackingUnit;
import org.schoolfollowup.sessions.domain.BuiltInSubjects;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class ProgressIT {

    private static final JsonMapper MAPPER = new JsonMapper();
    /** The server's today: the institution's timezone (the default, Africa/Algiers), not UTC. */
    private static final LocalDate TODAY = LocalDate.now(ZoneId.of("Africa/Algiers"));

    @LocalServerPort
    int port;

    @Autowired
    QuranReference quran;

    @Autowired
    JdbcTemplate jdbc;

    Api api;

    record Ctx(UUID iid, TestUser admin, UUID cid, Map<Integer, UUID> levels) {
        String base() {
            return "/api/v1/institutions/" + iid;
        }
    }

    private Ctx seed(String prefix, Integer revisionIntervalDays) throws Exception {
        api = new Api(port);
        TestUser admin = TestUsers.register(api, prefix + "-admin");
        String interval = revisionIntervalDays == null ? "" : ",\"revisionIntervalDays\":" + revisionIntervalDays;
        var inst = api.post("/api/v1/institutions", admin.accessToken(),
            "{\"name\":\"Institution " + UUID.randomUUID() + "\",\"kind\":\"MOSQUE\"" + interval + "}");
        assertThat(inst.statusCode()).as(inst.body()).isEqualTo(201);
        UUID iid = UUID.fromString(api.json(inst).get("id").asText());
        var c = api.post("/api/v1/institutions/" + iid + "/classes", admin.accessToken(),
            "{\"name\":\"Class " + UUID.randomUUID() + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        UUID cid = UUID.fromString(api.json(c).get("id").asText());
        Map<Integer, UUID> levels = new HashMap<>();
        for (JsonNode l : api.json(api.get("/api/v1/institutions/" + iid + "/rating-scale", admin.accessToken()))) {
            levels.put(l.get("rank").asInt(), UUID.fromString(l.get("id").asText()));
        }
        return new Ctx(iid, admin, cid, levels);
    }

    private UUID student(Ctx ctx, String riwaya, String extra) throws Exception {
        var s = api.post(ctx.base() + "/students", ctx.admin().accessToken(),
            "{\"firstName\":\"Amine\",\"lastName\":\"Bakri\",\"gender\":\"MALE\",\"riwaya\":\"" + riwaya + "\","
                + "\"direction\":\"BACKWARD\",\"trackingUnit\":\"SMALL\",\"classId\":\"" + ctx.cid() + "\"" + extra + "}");
        assertThat(s.statusCode()).as(s.body()).isEqualTo(201);
        UUID id = UUID.fromString(api.json(s).get("id").asText());
        jdbc.update("update enrollment set start_date = start_date - 60 where student_id = ?", id);
        return id;
    }

    private Division division(Riwaya r, DivisionKind kind, int number) {
        return quran.structure(r).divisions(kind).get(number - 1);
    }

    private void record(Ctx ctx, UUID studentId, LocalDate date, String kind, int from, int to, int rank,
                        String attendance) throws Exception {
        Map<String, Object> e = new LinkedHashMap<>();
        e.put("id", UUID.randomUUID().toString());
        e.put("kind", kind);
        e.put("fromIdx", from);
        e.put("toIdx", to);
        e.put("ratingLevelId", ctx.levels().get(rank).toString());
        e.put("mistakesNote", "m-note");
        e.put("privateNote", "p-note");
        Map<String, Object> st = new LinkedHashMap<>();
        st.put("studentId", studentId.toString());
        st.put("attendance", attendance);
        st.put("teacherNote", "t-note");
        st.put("privateNote", "s-secret");
        st.put("entries", from == 0 ? List.of() : List.of(e));
        Map<String, Object> b = new LinkedHashMap<>();
        b.put("classId", ctx.cid().toString());
        b.put("subjectId", BuiltInSubjects.QURAN_ID.toString());
        b.put("date", date.toString());
        b.put("students", List.of(st));
        var r = api.put(ctx.base() + "/sessions/" + UUID.randomUUID(), ctx.admin().accessToken(),
            MAPPER.writeValueAsString(b));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }

    private JsonNode progress(Ctx ctx, UUID studentId) throws Exception {
        var r = api.get(ctx.base() + "/students/" + studentId + "/progress", ctx.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return api.json(r);
    }

    private String label(Riwaya r, TrackingUnit unit, int from, int to) {
        QuranStructure q = quran.structure(r);
        return RangeFormatter.format(q, unit, new AyahRange(from, to), AppLanguage.AR);
    }

    @Test
    void progressAfterSessions() throws Exception {
        Ctx ctx = seed("prg-after", null);
        UUID sid = student(ctx, "WARSH", "");
        Division t480 = division(Riwaya.WARSH, DivisionKind.THUMN, 480);
        Division t479 = division(Riwaya.WARSH, DivisionKind.THUMN, 479);
        Division t478 = division(Riwaya.WARSH, DivisionKind.THUMN, 478);
        record(ctx, sid, TODAY.minusDays(5), "NEW", t480.startIdx(), t480.endIdx(), 5, "PRESENT");
        record(ctx, sid, TODAY.minusDays(3), "NEW", t479.startIdx(), t479.endIdx(), 4, "PRESENT");

        JsonNode p = progress(ctx, sid);
        assertThat(p.get("studentId").asText()).isEqualTo(sid.toString());
        assertThat(p.get("riwaya").asText()).isEqualTo("WARSH");
        assertThat(p.get("direction").asText()).isEqualTo("BACKWARD");
        assertThat(p.get("trackingUnit").asText()).isEqualTo("SMALL");
        assertThat(p.get("percent").asDouble()).isEqualTo(0.0042); // 2 thumns of 480
        assertThat(p.get("targetPercent").isNull()).isTrue();
        assertThat(p.get("reached").get("fromIdx").asInt()).isEqualTo(t479.startIdx());
        assertThat(p.get("reached").get("toIdx").asInt()).isEqualTo(t479.endIdx());
        assertThat(p.get("reached").get("label").asText())
            .isEqualTo(label(Riwaya.WARSH, TrackingUnit.SMALL, t479.startIdx(), t479.endIdx()));
        assertThat(p.get("nextNew").get("fromIdx").asInt()).isEqualTo(t478.startIdx());
        assertThat(p.get("nextNew").get("toIdx").asInt()).isEqualTo(t478.endIdx());
        assertThat(p.get("nextNew").get("label").asText())
            .isEqualTo(label(Riwaya.WARSH, TrackingUnit.SMALL, t478.startIdx(), t478.endIdx()));
        assertThat(p.get("memorized")).hasSize(1);
        assertThat(p.get("memorized").get(0).get("fromIdx").asInt()).isEqualTo(t479.startIdx());
        assertThat(p.get("memorized").get(0).get("toIdx").asInt()).isEqualTo(t480.endIdx());
        assertThat(p.get("hizbs")).hasSize(60);
        assertThat(p.get("hizbs").get(59).get("number").asInt()).isEqualTo(60);
        assertThat(p.get("hizbs").get(59).get("memorizedFraction").asDouble()).isCloseTo(
            (double) (t479.endIdx() - t479.startIdx() + 1 + t480.endIdx() - t480.startIdx() + 1)
                / (t480.endIdx() - division(Riwaya.WARSH, DivisionKind.HIZB, 60).startIdx() + 1),
            org.assertj.core.data.Offset.offset(1e-9));
        assertThat(p.get("hizbs").get(0).get("memorizedFraction").asDouble()).isZero();
        assertThat(p.get("needsRevision")).isEmpty();
    }

    @Test
    void percentSnapsToExactFraction() throws Exception {
        Ctx ctx = seed("prg-snap", null);
        UUID sid = student(ctx, "WARSH", "");
        Division first = division(Riwaya.WARSH, DivisionKind.THUMN, 472);
        Division last = division(Riwaya.WARSH, DivisionKind.THUMN, 480);
        record(ctx, sid, TODAY.minusDays(2), "NEW", first.startIdx(), last.endIdx(), 5, "PRESENT");

        // 9 of 480 thumns = 0.01875 exactly: HALF_UP gives 0.0188 only if float noise is snapped away first
        assertThat(progress(ctx, sid).get("percent").asText()).isEqualTo("0.0188");
    }

    @Test
    void failedNewNotCounted() throws Exception {
        Ctx ctx = seed("prg-fail", null);
        UUID sid = student(ctx, "WARSH", "");
        Division t480 = division(Riwaya.WARSH, DivisionKind.THUMN, 480);
        record(ctx, sid, TODAY.minusDays(2), "NEW", t480.startIdx(), t480.endIdx(), 1, "PRESENT");

        JsonNode p = progress(ctx, sid);
        assertThat(p.get("percent").asDouble()).isZero();
        assertThat(p.get("reached").isNull()).isTrue();
        assertThat(p.get("memorized")).isEmpty();
        assertThat(p.get("needsRevision")).isEmpty();
        assertThat(p.get("nextNew").get("fromIdx").asInt()).isEqualTo(t480.startIdx());
        assertThat(p.get("nextNew").get("toIdx").asInt()).isEqualTo(t480.endIdx());
    }

    @Test
    void revisionDueAfterInterval() throws Exception {
        Ctx ctx = seed("prg-rev", 1);
        UUID sid = student(ctx, "WARSH", "");
        Division t480 = division(Riwaya.WARSH, DivisionKind.THUMN, 480);
        LocalDate d = TODAY.minusDays(3);
        record(ctx, sid, d, "NEW", t480.startIdx(), t480.endIdx(), 5, "PRESENT");

        JsonNode p = progress(ctx, sid);
        assertThat(p.get("needsRevision")).hasSize(1);
        JsonNode r = p.get("needsRevision").get(0);
        assertThat(r.get("fromIdx").asInt()).isEqualTo(t480.startIdx());
        assertThat(r.get("toIdx").asInt()).isEqualTo(t480.endIdx());
        assertThat(r.get("label").asText())
            .isEqualTo(label(Riwaya.WARSH, TrackingUnit.SMALL, t480.startIdx(), t480.endIdx()));
        assertThat(r.get("since").asText()).isEqualTo(d.toString());
        assertThat(r.get("weak").asBoolean()).isFalse();
        assertThat(p.get("hizbs").get(59).get("needsRevision").asBoolean()).isTrue();
        assertThat(p.get("hizbs").get(0).get("needsRevision").asBoolean()).isFalse();
    }

    @Test
    void targetPercentWithTarget() throws Exception {
        Ctx ctx = seed("prg-target", null);
        Division t480 = division(Riwaya.WARSH, DivisionKind.THUMN, 480);
        Division t479 = division(Riwaya.WARSH, DivisionKind.THUMN, 479);
        UUID sid = student(ctx, "WARSH",
            ",\"targetFromIdx\":" + t479.startIdx() + ",\"targetToIdx\":" + t480.endIdx());
        record(ctx, sid, TODAY.minusDays(2), "NEW", t480.startIdx(), t480.endIdx(), 5, "PRESENT");

        JsonNode p = progress(ctx, sid);
        assertThat(p.get("percent").asDouble()).isEqualTo(0.0021); // 1 thumn of 480
        assertThat(p.get("targetPercent").asDouble()).isEqualTo(0.5);
        // The next range stays inside the target.
        assertThat(p.get("nextNew").get("fromIdx").asInt()).isEqualTo(t479.startIdx());
    }

    @Test
    void historyNewestFirstWithAttendance() throws Exception {
        Ctx ctx = seed("prg-hist", null);
        UUID sid = student(ctx, "WARSH", "");
        Division t480 = division(Riwaya.WARSH, DivisionKind.THUMN, 480);
        Division t479 = division(Riwaya.WARSH, DivisionKind.THUMN, 479);
        Division t478 = division(Riwaya.WARSH, DivisionKind.THUMN, 478);
        var bl = api.post(ctx.base() + "/students/" + sid + "/baseline", ctx.admin().accessToken(),
            "{\"date\":\"" + TODAY.minusDays(9) + "\",\"ranges\":[{\"fromIdx\":" + t480.startIdx() + ",\"toIdx\":"
                + t480.endIdx() + "}]}");
        assertThat(bl.statusCode()).as(bl.body()).isEqualTo(200);
        record(ctx, sid, TODAY.minusDays(5), "NEW", t479.startIdx(), t479.endIdx(), 5, "PRESENT");
        record(ctx, sid, TODAY.minusDays(4), "NEW", 0, 0, 5, "ABSENT");
        record(ctx, sid, TODAY.minusDays(2), "NEW", t478.startIdx(), t478.endIdx(), 3, "LATE");

        var r = api.get(ctx.base() + "/students/" + sid + "/history", ctx.admin().accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        JsonNode h = api.json(r);
        JsonNode entries = h.get("entries");
        assertThat(entries).hasSize(3);
        assertThat(entries.get(0).get("date").asText()).isEqualTo(TODAY.minusDays(2).toString());
        assertThat(entries.get(0).get("kind").asText()).isEqualTo("NEW");
        assertThat(entries.get(0).get("fromIdx").asInt()).isEqualTo(t478.startIdx());
        assertThat(entries.get(0).get("ratingLabel").asText()).isEqualTo("متوسط");
        assertThat(entries.get(0).get("label").asText())
            .isEqualTo(label(Riwaya.WARSH, TrackingUnit.SMALL, t478.startIdx(), t478.endIdx()));
        assertThat(entries.get(0).get("mistakesNote").asText()).isEqualTo("m-note");
        assertThat(entries.get(0).get("privateNote").asText()).isEqualTo("p-note");
        assertThat(entries.get(0).get("sessionId").isNull()).isFalse();
        assertThat(entries.get(1).get("date").asText()).isEqualTo(TODAY.minusDays(5).toString());
        assertThat(entries.get(2).get("kind").asText()).isEqualTo("BASELINE");
        assertThat(entries.get(2).get("ratingLabel").isNull()).isTrue();
        assertThat(entries.get(2).get("sessionId").isNull()).isTrue();

        JsonNode att = h.get("attendance");
        assertThat(att).hasSize(3);
        assertThat(att.get(0).get("date").asText()).isEqualTo(TODAY.minusDays(2).toString());
        assertThat(att.get(0).get("attendance").asText()).isEqualTo("LATE");
        assertThat(att.get(0).get("classId").asText()).isEqualTo(ctx.cid().toString());
        assertThat(att.get(0).get("subjectId").asText()).isEqualTo(BuiltInSubjects.QURAN_ID.toString());
        assertThat(att.get(0).get("teacherNote").asText()).isEqualTo("t-note");
        assertThat(att.get(0).get("privateNote").asText()).isEqualTo("s-secret");
        assertThat(att.get(1).get("attendance").asText()).isEqualTo("ABSENT");
        assertThat(att.get(2).get("attendance").asText()).isEqualTo("PRESENT");

        var f = api.get(ctx.base() + "/students/" + sid + "/history?from=" + TODAY.minusDays(5) + "&to="
            + TODAY.minusDays(4), ctx.admin().accessToken());
        JsonNode filtered = api.json(f);
        assertThat(filtered.get("entries")).hasSize(1);
        assertThat(filtered.get("attendance")).hasSize(2);
    }

    @Test
    void hafsStudentUsesRub() throws Exception {
        Ctx ctx = seed("prg-hafs", null);
        UUID sid = student(ctx, "HAFS", "");
        Division r240 = division(Riwaya.HAFS, DivisionKind.RUB, 240);
        Division r239 = division(Riwaya.HAFS, DivisionKind.RUB, 239);
        record(ctx, sid, TODAY.minusDays(2), "NEW", r240.startIdx(), r240.endIdx(), 5, "PRESENT");

        JsonNode p = progress(ctx, sid);
        assertThat(p.get("riwaya").asText()).isEqualTo("HAFS");
        assertThat(p.get("percent").asDouble()).isEqualTo(0.0042); // 1 rub of 240
        assertThat(p.get("reached").get("toIdx").asInt()).isEqualTo(r240.endIdx());
        assertThat(r240.endIdx()).isEqualTo(6236);
        assertThat(p.get("nextNew").get("fromIdx").asInt()).isEqualTo(r239.startIdx());
        assertThat(p.get("nextNew").get("label").asText())
            .isEqualTo(label(Riwaya.HAFS, TrackingUnit.SMALL, r239.startIdx(), r239.endIdx()));
    }

    @Test
    void unknownStudentIs404() throws Exception {
        Ctx ctx = seed("prg-404", null);
        var r = api.get(ctx.base() + "/students/" + UUID.randomUUID() + "/progress", ctx.admin().accessToken());
        assertThat(r.statusCode()).isEqualTo(404);
        var h = api.get(ctx.base() + "/students/" + UUID.randomUUID() + "/history", ctx.admin().accessToken());
        assertThat(h.statusCode()).isEqualTo(404);
    }
}
