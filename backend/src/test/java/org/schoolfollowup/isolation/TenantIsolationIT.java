package org.schoolfollowup.isolation;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.http.HttpResponse;
import java.util.List;
import java.util.Set;
import java.util.TreeSet;
import java.util.UUID;
import java.util.stream.Stream;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestInstance;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.servlet.mvc.method.RequestMappingInfo;
import org.springframework.web.servlet.mvc.method.annotation.RequestMappingHandlerMapping;

/**
 * Anti-goal: a user must never see another institution's data. Every tenant endpoint answers 404 for another
 * institution's ids, and a guard test fails the build if a tenant endpoint has no row in {@link #ROWS}.
 */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class TenantIsolationIT {

    /** One tenant endpoint. Placeholders: {iid} {cid} {sid} {mid} {invId} {subId} {lvlId} {sesId} {puid} {pinvId}; bodies are valid for the endpoint. */
    record Row(String method, String path, String body) {
        @Override
        public String toString() {
            return method + " " + path;
        }

        boolean hasResourceId() {
            return path.replace("{iid}", "").contains("{");
        }
    }

    static final String INSTITUTION = "{\"name\":\"Renamed\",\"kind\":\"MOSQUE\"}";
    static final String CLASS = "{\"name\":\"Probe class\"}";
    static final String STUDENT = "{\"firstName\":\"Ali\",\"lastName\":\"Probe\",\"gender\":\"MALE\"}";
    static final String SUBJECT = "{\"nameAr\":\"Probe subject\",\"kind\":\"GENERAL\"}";
    static final String SUBJECT_RENAME = "{\"nameAr\":\"Renamed subject\"}";
    static final String LEVEL = "{\"rank\":9,\"labelAr\":\"Probe\",\"countsAsMemorized\":true,"
        + "\"flagsRevision\":false,\"color\":\"#112233\"}";
    static final String SESSION = "{\"classId\":\"{cid}\",\"subjectId\":\"00000000-0000-7000-8000-000000000001\","
        + "\"date\":\"2025-01-01\",\"students\":[]}";
    static final String BASELINE = "{\"ranges\":[{\"fromIdx\":1,\"toIdx\":10}]}";
    static final String MEMBER = "{\"roles\":[\"TEACHER\"],\"status\":\"ACTIVE\"}";
    static final String PARENT = "{\"email\":\"probe-parent@example.com\",\"relation\":\"FATHER\"}";

    static final List<Row> ROWS = List.of(
        new Row("GET", "/api/v1/institutions/{iid}", null),
        new Row("PUT", "/api/v1/institutions/{iid}", INSTITUTION),
        new Row("GET", "/api/v1/institutions/{iid}/prayer-settings", null),
        new Row("PUT", "/api/v1/institutions/{iid}/prayer-settings", "{\"wilaya\":\"16\",\"corrections\":{}}"),
        new Row("GET", "/api/v1/institutions/{iid}/members", null),
        new Row("PUT", "/api/v1/institutions/{iid}/members/{mid}", MEMBER),
        new Row("POST", "/api/v1/institutions/{iid}/invitations", "{\"email\":\"probe@example.com\",\"role\":\"TEACHER\"}"),
        new Row("GET", "/api/v1/institutions/{iid}/invitations", null),
        new Row("DELETE", "/api/v1/institutions/{iid}/invitations/{invId}", null),
        new Row("GET", "/api/v1/institutions/{iid}/classes", null),
        new Row("POST", "/api/v1/institutions/{iid}/classes", CLASS),
        new Row("GET", "/api/v1/institutions/{iid}/classes/{cid}", null),
        new Row("PUT", "/api/v1/institutions/{iid}/classes/{cid}", CLASS),
        new Row("DELETE", "/api/v1/institutions/{iid}/classes/{cid}", null),
        new Row("PUT", "/api/v1/institutions/{iid}/classes/{cid}/teachers", "{\"userIds\":[]}"),
        new Row("PUT", "/api/v1/institutions/{iid}/classes/{cid}/schedule", "{\"slots\":[]}"),
        new Row("GET", "/api/v1/institutions/{iid}/students", null),
        new Row("POST", "/api/v1/institutions/{iid}/students", STUDENT),
        new Row("GET", "/api/v1/institutions/{iid}/students/{sid}", null),
        new Row("PUT", "/api/v1/institutions/{iid}/students/{sid}", STUDENT),
        new Row("DELETE", "/api/v1/institutions/{iid}/students/{sid}", null),
        new Row("POST", "/api/v1/institutions/{iid}/students/{sid}/move-class", "{\"classId\":\"{cid}\"}"),
        new Row("GET", "/api/v1/institutions/{iid}/students/{sid}/enrollments", null),
        new Row("GET", "/api/v1/institutions/{iid}/students/{sid}/parents", null),
        new Row("POST", "/api/v1/institutions/{iid}/students/{sid}/parents", PARENT),
        new Row("DELETE", "/api/v1/institutions/{iid}/students/{sid}/parents/{puid}", null),
        new Row("DELETE", "/api/v1/institutions/{iid}/students/{sid}/parent-invitations/{pinvId}", null),
        new Row("POST", "/api/v1/institutions/{iid}/students/{sid}/baseline", BASELINE),
        new Row("GET", "/api/v1/institutions/{iid}/students/{sid}/progress", null),
        new Row("GET", "/api/v1/institutions/{iid}/students/{sid}/history", null),
        new Row("GET", "/api/v1/institutions/{iid}/classes/{cid}/session-template?subject=00000000-0000-7000-8000-000000000001", null),
        new Row("GET", "/api/v1/institutions/{iid}/classes/{cid}/overview", null),
        new Row("GET", "/api/v1/institutions/{iid}/home", null),
        new Row("GET", "/api/v1/institutions/{iid}/subjects", null),
        new Row("POST", "/api/v1/institutions/{iid}/subjects", SUBJECT),
        new Row("PUT", "/api/v1/institutions/{iid}/subjects/{subId}", SUBJECT_RENAME),
        new Row("DELETE", "/api/v1/institutions/{iid}/subjects/{subId}", null),
        new Row("GET", "/api/v1/institutions/{iid}/rating-scale", null),
        new Row("POST", "/api/v1/institutions/{iid}/rating-scale", LEVEL),
        new Row("PUT", "/api/v1/institutions/{iid}/rating-scale/{lvlId}", LEVEL),
        new Row("DELETE", "/api/v1/institutions/{iid}/rating-scale/{lvlId}", null),
        new Row("GET", "/api/v1/institutions/{iid}/sessions", null),
        new Row("GET", "/api/v1/institutions/{iid}/sessions/{sesId}", null),
        new Row("PUT", "/api/v1/institutions/{iid}/sessions/{sesId}", SESSION),
        new Row("DELETE", "/api/v1/institutions/{iid}/sessions/{sesId}", null));

    static Stream<Row> rows() {
        return ROWS.stream();
    }

    static Stream<Row> rowsWithResourceId() {
        return ROWS.stream().filter(Row::hasResourceId);
    }

    @LocalServerPort
    int port;

    @Autowired
    MembershipRepository memberships;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    @Qualifier("requestMappingHandlerMapping")
    RequestMappingHandlerMapping handlerMapping;

    Api api;
    TestUser adminA;
    TestUser adminB;
    String snapshotB;
    UUID iidA;
    UUID iidB;
    String cidB;
    String sidB;
    String midB;
    String invIdB;
    String subIdB;
    String lvlIdB;
    String sesIdB;
    String puidB;
    String pinvIdB;

    @BeforeAll
    void seed() throws Exception {
        api = new Api(port);
        adminA = TestUsers.register(api, "iso-a");
        iidA = TestTenants.institution(api, adminA);
        seedClassAndStudent(adminA, iidA);

        adminB = TestUsers.register(api, "iso-b");
        iidB = TestTenants.institution(api, adminB);
        String[] ids = seedClassAndStudent(adminB, iidB);
        cidB = ids[0];
        sidB = ids[1];
        TestUser teacherB = TestUsers.register(api, "iso-bt");
        midB = TestTenants.addMember(memberships, iidB, teacherB, Role.TEACHER).getId().toString();
        var inv = api.post("/api/v1/institutions/" + iidB + "/invitations", adminB.accessToken(),
            "{\"email\":\"iso-" + UUID.randomUUID() + "@example.com\",\"role\":\"TEACHER\"}");
        assertThat(inv.statusCode()).as(inv.body()).isEqualTo(201);
        invIdB = api.json(inv).get("id").asText();
        var sub = api.post("/api/v1/institutions/" + iidB + "/subjects", adminB.accessToken(),
            "{\"nameAr\":\"مادة خاصة\",\"kind\":\"GENERAL\"}");
        assertThat(sub.statusCode()).as(sub.body()).isEqualTo(201);
        subIdB = api.json(sub).get("id").asText();
        var scale = api.get("/api/v1/institutions/" + iidB + "/rating-scale", adminB.accessToken());
        lvlIdB = api.json(scale).get(0).get("id").asText();
        sesIdB = UUID.randomUUID().toString();
        var ses = api.put("/api/v1/institutions/" + iidB + "/sessions/" + sesIdB, adminB.accessToken(),
            SESSION.replace("{cid}", cidB));
        assertThat(ses.statusCode()).as(ses.body()).isEqualTo(200);
        TestUser parentB = TestUsers.register(api, "iso-bp");
        jdbc.update("update app_user set email_verified = true where id = ?", parentB.id());
        puidB = parentB.id().toString();
        String parents = "/api/v1/institutions/" + iidB + "/students/" + sidB + "/parents";
        for (String email : List.of(parentB.email(), "iso-bpi-" + UUID.randomUUID() + "@example.com")) {
            var p = api.post(parents, adminB.accessToken(), "{\"email\":\"" + email + "\",\"relation\":\"MOTHER\"}");
            assertThat(p.statusCode()).as(p.body()).isEqualTo(200);
        }
        pinvIdB = api.json(api.get(parents, adminB.accessToken())).get("pending").get(0).get("invitationId").asText();
        snapshotB = snapshotOfB();
    }

    /** Everything seeded in B, read back as B's admin. A foreign write that changed any of it changes this string. */
    private String snapshotOfB() throws Exception {
        String base = "/api/v1/institutions/" + iidB;
        StringBuilder sb = new StringBuilder();
        for (String path : List.of("", "/members", "/invitations", "/classes", "/classes/" + cidB, "/students",
            "/students/" + sidB, "/students/" + sidB + "/enrollments", "/students/" + sidB + "/parents",
            "/students/" + sidB + "/progress", "/students/" + sidB + "/history",
            "/classes/" + cidB + "/session-template?subject=00000000-0000-7000-8000-000000000001",
            "/classes/" + cidB + "/overview", "/subjects", "/rating-scale",
            "/rating-scale?archived=true", "/sessions", "/sessions/" + sesIdB)) {
            var r = api.get(base + path, adminB.accessToken());
            assertThat(r.statusCode()).as("B's own %s: %s", path, r.body()).isEqualTo(200);
            sb.append(path).append(" -> ").append(r.body()).append('\n');
        }
        return sb.toString();
    }

    private void assertBUnchanged(String what) throws Exception {
        assertThat(snapshotOfB()).as("B's data after %s", what).isEqualTo(snapshotB);
    }

    private String[] seedClassAndStudent(TestUser admin, UUID iid) throws Exception {
        var c = api.post("/api/v1/institutions/" + iid + "/classes", admin.accessToken(),
            "{\"name\":\"Class " + UUID.randomUUID() + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        String cid = api.json(c).get("id").asText();
        var s = api.post("/api/v1/institutions/" + iid + "/students", admin.accessToken(),
            "{\"firstName\":\"Ali\",\"lastName\":\"Seed\",\"gender\":\"MALE\",\"classId\":\"" + cid + "\"}");
        assertThat(s.statusCode()).as(s.body()).isEqualTo(201);
        return new String[] {cid, api.json(s).get("id").asText()};
    }

    private String fill(String template, UUID iid) {
        return template == null ? null : template
            .replace("{iid}", iid.toString())
            .replace("{cid}", cidB)
            .replace("{sid}", sidB)
            .replace("{mid}", midB)
            .replace("{invId}", invIdB)
            .replace("{subId}", subIdB)
            .replace("{lvlId}", lvlIdB)
            .replace("{sesId}", sesIdB)
            .replace("{puid}", puidB)
            .replace("{pinvId}", pinvIdB);
    }

    private HttpResponse<String> call(Row row, UUID iid, String token) throws Exception {
        String path = fill(row.path(), iid);
        String body = fill(row.body(), iid);
        return switch (row.method()) {
            case "GET" -> api.get(path, token);
            case "POST" -> api.post(path, token, body);
            case "PUT" -> api.put(path, token, body);
            case "DELETE" -> api.delete(path, token);
            default -> throw new IllegalStateException(row.method());
        };
    }

    @ParameterizedTest
    @MethodSource("rows")
    void otherInstitutionIsNotFound(Row row) throws Exception {
        var r = call(row, iidB, adminA.accessToken());
        assertThat(r.statusCode()).as("%s with B's iid: %s", row, r.body()).isEqualTo(404);
        assertThat(r.headers().firstValue("Content-Type").orElse("")).contains("problem+json");
        assertBUnchanged(row.toString());
    }

    @ParameterizedTest
    @MethodSource("rowsWithResourceId")
    void otherInstitutionsResourceViaOwnInstitutionIsNotFound(Row row) throws Exception {
        var r = call(row, iidA, adminA.accessToken());
        assertThat(r.statusCode()).as("%s with A's iid, B's ids: %s", row, r.body()).isEqualTo(404);
        assertThat(r.headers().firstValue("Content-Type").orElse("")).contains("problem+json");
        assertBUnchanged(row + " via A");
    }

    @ParameterizedTest
    @MethodSource("rows")
    void withoutTokenIsUnauthorized(Row row) throws Exception {
        var r = call(row, iidB, null);
        assertThat(r.statusCode()).as("%s: %s", row, r.body()).isEqualTo(401);
        assertThat(r.headers().firstValue("Content-Type").orElse("")).contains("problem+json");
        assertBUnchanged(row + " without token");
    }

    @Test
    void movingOwnStudentIntoOtherInstitutionsClassIsNotFound() throws Exception {
        String[] own = seedClassAndStudent(adminA, iidA);
        String sidA = own[1];
        String studentUrl = "/api/v1/institutions/" + iidA + "/students/" + sidA;
        String before = api.get(studentUrl, adminA.accessToken()).body();
        var r = api.post("/api/v1/institutions/" + iidA + "/students/" + sidA + "/move-class", adminA.accessToken(),
            "{\"classId\":\"" + cidB + "\"}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(404);
        assertThat(api.get(studentUrl, adminA.accessToken()).body()).as("A's student unchanged").isEqualTo(before);
        assertBUnchanged("moving A's student into B's class");
    }

    /** A new tenant endpoint without a row in {@link #ROWS} fails here. */
    @Test
    void everyTenantEndpointHasARow() {
        Set<String> mapped = new TreeSet<>();
        for (RequestMappingInfo info : handlerMapping.getHandlerMethods().keySet()) {
            Set<String> patterns = info.getPathPatternsCondition() != null
                ? info.getPathPatternsCondition().getPatternValues()
                : info.getPatternValues();
            for (String pattern : patterns) {
                if (!pattern.startsWith("/api/v1/institutions/{")) {
                    continue;
                }
                var methods = info.getMethodsCondition().getMethods();
                assertThat(methods).as("%s must declare explicit HTTP methods", pattern).isNotEmpty();
                methods.forEach(m -> mapped.add(m.name() + " " + normalize(pattern)));
            }
        }
        Set<String> tabled = new TreeSet<>();
        ROWS.forEach(r -> tabled.add(r.method() + " " + normalize(r.path())));
        assertThat(mapped).as("tenant endpoints found by reflection").isNotEmpty();
        assertThat(tabled).as("every tenant endpoint needs an isolation row").containsAll(mapped);
        assertThat(mapped).as("rows without an endpoint").containsAll(tabled);
    }

    /** Path variable names differ between controllers and the table; compare shapes only (query strings dropped). */
    private static String normalize(String path) {
        return path.replaceAll("\\?.*$", "").replaceAll("\\{[^}]+}", "{}");
    }
}
