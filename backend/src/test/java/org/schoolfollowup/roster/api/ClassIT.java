package org.schoolfollowup.roster.api;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.UUID;
import org.hibernate.SessionFactory;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.common.api.ConflictException;
import org.schoolfollowup.roster.domain.ClassService;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.schoolfollowup.tenancy.domain.MembershipStatus;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import tools.jackson.databind.JsonNode;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class ClassIT {

    @LocalServerPort
    int port;

    @Autowired
    MembershipRepository memberships;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    ClassService classService;

    @Autowired
    jakarta.persistence.EntityManagerFactory emf;

    private String base(UUID iid) {
        return "/api/v1/institutions/" + iid + "/classes";
    }

    private String body(String name) {
        return "{\"name\":\"" + name + "\"}";
    }

    private JsonNode create(Api api, TestUser admin, UUID iid, String name) throws Exception {
        var r = api.post(base(iid), admin.accessToken(), body(name));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(201);
        return api.json(r);
    }

    private String ids(UUID... ids) {
        StringBuilder sb = new StringBuilder("{\"userIds\":[");
        for (int i = 0; i < ids.length; i++) {
            sb.append(i > 0 ? "," : "").append('"').append(ids[i]).append('"');
        }
        return sb.append("]}").toString();
    }

    @Test
    void crud() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-admin");
        UUID iid = TestTenants.institution(api, admin);

        var r = api.post(base(iid), admin.accessToken(), "{\"name\":\"  قسم الأحد  \",\"subjectHint\":\"حفظ\"}");
        assertThat(r.statusCode()).isEqualTo(201);
        JsonNode created = api.json(r);
        String cid = created.get("id").asText();
        assertThat(created.get("name").asText()).isEqualTo("قسم الأحد");
        assertThat(created.get("subjectHint").asText()).isEqualTo("حفظ");
        assertThat(created.get("archived").asBoolean()).isFalse();
        assertThat(created.get("studentCount").asInt()).isZero();

        var list = api.json(api.get(base(iid), admin.accessToken()));
        assertThat(list.size()).isEqualTo(1);
        assertThat(list.get(0).get("id").asText()).isEqualTo(cid);

        var put = api.put(base(iid) + "/" + cid, admin.accessToken(), "{\"name\":\"قسم الاثنين\",\"subjectHint\":null}");
        assertThat(put.statusCode()).isEqualTo(200);
        assertThat(api.json(put).get("name").asText()).isEqualTo("قسم الاثنين");
        assertThat(api.json(put).get("subjectHint").isNull()).isTrue();

        assertThat(api.delete(base(iid) + "/" + cid, admin.accessToken()).statusCode()).isEqualTo(204);
        assertThat(api.delete(base(iid) + "/" + cid, admin.accessToken()).statusCode()).isEqualTo(204);
        assertThat(api.json(api.get(base(iid), admin.accessToken())).size()).isZero();
        assertThat(api.json(api.get(base(iid) + "?archived=true", admin.accessToken())).size()).isEqualTo(1);
        var got = api.get(base(iid) + "/" + cid, admin.accessToken());
        assertThat(got.statusCode()).isEqualTo(200);
        assertThat(api.json(got).get("archived").asBoolean()).isTrue();
    }

    @Test
    void validation() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-val");
        UUID iid = TestTenants.institution(api, admin);
        assertThat(api.post(base(iid), admin.accessToken(), body("   ")).statusCode()).isEqualTo(400);
        assertThat(api.post(base(iid), admin.accessToken(), "{}").statusCode()).isEqualTo(400);
        assertThat(api.post(base(iid), admin.accessToken(), body("x".repeat(201))).statusCode()).isEqualTo(400);
        assertThat(api.post(base(iid), admin.accessToken(),
            "{\"name\":\"ok\",\"subjectHint\":\"" + "y".repeat(201) + "\"}").statusCode()).isEqualTo(400);
    }

    @Test
    void duplicateNameConflict() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-dup");
        UUID iid = TestTenants.institution(api, admin);
        create(api, admin, iid, "قسم الأحد");
        assertThat(api.post(base(iid), admin.accessToken(), body("قسم الأحد ")).statusCode()).isEqualTo(409);
        create(api, admin, iid, "Group A");
        assertThat(api.post(base(iid), admin.accessToken(), body("GROUP a")).statusCode()).isEqualTo(409);

        String other = create(api, admin, iid, "Other").get("id").asText();
        assertThat(api.put(base(iid) + "/" + other, admin.accessToken(), body("group A")).statusCode()).isEqualTo(409);
        assertThat(api.put(base(iid) + "/" + other, admin.accessToken(), body("OTHER")).statusCode()).isEqualTo(200);
    }

    @Test
    void archivedNameReusable() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-reuse");
        UUID iid = TestTenants.institution(api, admin);
        String cid = create(api, admin, iid, "Reusable").get("id").asText();
        assertThat(api.delete(base(iid) + "/" + cid, admin.accessToken()).statusCode()).isEqualTo(204);
        create(api, admin, iid, "Reusable");
    }

    @Test
    void sameNameInOtherInstitutionAllowed() throws Exception {
        var api = new Api(port);
        var a1 = TestUsers.register(api, "cls-i1");
        var a2 = TestUsers.register(api, "cls-i2");
        create(api, a1, TestTenants.institution(api, a1), "Shared");
        create(api, a2, TestTenants.institution(api, a2), "Shared");
    }

    @Test
    void assignTeachers() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-as-admin");
        var t1 = TestUsers.register(api, "cls-t1");
        var t2 = TestUsers.register(api, "cls-t2");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, t1, Role.TEACHER);
        TestTenants.addMember(memberships, iid, t2, Role.TEACHER);
        String cid = create(api, admin, iid, "Teach").get("id").asText();
        String url = base(iid) + "/" + cid + "/teachers";

        var r = api.put(url, admin.accessToken(), ids(t1.id(), t2.id(), t1.id()));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        assertThat(api.json(r).get("teacherIds").size()).isEqualTo(2);
        assertThat(api.json(api.get(base(iid) + "/" + cid, admin.accessToken())).get("teacherIds").toString())
            .contains(t1.id().toString(), t2.id().toString());

        r = api.put(url, admin.accessToken(), ids(t2.id()));
        assertThat(api.json(r).get("teacherIds").size()).isEqualTo(1);
        assertThat(api.json(api.get(base(iid), admin.accessToken())).get(0).get("teacherIds").toString())
            .contains(t2.id().toString()).doesNotContain(t1.id().toString());

        r = api.put(url, admin.accessToken(), ids());
        assertThat(r.statusCode()).isEqualTo(200);
        assertThat(api.json(r).get("teacherIds").size()).isZero();
    }

    @Test
    void assignNonTeacher400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-nt-admin");
        var onlyAdmin = TestUsers.register(api, "cls-nt-adm2");
        var disabled = TestUsers.register(api, "cls-nt-dis");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, onlyAdmin, Role.ADMIN);
        var m = TestTenants.addMember(memberships, iid, disabled, Role.TEACHER);
        m.change(m.getRoles(), MembershipStatus.DISABLED);
        memberships.save(m);
        String cid = create(api, admin, iid, "NT").get("id").asText();
        String url = base(iid) + "/" + cid + "/teachers";

        var r = api.put(url, admin.accessToken(), ids(onlyAdmin.id()));
        assertThat(r.statusCode()).isEqualTo(400);
        assertThat(r.body()).contains("User is not a teacher of this institution");
        assertThat(api.put(url, admin.accessToken(), ids(disabled.id())).statusCode()).isEqualTo(400);
    }

    @Test
    void assignForeignUser400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-fo-admin");
        var foreign = TestUsers.register(api, "cls-fo-t");
        var otherAdmin = TestUsers.register(api, "cls-fo-adm2");
        UUID iid = TestTenants.institution(api, admin);
        UUID other = TestTenants.institution(api, otherAdmin);
        TestTenants.addMember(memberships, other, foreign, Role.TEACHER);
        String cid = create(api, admin, iid, "FO").get("id").asText();
        var r = api.put(base(iid) + "/" + cid + "/teachers", admin.accessToken(), ids(foreign.id(), UUID.randomUUID()));
        assertThat(r.statusCode()).isEqualTo(400);
        assertThat(r.body()).contains("User is not a teacher of this institution");
    }

    @Test
    void assignToArchivedClass400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-ar-admin");
        UUID iid = TestTenants.institution(api, admin);
        String cid = create(api, admin, iid, "AR").get("id").asText();
        api.delete(base(iid) + "/" + cid, admin.accessToken());
        var r = api.put(base(iid) + "/" + cid + "/teachers", admin.accessToken(), ids());
        assertThat(r.statusCode()).isEqualTo(400);
        assertThat(r.body()).contains("Class is archived");
    }

    @Test
    void teacherCanList() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-tl-admin");
        var teacher = TestUsers.register(api, "cls-tl-t");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);
        String cid = create(api, admin, iid, "TL").get("id").asText();
        assertThat(api.json(api.get(base(iid), teacher.accessToken())).size()).isEqualTo(1);
        assertThat(api.get(base(iid) + "/" + cid, teacher.accessToken()).statusCode()).isEqualTo(200);
    }

    @Test
    void teacherCannotCreate403() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-tc-admin");
        var teacher = TestUsers.register(api, "cls-tc-t");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);
        String cid = create(api, admin, iid, "TC").get("id").asText();
        String t = teacher.accessToken();
        assertThat(api.post(base(iid), t, body("New")).statusCode()).isEqualTo(403);
        assertThat(api.put(base(iid) + "/" + cid, t, body("X")).statusCode()).isEqualTo(403);
        assertThat(api.delete(base(iid) + "/" + cid, t).statusCode()).isEqualTo(403);
        assertThat(api.put(base(iid) + "/" + cid + "/teachers", t, ids()).statusCode()).isEqualTo(403);
    }

    @Test
    void crossTenant404() throws Exception {
        var api = new Api(port);
        var a = TestUsers.register(api, "cls-x-a");
        var b = TestUsers.register(api, "cls-x-b");
        UUID ia = TestTenants.institution(api, a);
        UUID ib = TestTenants.institution(api, b);
        String cidB = create(api, b, ib, "B class").get("id").asText();
        String t = a.accessToken();
        assertThat(api.get(base(ib), t).statusCode()).isEqualTo(404);
        assertThat(api.get(base(ia) + "/" + cidB, t).statusCode()).isEqualTo(404);
        assertThat(api.put(base(ia) + "/" + cidB, t, body("Z")).statusCode()).isEqualTo(404);
        assertThat(api.delete(base(ia) + "/" + cidB, t).statusCode()).isEqualTo(404);
        assertThat(api.put(base(ia) + "/" + cidB + "/teachers", t, ids()).statusCode()).isEqualTo(404);
    }

    @Test
    void studentCountAndArchiveGuard() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-sc-admin");
        UUID iid = TestTenants.institution(api, admin);
        UUID cid = UUID.fromString(create(api, admin, iid, "SC").get("id").asText());
        UUID other = UUID.fromString(create(api, admin, iid, "SC2").get("id").asText());
        UUID sid = UUID.randomUUID();
        UUID sid2 = UUID.randomUUID();
        for (UUID s : new UUID[] {sid, sid2}) {
            jdbc.update("insert into student (id, institution_id, first_name, last_name, gender, created_at) "
                + "values (?, ?, 'A', 'B', 'MALE', now())", s, iid);
        }
        jdbc.update("insert into enrollment (id, student_id, class_id, start_date) values (?, ?, ?, current_date)",
            UUID.randomUUID(), sid, cid);
        // closed enrollment does not count
        jdbc.update("insert into enrollment (id, student_id, class_id, start_date, end_date) "
            + "values (?, ?, ?, current_date, current_date)", UUID.randomUUID(), sid2, cid);

        var list = api.json(api.get(base(iid), admin.accessToken()));
        for (JsonNode c : list) {
            assertThat(c.get("studentCount").asInt()).isEqualTo(c.get("id").asText().equals(cid.toString()) ? 1 : 0);
        }
        assertThat(api.json(api.get(base(iid) + "/" + cid, admin.accessToken())).get("studentCount").asInt()).isEqualTo(1);
        var r = api.delete(base(iid) + "/" + cid, admin.accessToken());
        assertThat(r.statusCode()).isEqualTo(400);
        assertThat(r.body()).contains("Class still has students");
        assertThat(api.delete(base(iid) + "/" + other, admin.accessToken()).statusCode()).isEqualTo(204);
    }

    @Test
    void missingUserIds400ButEmptyClears() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-mu");
        UUID iid = TestTenants.institution(api, admin);
        String cid = create(api, admin, iid, "MU").get("id").asText();
        String url = base(iid) + "/" + cid + "/teachers";
        assertThat(api.put(url, admin.accessToken(), "{}").statusCode()).isEqualTo(400);
        assertThat(api.put(url, admin.accessToken(), "{\"userIds\":null}").statusCode()).isEqualTo(400);
        assertThat(api.put(url, admin.accessToken(), "{\"userIds\":[]}").statusCode()).isEqualTo(200);
    }

    @Test
    void rosterLookupIndexesExist() {
        Integer n = jdbc.queryForObject("select count(*) from pg_indexes where indexname in "
            + "('class_teacher_user_idx', 'enrollment_student_idx')", Integer.class);
        assertThat(n).isEqualTo(2);
    }

    @Test
    void listUsesConstantQueries() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "cls-q-admin");
        var t1 = TestUsers.register(api, "cls-q-t1");
        var t2 = TestUsers.register(api, "cls-q-t2");
        UUID few = TestTenants.institution(api, admin);
        UUID many = TestTenants.institution(api, admin);
        for (UUID iid : new UUID[] {few, many}) {
            TestTenants.addMember(memberships, iid, t1, Role.TEACHER);
            TestTenants.addMember(memberships, iid, t2, Role.TEACHER);
        }
        fillWithTeachers(api, admin, few, 2, t1, t2);
        fillWithTeachers(api, admin, many, 12, t1, t2);

        SessionFactory sf = emf.unwrap(SessionFactory.class);
        api.get(base(few), admin.accessToken()); // warm up
        long small = listStatements(sf, api, admin, few);
        long large = listStatements(sf, api, admin, many);
        assertThat(api.json(api.get(base(many), admin.accessToken())).size()).isEqualTo(12);
        assertThat(api.json(api.get(base(many), admin.accessToken())).get(0).get("teacherIds").size()).isEqualTo(2);
        assertThat(large).as("statements for 12 classes vs 2").isEqualTo(small);
    }

    private void fillWithTeachers(Api api, TestUser admin, UUID iid, int n, TestUser t1, TestUser t2) throws Exception {
        for (int i = 0; i < n; i++) {
            String cid = create(api, admin, iid, "Q" + i).get("id").asText();
            var r = api.put(base(iid) + "/" + cid + "/teachers", admin.accessToken(), ids(t1.id(), t2.id()));
            assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        }
    }

    private long listStatements(SessionFactory sf, Api api, TestUser admin, UUID iid) throws Exception {
        sf.getStatistics().clear();
        assertThat(api.get(base(iid), admin.accessToken()).statusCode()).isEqualTo(200);
        return sf.getStatistics().getPrepareStatementCount();
    }

    @Test
    void otherIntegrityErrorsAre500NotConflict() {
        // An unknown institution violates the institution foreign key, not the active-name index.
        assertThatThrownBy(() -> classService.create(UUID.randomUUID(), "Orphan", null))
            .isInstanceOf(DataIntegrityViolationException.class)
            .isNotInstanceOf(ConflictException.class);
    }
}
