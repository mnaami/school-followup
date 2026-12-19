package org.schoolfollowup.common.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.http.HttpResponse;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;

/** Spring MVC framework errors surface with their own 4xx status as problem JSON, never a 500. */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class FrameworkErrorsIT {

    @LocalServerPort
    int port;

    private static void assertProblem(HttpResponse<String> r, int status) {
        assertThat(r.statusCode()).as(r.body()).isEqualTo(status);
        assertThat(r.headers().firstValue("Content-Type").orElse("")).contains("application/problem+json");
    }

    @Test
    void methodNotAllowed() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "fw-405");
        assertProblem(api.delete("/api/v1/quran/WARSH/structure", user.accessToken()), 405);
    }

    @Test
    void malformedJsonOnLogin() throws Exception {
        var api = new Api(port);
        assertProblem(api.post("/api/v1/auth/login", null, "{"), 400);
    }

    @Test
    void malformedJsonOnTenantEndpoint() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "fw-json");
        UUID iid = TestTenants.institution(api, admin);
        assertProblem(api.post("/api/v1/institutions/" + iid + "/classes", admin.accessToken(), "{"), 400);
    }

    @Test
    void unknownAuthenticatedPath() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "fw-404");
        assertProblem(api.get("/api/v1/does-not-exist", user.accessToken()), 404);
    }

    @Test
    void typeMismatchedFieldOnStudentCreate() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "fw-type");
        UUID iid = TestTenants.institution(api, admin);
        assertProblem(api.post("/api/v1/institutions/" + iid + "/students", admin.accessToken(),
            "{\"firstName\":\"A\",\"lastName\":\"B\",\"gender\":\"MALE\",\"targetFromIdx\":\"abc\"}"), 400);
    }

    @Test
    void emptyBodyWhereOneIsRequired() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "fw-empty");
        UUID iid = TestTenants.institution(api, admin);
        assertProblem(api.post("/api/v1/institutions/" + iid + "/classes", admin.accessToken(), null), 400);
    }

    @Test
    void nonUuidPathVariable() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "fw-uuid");
        var r = api.get("/api/v1/institutions/not-a-uuid/classes", admin.accessToken());
        assertThat(r.statusCode()).as(r.body()).isBetween(400, 404);
        assertThat(r.headers().firstValue("Content-Type").orElse("")).contains("application/problem+json");
    }
}
