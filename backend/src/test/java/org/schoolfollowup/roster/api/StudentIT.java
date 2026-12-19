package org.schoolfollowup.roster.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import tools.jackson.databind.JsonNode;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class StudentIT {

    @LocalServerPort
    int port;

    @Autowired
    MembershipRepository memberships;

    @Autowired
    JdbcTemplate jdbc;

    private String students(UUID iid) {
        return "/api/v1/institutions/" + iid + "/students";
    }

    private String classes(UUID iid) {
        return "/api/v1/institutions/" + iid + "/classes";
    }

    private String newClass(Api api, TestUser admin, UUID iid, String name) throws Exception {
        var r = api.post(classes(iid), admin.accessToken(), "{\"name\":\"" + name + "-" + UUID.randomUUID() + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(201);
        return api.json(r).get("id").asText();
    }

    private String body(String extra) {
        return "{\"firstName\":\"أحمد\",\"lastName\":\"بن علي\",\"gender\":\"MALE\"" + (extra.isEmpty() ? "" : "," + extra) + "}";
    }

    private JsonNode createStudent(Api api, TestUser admin, UUID iid, String extra) throws Exception {
        var r = api.post(students(iid), admin.accessToken(), body(extra));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(201);
        return api.json(r);
    }

    private JsonNode get(Api api, TestUser u, String url) throws Exception {
        var r = api.get(url, u.accessToken());
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        return api.json(r);
    }

    private int openEnrollments(String sid) {
        return jdbc.queryForObject("select count(*) from enrollment where student_id = ?::uuid and end_date is null",
            Integer.class, sid);
    }

    @Test
    void createWithClass() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-cwc");
        UUID iid = TestTenants.institution(api, admin);
        String cid = newClass(api, admin, iid, "C");
        JsonNode s = createStudent(api, admin, iid, "\"classId\":\"" + cid + "\"");
        assertThat(s.get("classId").asText()).isEqualTo(cid);
        assertThat(s.get("active").asBoolean()).isTrue();
        assertThat(s.get("direction").asText()).isEqualTo("BACKWARD");
        assertThat(s.get("trackingUnit").asText()).isEqualTo("SMALL");
        assertThat(s.get("firstName").asText()).isEqualTo("أحمد");

        JsonNode list = get(api, admin, students(iid));
        assertThat(list.size()).isEqualTo(1);
        assertThat(list.get(0).get("classId").asText()).isEqualTo(cid);
        assertThat(get(api, admin, students(iid) + "?classId=" + cid).size()).isEqualTo(1);
        assertThat(get(api, admin, classes(iid) + "/" + cid).get("studentCount").asInt()).isEqualTo(1);
    }

    @Test
    void createWithoutClassAndFilter() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-nc");
        UUID iid = TestTenants.institution(api, admin);
        String cid = newClass(api, admin, iid, "C");
        JsonNode s = createStudent(api, admin, iid, "");
        assertThat(s.get("classId").isNull()).isTrue();
        assertThat(get(api, admin, students(iid)).size()).isEqualTo(1);
        assertThat(get(api, admin, students(iid) + "?classId=" + cid).size()).isZero();

        // move-class with no open enrollment just enrolls
        var r = api.post(students(iid) + "/" + s.get("id").asText() + "/move-class", admin.accessToken(),
            "{\"classId\":\"" + cid + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        assertThat(api.json(r).get("classId").asText()).isEqualTo(cid);
        assertThat(get(api, admin, students(iid) + "?classId=" + cid).size()).isEqualTo(1);
    }

    @Test
    void effectiveRiwayaFallsBack() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-rw");
        UUID iid = TestTenants.institution(api, admin);
        JsonNode s = createStudent(api, admin, iid, "");
        assertThat(s.get("riwaya").isNull()).isTrue();
        assertThat(s.get("effectiveRiwaya").asText()).isEqualTo("WARSH");
        JsonNode h = createStudent(api, admin, iid, "\"riwaya\":\"hafs\"");
        assertThat(h.get("riwaya").asText()).isEqualTo("HAFS");
        assertThat(h.get("effectiveRiwaya").asText()).isEqualTo("HAFS");
        assertThat(get(api, admin, students(iid) + "/" + h.get("id").asText()).get("effectiveRiwaya").asText()).isEqualTo("HAFS");
    }

    @Test
    void validation() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-val");
        UUID iid = TestTenants.institution(api, admin);
        String t = admin.accessToken();
        String future = LocalDate.now().plusDays(3).toString();
        String[] bad = {
            "{\"lastName\":\"x\",\"gender\":\"MALE\"}",
            "{\"firstName\":\"  \",\"lastName\":\"x\",\"gender\":\"MALE\"}",
            "{\"firstName\":\"" + "a".repeat(201) + "\",\"lastName\":\"x\",\"gender\":\"MALE\"}",
            "{\"firstName\":\"a\",\"gender\":\"MALE\"}",
            "{\"firstName\":\"a\",\"lastName\":\"x\"}",
            "{\"firstName\":\"a\",\"lastName\":\"x\",\"gender\":\"OTHER\"}",
            body("\"direction\":\"SIDEWAYS\""),
            body("\"trackingUnit\":\"PAGE\""),
            body("\"riwaya\":\"QALOON\""),
            body("\"birthDate\":\"" + future + "\""),
            body("\"birthDate\":\"not-a-date\""),
            body("\"classId\":\"nope\""),
            body("\"targetFromIdx\":5"),
            body("\"targetFromIdx\":10,\"targetToIdx\":5"),
            body("\"riwaya\":\"WARSH\",\"targetFromIdx\":1,\"targetToIdx\":6215"),
        };
        for (String b : bad) {
            var r = api.post(students(iid), t, b);
            assertThat(r.statusCode()).as(b + " -> " + r.body()).isEqualTo(400);
        }
        var ok = api.post(students(iid), t, "{\"firstName\":\" a \",\"lastName\":\"x\",\"gender\":\"female\","
            + "\"birthDate\":\"2015-04-01\",\"direction\":\"forward\",\"trackingUnit\":\"juz\","
            + "\"targetFromIdx\":1,\"targetToIdx\":6214}");
        assertThat(ok.statusCode()).as(ok.body()).isEqualTo(201);
        JsonNode s = api.json(ok);
        assertThat(s.get("firstName").asText()).isEqualTo("a");
        assertThat(s.get("gender").asText()).isEqualTo("FEMALE");
        assertThat(s.get("direction").asText()).isEqualTo("FORWARD");
        assertThat(s.get("trackingUnit").asText()).isEqualTo("JUZ");
        assertThat(s.get("birthDate").asText()).isEqualTo("2015-04-01");
        assertThat(s.get("targetToIdx").asInt()).isEqualTo(6214);
    }

    @Test
    void putReplacesEditableFields() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-put");
        UUID iid = TestTenants.institution(api, admin);
        String cid = newClass(api, admin, iid, "C");
        JsonNode s = createStudent(api, admin, iid, "\"classId\":\"" + cid + "\",\"riwaya\":\"HAFS\",\"targetFromIdx\":1,\"targetToIdx\":10");
        String url = students(iid) + "/" + s.get("id").asText();
        var r = api.put(url, admin.accessToken(),
            "{\"firstName\":\"سعيد\",\"lastName\":\"ب\",\"gender\":\"MALE\",\"direction\":\"FORWARD\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        JsonNode u = api.json(r);
        assertThat(u.get("firstName").asText()).isEqualTo("سعيد");
        assertThat(u.get("riwaya").isNull()).isTrue();
        assertThat(u.get("targetFromIdx").isNull()).isTrue();
        assertThat(u.get("trackingUnit").asText()).isEqualTo("SMALL");
        assertThat(u.get("classId").asText()).isEqualTo(cid);
        assertThat(api.put(url, admin.accessToken(), "{\"firstName\":\"x\"}").statusCode()).isEqualTo(400);

        // allowed on an inactive student, which stays inactive
        assertThat(api.delete(url, admin.accessToken()).statusCode()).isEqualTo(204);
        var again = api.put(url, admin.accessToken(), "{\"firstName\":\"fix\",\"lastName\":\"ب\",\"gender\":\"MALE\"}");
        assertThat(again.statusCode()).isEqualTo(200);
        assertThat(api.json(again).get("active").asBoolean()).isFalse();
    }

    @Test
    void moveClass() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-mv");
        UUID iid = TestTenants.institution(api, admin);
        String c1 = newClass(api, admin, iid, "A");
        String c2 = newClass(api, admin, iid, "B");
        JsonNode s = createStudent(api, admin, iid, "\"classId\":\"" + c1 + "\"");
        String sid = s.get("id").asText();
        var r = api.post(students(iid) + "/" + sid + "/move-class", admin.accessToken(), "{\"classId\":\"" + c2 + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        assertThat(api.json(r).get("classId").asText()).isEqualTo(c2);

        JsonNode hist = get(api, admin, students(iid) + "/" + sid + "/enrollments");
        assertThat(hist.size()).isEqualTo(2);
        assertThat(hist.get(0).get("classId").asText()).isEqualTo(c1);
        assertThat(hist.get(0).get("endDate").isNull()).isFalse();
        assertThat(hist.get(1).get("classId").asText()).isEqualTo(c2);
        assertThat(hist.get(1).get("endDate").isNull()).isTrue();
        assertThat(openEnrollments(sid)).isEqualTo(1);
        assertThat(get(api, admin, students(iid) + "/" + sid).get("classId").asText()).isEqualTo(c2);
        assertThat(get(api, admin, classes(iid) + "/" + c1).get("studentCount").asInt()).isZero();
        assertThat(get(api, admin, classes(iid) + "/" + c2).get("studentCount").asInt()).isEqualTo(1);
    }

    @Test
    void moveWithExplicitDate() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-md");
        UUID iid = TestTenants.institution(api, admin);
        String c1 = newClass(api, admin, iid, "A");
        String c2 = newClass(api, admin, iid, "B");
        String c3 = newClass(api, admin, iid, "C");
        String sid = createStudent(api, admin, iid, "\"classId\":\"" + c1 + "\"").get("id").asText();
        String url = students(iid) + "/" + sid + "/move-class";
        // backdate the enrollment so a later (but not future) move date exists
        jdbc.update("update enrollment set start_date = start_date - 20 where student_id = ?::uuid", sid);
        // same day as the open enrollment started: allowed
        String start = get(api, admin, students(iid) + "/" + sid + "/enrollments").get(0).get("startDate").asText();
        var r = api.post(url, admin.accessToken(), "{\"classId\":\"" + c2 + "\",\"date\":\"" + start + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        JsonNode hist = get(api, admin, students(iid) + "/" + sid + "/enrollments");
        assertThat(hist.size()).isEqualTo(2);
        assertThat(hist.get(0).get("endDate").asText()).isEqualTo(start);
        assertThat(hist.get(1).get("startDate").asText()).isEqualTo(start);
        assertThat(hist.get(1).get("classId").asText()).isEqualTo(c2);
        // a later date
        String later = LocalDate.parse(start).plusDays(10).toString();
        r = api.post(url, admin.accessToken(), "{\"classId\":\"" + c3 + "\",\"date\":\"" + later + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        hist = get(api, admin, students(iid) + "/" + sid + "/enrollments");
        assertThat(hist.size()).isEqualTo(3);
        assertThat(hist.get(1).get("endDate").asText()).isEqualTo(later);
        assertThat(openEnrollments(sid)).isEqualTo(1);
        assertThat(api.post(url, admin.accessToken(), "{\"classId\":\"" + c1 + "\",\"date\":\"garbage\"}").statusCode()).isEqualTo(400);
    }

    @Test
    void moveToSameClass400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-same");
        UUID iid = TestTenants.institution(api, admin);
        String c1 = newClass(api, admin, iid, "A");
        String sid = createStudent(api, admin, iid, "\"classId\":\"" + c1 + "\"").get("id").asText();
        var r = api.post(students(iid) + "/" + sid + "/move-class", admin.accessToken(), "{\"classId\":\"" + c1 + "\"}");
        assertThat(r.statusCode()).isEqualTo(400);
        assertThat(openEnrollments(sid)).isEqualTo(1);
    }

    @Test
    void moveToArchivedClass400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-arch");
        UUID iid = TestTenants.institution(api, admin);
        String c1 = newClass(api, admin, iid, "A");
        String c2 = newClass(api, admin, iid, "B");
        api.delete(classes(iid) + "/" + c2, admin.accessToken());
        String sid = createStudent(api, admin, iid, "\"classId\":\"" + c1 + "\"").get("id").asText();
        var r = api.post(students(iid) + "/" + sid + "/move-class", admin.accessToken(), "{\"classId\":\"" + c2 + "\"}");
        assertThat(r.statusCode()).isEqualTo(400);
        assertThat(r.body()).contains("Class is archived");
        assertThat(api.post(students(iid), admin.accessToken(), body("\"classId\":\"" + c2 + "\"")).statusCode()).isEqualTo(400);
    }

    @Test
    void moveBeforeStart400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-before");
        UUID iid = TestTenants.institution(api, admin);
        String c1 = newClass(api, admin, iid, "A");
        String c2 = newClass(api, admin, iid, "B");
        String sid = createStudent(api, admin, iid, "\"classId\":\"" + c1 + "\"").get("id").asText();
        String start = get(api, admin, students(iid) + "/" + sid + "/enrollments").get(0).get("startDate").asText();
        String before = LocalDate.parse(start).minusDays(1).toString();
        var r = api.post(students(iid) + "/" + sid + "/move-class", admin.accessToken(),
            "{\"classId\":\"" + c2 + "\",\"date\":\"" + before + "\"}");
        assertThat(r.statusCode()).isEqualTo(400);
        assertThat(openEnrollments(sid)).isEqualTo(1);
    }

    @Test
    void moveWithFutureDate400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-future");
        UUID iid = TestTenants.institution(api, admin);
        String c1 = newClass(api, admin, iid, "A");
        String c2 = newClass(api, admin, iid, "B");
        String sid = createStudent(api, admin, iid, "\"classId\":\"" + c1 + "\"").get("id").asText();
        String tomorrow = LocalDate.now(java.time.ZoneId.of("Africa/Algiers")).plusDays(1).toString();
        var r = api.post(students(iid) + "/" + sid + "/move-class", admin.accessToken(),
            "{\"classId\":\"" + c2 + "\",\"date\":\"" + tomorrow + "\"}");
        assertThat(r.statusCode()).isEqualTo(400);
        assertThat(api.json(r).get("detail").asText()).isEqualTo("date must not be in the future");
        assertThat(openEnrollments(sid)).isEqualTo(1);
        assertThat(get(api, admin, students(iid) + "/" + sid).get("classId").asText()).isEqualTo(c1);
    }

    @Test
    void moveInactiveStudent400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-inact");
        UUID iid = TestTenants.institution(api, admin);
        String c1 = newClass(api, admin, iid, "A");
        String sid = createStudent(api, admin, iid, "").get("id").asText();
        api.delete(students(iid) + "/" + sid, admin.accessToken());
        var r = api.post(students(iid) + "/" + sid + "/move-class", admin.accessToken(), "{\"classId\":\"" + c1 + "\"}");
        assertThat(r.statusCode()).isEqualTo(400);
    }

    @Test
    void deactivateClosesEnrollment() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-deact");
        UUID iid = TestTenants.institution(api, admin);
        String cid = newClass(api, admin, iid, "A");
        String sid = createStudent(api, admin, iid, "\"classId\":\"" + cid + "\"").get("id").asText();
        assertThat(api.delete(students(iid) + "/" + sid, admin.accessToken()).statusCode()).isEqualTo(204);
        assertThat(api.delete(students(iid) + "/" + sid, admin.accessToken()).statusCode()).isEqualTo(204);
        assertThat(get(api, admin, students(iid)).size()).isZero();
        assertThat(get(api, admin, students(iid) + "?active=false").size()).isEqualTo(1);
        JsonNode got = get(api, admin, students(iid) + "/" + sid);
        assertThat(got.get("active").asBoolean()).isFalse();
        assertThat(got.get("classId").isNull()).isTrue();
        assertThat(openEnrollments(sid)).isZero();
        JsonNode hist = get(api, admin, students(iid) + "/" + sid + "/enrollments");
        assertThat(hist.size()).isEqualTo(1);
        assertThat(hist.get(0).get("endDate").isNull()).isFalse();
        assertThat(get(api, admin, classes(iid) + "/" + cid).get("studentCount").asInt()).isZero();
    }

    @Test
    void foreignClassId404() throws Exception {
        var api = new Api(port);
        var a = TestUsers.register(api, "stu-fa");
        var b = TestUsers.register(api, "stu-fb");
        UUID ia = TestTenants.institution(api, a);
        UUID ib = TestTenants.institution(api, b);
        String cidB = newClass(api, b, ib, "B");
        var r = api.post(students(ia), a.accessToken(), body("\"classId\":\"" + cidB + "\""));
        assertThat(r.statusCode()).isEqualTo(404);
        assertThat(get(api, a, students(ia)).size()).isZero();
        String sid = createStudent(api, a, ia, "").get("id").asText();
        assertThat(api.post(students(ia) + "/" + sid + "/move-class", a.accessToken(), "{\"classId\":\"" + cidB + "\"}")
            .statusCode()).isEqualTo(404);
        assertThat(api.get(students(ia) + "?classId=" + cidB, a.accessToken()).statusCode()).isEqualTo(404);
        assertThat(openEnrollments(sid)).isZero();
    }

    @Test
    void crossTenantStudent404() throws Exception {
        var api = new Api(port);
        var a = TestUsers.register(api, "stu-xa");
        var b = TestUsers.register(api, "stu-xb");
        UUID ia = TestTenants.institution(api, a);
        UUID ib = TestTenants.institution(api, b);
        String sidB = createStudent(api, b, ib, "").get("id").asText();
        String cidA = newClass(api, a, ia, "A");
        String t = a.accessToken();
        assertThat(api.get(students(ib), t).statusCode()).isEqualTo(404);
        assertThat(api.get(students(ia) + "/" + sidB, t).statusCode()).isEqualTo(404);
        assertThat(api.put(students(ia) + "/" + sidB, t, body("")).statusCode()).isEqualTo(404);
        assertThat(api.delete(students(ia) + "/" + sidB, t).statusCode()).isEqualTo(404);
        assertThat(api.get(students(ia) + "/" + sidB + "/enrollments", t).statusCode()).isEqualTo(404);
        assertThat(api.post(students(ia) + "/" + sidB + "/move-class", t, "{\"classId\":\"" + cidA + "\"}").statusCode())
            .isEqualTo(404);
        assertThat(openEnrollments(sidB)).isZero();
    }

    @Test
    void teacherCanManageAndMemberCanRead() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-r-adm");
        var teacher = TestUsers.register(api, "stu-r-t");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);
        var r = api.post(students(iid), teacher.accessToken(), body(""));
        assertThat(r.statusCode()).isEqualTo(201);
        String sid = api.json(r).get("id").asText();
        assertThat(api.put(students(iid) + "/" + sid, teacher.accessToken(), body("")).statusCode()).isEqualTo(200);
        assertThat(api.get(students(iid) + "/" + sid + "/enrollments", teacher.accessToken()).statusCode()).isEqualTo(200);
        assertThat(api.delete(students(iid) + "/" + sid, teacher.accessToken()).statusCode()).isEqualTo(204);
    }

    @Test
    void archiveClassWithStudents400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-ac");
        UUID iid = TestTenants.institution(api, admin);
        String c1 = newClass(api, admin, iid, "A");
        String c2 = newClass(api, admin, iid, "B");
        String sid = createStudent(api, admin, iid, "\"classId\":\"" + c1 + "\"").get("id").asText();
        var r = api.delete(classes(iid) + "/" + c1, admin.accessToken());
        assertThat(r.statusCode()).isEqualTo(400);
        assertThat(api.post(students(iid) + "/" + sid + "/move-class", admin.accessToken(), "{\"classId\":\"" + c2 + "\"}")
            .statusCode()).isEqualTo(200);
        assertThat(api.delete(classes(iid) + "/" + c1, admin.accessToken()).statusCode()).isEqualTo(204);
    }

    @Test
    void listHasNoDuplicatesAndIsOrdered() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-list");
        UUID iid = TestTenants.institution(api, admin);
        String c1 = newClass(api, admin, iid, "A");
        String c2 = newClass(api, admin, iid, "B");
        String sid = createStudent(api, admin, iid, "\"classId\":\"" + c1 + "\"").get("id").asText();
        api.post(students(iid) + "/" + sid + "/move-class", admin.accessToken(), "{\"classId\":\"" + c2 + "\"}");
        createStudent(api, admin, iid, "");
        JsonNode list = get(api, admin, students(iid));
        assertThat(list.size()).isEqualTo(2);
        assertThat(get(api, admin, students(iid) + "?classId=" + c1).size()).isZero();
        assertThat(get(api, admin, students(iid) + "?classId=" + c2).size()).isEqualTo(1);
    }

    @Test
    void riwayaLockedAfterEntries() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "stu-riwaya-lock");
        UUID iid = TestTenants.institution(api, admin);
        JsonNode s = createStudent(api, admin, iid, "\"riwaya\":\"HAFS\"");
        String url = students(iid) + "/" + s.get("id").asText();
        // No entries yet: the riwaya may change freely.
        assertThat(api.put(url, admin.accessToken(), body("\"riwaya\":\"WARSH\"")).statusCode()).isEqualTo(200);

        var baseline = api.post(url + "/baseline", admin.accessToken(), "{\"ranges\":[{\"fromIdx\":1,\"toIdx\":10}]}");
        assertThat(baseline.statusCode()).as(baseline.body()).isEqualTo(200);

        var locked = api.put(url, admin.accessToken(), body("\"riwaya\":\"HAFS\""));
        assertThat(locked.statusCode()).as(locked.body()).isEqualTo(400);
        assertThat(locked.body()).contains("Riwaya cannot change after Quran entries are recorded");
        assertThat(get(api, admin, url).get("riwaya").asText()).isEqualTo("WARSH");

        // Same effective riwaya (own WARSH -> inherited default WARSH) and other edits stay allowed.
        assertThat(api.put(url, admin.accessToken(), body("")).statusCode()).isEqualTo(200);
        assertThat(api.put(url, admin.accessToken(), body("\"riwaya\":\"WARSH\",\"direction\":\"FORWARD\""))
            .statusCode()).isEqualTo(200);
    }
}
