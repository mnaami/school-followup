package org.schoolfollowup.tenancy.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class InstitutionIT {

    @LocalServerPort
    int port;

    @Autowired
    MembershipRepository memberships;

    @Test
    void createGivesAdminAndTeacher() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "inst-admin");
        UUID iid = TestTenants.institution(api, admin);

        var list = api.json(api.get("/api/v1/institutions", admin.accessToken()));
        assertThat(list.size()).isEqualTo(1);
        assertThat(list.get(0).get("id").asText()).isEqualTo(iid.toString());
        var roles = list.get(0).get("roles");
        assertThat(roles.size()).isEqualTo(2);
        assertThat(roles.toString()).contains("ADMIN").contains("TEACHER");
    }

    @Test
    void defaultsApplied() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "inst-defaults");
        var response = api.post("/api/v1/institutions", admin.accessToken(), "{\"name\":\"Dar\",\"kind\":\"SCHOOL\"}");
        assertThat(response.statusCode()).isEqualTo(201);
        var json = api.json(response);
        assertThat(json.get("timezone").asText()).isEqualTo("Africa/Algiers");
        assertThat(json.get("defaultRiwaya").asText()).isEqualTo("WARSH");
        assertThat(json.get("revisionIntervalDays").asInt()).isEqualTo(14);
    }

    @Test
    void invalidTimezone400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "inst-tz");
        var response = api.post("/api/v1/institutions", admin.accessToken(),
            "{\"name\":\"Dar\",\"kind\":\"SCHOOL\",\"timezone\":\"Mars/Base\"}");
        assertThat(response.statusCode()).isEqualTo(400);
    }

    @Test
    void invalidInputs400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "inst-invalid");
        String[] bodies = {
            "{\"name\":\"  \",\"kind\":\"SCHOOL\"}",
            "{\"name\":\"Dar\",\"kind\":\"CASTLE\"}",
            "{\"name\":\"Dar\"}",
            "{\"name\":\"Dar\",\"kind\":\"SCHOOL\",\"defaultRiwaya\":\"XYZ\"}",
            "{\"name\":\"Dar\",\"kind\":\"SCHOOL\",\"revisionIntervalDays\":0}",
            "{\"name\":\"Dar\",\"kind\":\"SCHOOL\",\"revisionIntervalDays\":366}",
        };
        for (String body : bodies) {
            assertThat(api.post("/api/v1/institutions", admin.accessToken(), body).statusCode()).as(body).isEqualTo(400);
        }
        var ok = api.post("/api/v1/institutions", admin.accessToken(),
            "{\"name\":\"Dar\",\"kind\":\"OTHER\",\"defaultRiwaya\":\"hafs\",\"revisionIntervalDays\":365,\"city\":\"Oran\"}");
        assertThat(ok.statusCode()).isEqualTo(201);
        assertThat(api.json(ok).get("defaultRiwaya").asText()).isEqualTo("HAFS");
    }

    @Test
    void nonMemberGets404() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "inst-owner");
        var outsider = TestUsers.register(api, "inst-outsider");
        UUID iid = TestTenants.institution(api, admin);

        assertThat(api.get("/api/v1/institutions/" + iid, outsider.accessToken()).statusCode()).isEqualTo(404);
        assertThat(api.put("/api/v1/institutions/" + iid, outsider.accessToken(),
            "{\"name\":\"Hacked\",\"kind\":\"SCHOOL\"}").statusCode()).isEqualTo(404);
        assertThat(api.get("/api/v1/institutions/" + UUID.randomUUID(), outsider.accessToken()).statusCode()).isEqualTo(404);
        assertThat(api.json(api.get("/api/v1/institutions", outsider.accessToken())).size()).isZero();
    }

    @Test
    void teacherCannotUpdate403() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "inst-admin2");
        var teacher = TestUsers.register(api, "inst-teacher");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);

        assertThat(api.get("/api/v1/institutions/" + iid, teacher.accessToken()).statusCode()).isEqualTo(200);
        var response = api.put("/api/v1/institutions/" + iid, teacher.accessToken(),
            "{\"name\":\"Nope\",\"kind\":\"SCHOOL\"}");
        assertThat(response.statusCode()).isEqualTo(403);
        assertThat(response.headers().firstValue("Content-Type").orElse("")).contains("problem+json");
    }

    @Test
    void putReplacesFieldsAndOmittedOptionalsFallBackToDefaults() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "inst-put");
        var created = api.json(api.post("/api/v1/institutions", admin.accessToken(),
            "{\"name\":\"Old\",\"kind\":\"MOSQUE\",\"timezone\":\"Europe/Paris\",\"revisionIntervalDays\":30}"));
        String iid = created.get("id").asText();

        var response = api.put("/api/v1/institutions/" + iid, admin.accessToken(),
            "{\"name\":\"New\",\"kind\":\"SCHOOL\",\"city\":\"Oran\"}");
        assertThat(response.statusCode()).isEqualTo(200);
        var json = api.json(response);
        assertThat(json.get("name").asText()).isEqualTo("New");
        assertThat(json.get("kind").asText()).isEqualTo("SCHOOL");
        assertThat(json.get("city").asText()).isEqualTo("Oran");
        assertThat(json.get("timezone").asText()).isEqualTo("Africa/Algiers");
        assertThat(json.get("revisionIntervalDays").asInt()).isEqualTo(14);

        var got = api.json(api.get("/api/v1/institutions/" + iid, admin.accessToken()));
        assertThat(got.get("name").asText()).isEqualTo("New");
    }

    @Test
    void overLongNameOrCityIs400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "long-admin");
        String tooLong = "x".repeat(201);
        assertThat(api.post("/api/v1/institutions", admin.accessToken(),
            "{\"name\":\"" + tooLong + "\",\"kind\":\"MOSQUE\"}").statusCode()).isEqualTo(400);
        assertThat(api.post("/api/v1/institutions", admin.accessToken(),
            "{\"name\":\"ok\",\"kind\":\"MOSQUE\",\"city\":\"" + tooLong + "\"}").statusCode()).isEqualTo(400);
        UUID iid = TestTenants.institution(api, admin);
        assertThat(api.put("/api/v1/institutions/" + iid, admin.accessToken(),
            "{\"name\":\"" + tooLong + "\",\"kind\":\"MOSQUE\"}").statusCode()).isEqualTo(400);
        assertThat(api.put("/api/v1/institutions/" + iid, admin.accessToken(),
            "{\"name\":\"ok\",\"kind\":\"MOSQUE\",\"city\":\"" + tooLong + "\"}").statusCode()).isEqualTo(400);
        assertThat(api.post("/api/v1/institutions", admin.accessToken(),
            "{\"name\":\"" + "x".repeat(200) + "\",\"kind\":\"MOSQUE\"}").statusCode()).isEqualTo(201);
    }

    @Test
    void defaultRiwayaLockedWhenUsedByStudentsWithEntries() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "inst-riwaya-lock");
        UUID iid = TestTenants.institution(api, admin);
        String inst = "/api/v1/institutions/" + iid;
        String hafs = "{\"name\":\"Dar\",\"kind\":\"MOSQUE\",\"defaultRiwaya\":\"HAFS\"}";
        String warsh = "{\"name\":\"Dar\",\"kind\":\"MOSQUE\",\"defaultRiwaya\":\"WARSH\"}";

        var own = api.post(inst + "/students", admin.accessToken(),
            "{\"firstName\":\"A\",\"lastName\":\"Own\",\"gender\":\"MALE\",\"riwaya\":\"WARSH\"}");
        var inherits = api.post(inst + "/students", admin.accessToken(),
            "{\"firstName\":\"B\",\"lastName\":\"Inherits\",\"gender\":\"MALE\"}");
        String ownId = api.json(own).get("id").asText();
        String inheritsId = api.json(inherits).get("id").asText();
        String range = "{\"ranges\":[{\"fromIdx\":1,\"toIdx\":10}]}";

        // Only a student with their own riwaya has entries: the default may change.
        assertThat(api.post(inst + "/students/" + ownId + "/baseline", admin.accessToken(), range).statusCode())
            .isEqualTo(200);
        assertThat(api.put(inst, admin.accessToken(), hafs).statusCode()).isEqualTo(200);
        assertThat(api.put(inst, admin.accessToken(), warsh).statusCode()).isEqualTo(200);

        // A student that uses the default now has entries: the default is locked.
        assertThat(api.post(inst + "/students/" + inheritsId + "/baseline", admin.accessToken(), range).statusCode())
            .isEqualTo(200);
        var locked = api.put(inst, admin.accessToken(), hafs);
        assertThat(locked.statusCode()).as(locked.body()).isEqualTo(400);
        assertThat(locked.body()).contains("Default riwaya cannot change while students using it have Quran entries");
        assertThat(api.json(api.get(inst, admin.accessToken())).get("defaultRiwaya").asText()).isEqualTo("WARSH");
        // Unchanged default and other edits are fine.
        assertThat(api.put(inst, admin.accessToken(), "{\"name\":\"Dar 2\",\"kind\":\"MOSQUE\"}").statusCode())
            .isEqualTo(200);
    }

    @Test
    void defaultRiwayaLockedWhenStudentsUsingItHaveATarget() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "inst-riwaya-target");
        UUID iid = TestTenants.institution(api, admin);
        String inst = "/api/v1/institutions/" + iid;
        String hafs = "{\"name\":\"Dar\",\"kind\":\"MOSQUE\",\"defaultRiwaya\":\"HAFS\"}";

        // A target on a student with their own riwaya does not lock the default.
        var own = api.post(inst + "/students", admin.accessToken(), "{\"firstName\":\"A\",\"lastName\":\"Own\","
            + "\"gender\":\"MALE\",\"riwaya\":\"WARSH\",\"targetFromIdx\":5650,\"targetToIdx\":6214}");
        assertThat(own.statusCode()).as(own.body()).isEqualTo(201);
        assertThat(api.put(inst, admin.accessToken(), hafs).statusCode()).isEqualTo(200);

        // Juz' 'Amma in Hafs numbering: out of range once the default becomes Warsh (6214 ayahs).
        var inherits = api.post(inst + "/students", admin.accessToken(), "{\"firstName\":\"B\",\"lastName\":"
            + "\"Inherits\",\"gender\":\"MALE\",\"targetFromIdx\":5673,\"targetToIdx\":6236}");
        assertThat(inherits.statusCode()).as(inherits.body()).isEqualTo(201);
        var locked = api.put(inst, admin.accessToken(), "{\"name\":\"Dar\",\"kind\":\"MOSQUE\",\"defaultRiwaya\":\"WARSH\"}");
        assertThat(locked.statusCode()).as(locked.body()).isEqualTo(400);
        assertThat(locked.body()).contains("Default riwaya cannot change while students using it have a target range");
        assertThat(api.json(api.get(inst, admin.accessToken())).get("defaultRiwaya").asText()).isEqualTo("HAFS");
        assertThat(api.put(inst, admin.accessToken(), "{\"name\":\"Dar 2\",\"kind\":\"MOSQUE\",\"defaultRiwaya\":"
            + "\"HAFS\"}").statusCode()).isEqualTo(200);
    }
}
