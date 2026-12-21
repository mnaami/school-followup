package org.schoolfollowup.schedule.api;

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
class PrayerSettingsIT {

    @LocalServerPort
    int port;

    @Autowired
    MembershipRepository memberships;

    private static String url(UUID iid) {
        return "/api/v1/institutions/" + iid + "/prayer-settings";
    }

    @Test
    void wilayaListHas69AndNeedsSignIn() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "wil-list");
        var list = api.json(api.get("/api/v1/wilayas", user.accessToken()));
        assertThat(list.size()).isEqualTo(69);
        assertThat(list.get(15).get("code").asText()).isEqualTo("16");
        assertThat(list.get(15).get("nameAr").asText()).isNotBlank();
        assertThat(list.get(15).get("nameLatin").asText()).isEqualTo("Algiers");
        assertThat(api.get("/api/v1/wilayas", null).statusCode()).isEqualTo(401);
    }

    @Test
    void defaultsThenReplace() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "ps-admin");
        UUID iid = TestTenants.institution(api, admin);

        var empty = api.json(api.get(url(iid), admin.accessToken()));
        assertThat(empty.get("wilaya").isNull()).isTrue();
        assertThat(empty.get("corrections").get("MAGHRIB").asInt()).isZero();
        assertThat(empty.get("corrections").size()).isEqualTo(5);

        var put = api.put(url(iid), admin.accessToken(), "{\"wilaya\":\"16\",\"corrections\":{\"FAJR\":-3,\"ISHA\":15}}");
        assertThat(put.statusCode()).isEqualTo(200);
        var saved = api.json(api.get(url(iid), admin.accessToken()));
        assertThat(saved.get("wilaya").asText()).isEqualTo("16");
        assertThat(saved.get("corrections").get("FAJR").asInt()).isEqualTo(-3);
        assertThat(saved.get("corrections").get("ISHA").asInt()).isEqualTo(15);
        assertThat(saved.get("corrections").get("ASR").asInt()).isZero();

        // PUT replaces everything: a missing correction goes back to 0, a null wilaya clears it.
        assertThat(api.put(url(iid), admin.accessToken(), "{\"wilaya\":null,\"corrections\":{\"ASR\":2}}").statusCode())
            .isEqualTo(200);
        var replaced = api.json(api.get(url(iid), admin.accessToken()));
        assertThat(replaced.get("wilaya").isNull()).isTrue();
        assertThat(replaced.get("corrections").get("FAJR").asInt()).isZero();
        assertThat(replaced.get("corrections").get("ASR").asInt()).isEqualTo(2);
    }

    @Test
    void putWithoutCorrectionsResetsThemToZero() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "ps-nocorr");
        UUID iid = TestTenants.institution(api, admin);
        api.put(url(iid), admin.accessToken(), "{\"wilaya\":\"16\",\"corrections\":{\"FAJR\":4}}");
        assertThat(api.put(url(iid), admin.accessToken(), "{\"wilaya\":\"31\"}").statusCode()).isEqualTo(200);
        var after = api.json(api.get(url(iid), admin.accessToken()));
        assertThat(after.get("wilaya").asText()).isEqualTo("31");
        assertThat(after.get("corrections").get("FAJR").asInt()).isZero();
    }

    @Test
    void invalidInput400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "ps-invalid");
        UUID iid = TestTenants.institution(api, admin);
        String[] bodies = {
            "{\"wilaya\":\"70\"}",
            "{\"wilaya\":\"00\"}",
            "{\"wilaya\":\"1\"}",
            "{\"wilaya\":\"Alger\"}",
            "{\"wilaya\":\"16\",\"corrections\":{\"FAJR\":16}}",
            "{\"wilaya\":\"16\",\"corrections\":{\"FAJR\":-16}}",
            "{\"wilaya\":\"16\",\"corrections\":{\"IMSAK\":1}}",
            "{\"wilaya\":\"16\",\"corrections\":{\"FAJR\":null}}",
        };
        for (String body : bodies) {
            assertThat(api.put(url(iid), admin.accessToken(), body).statusCode()).as(body).isEqualTo(400);
        }
        var untouched = api.json(api.get(url(iid), admin.accessToken()));
        assertThat(untouched.get("wilaya").isNull()).isTrue();
    }

    @Test
    void teacherReadsButCannotWrite() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "ps-owner");
        var teacher = TestUsers.register(api, "ps-teacher");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);
        api.put(url(iid), admin.accessToken(), "{\"wilaya\":\"31\",\"corrections\":{}}");

        assertThat(api.json(api.get(url(iid), teacher.accessToken())).get("wilaya").asText()).isEqualTo("31");
        assertThat(api.put(url(iid), teacher.accessToken(), "{\"wilaya\":\"16\",\"corrections\":{}}").statusCode())
            .isEqualTo(403);
        assertThat(api.json(api.get(url(iid), admin.accessToken())).get("wilaya").asText()).isEqualTo("31");
    }

    @Test
    void otherInstitutionIs404() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "ps-a");
        var stranger = TestUsers.register(api, "ps-b");
        UUID iid = TestTenants.institution(api, admin);
        assertThat(api.get(url(iid), stranger.accessToken()).statusCode()).isEqualTo(404);
        assertThat(api.put(url(iid), stranger.accessToken(), "{\"wilaya\":\"16\"}").statusCode()).isEqualTo(404);
    }

    @Test
    void institutionPutKeepsPrayerSettings() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "ps-keep");
        UUID iid = TestTenants.institution(api, admin);
        api.put(url(iid), admin.accessToken(), "{\"wilaya\":\"25\",\"corrections\":{\"MAGHRIB\":2}}");

        var put = api.put("/api/v1/institutions/" + iid, admin.accessToken(),
            "{\"name\":\"Renamed\",\"kind\":\"MOSQUE\",\"city\":\"Oran\"}");
        assertThat(put.statusCode()).isEqualTo(200);
        assertThat(api.json(put).has("wilaya")).isFalse();

        var after = api.json(api.get(url(iid), admin.accessToken()));
        assertThat(after.get("wilaya").asText()).isEqualTo("25");
        assertThat(after.get("corrections").get("MAGHRIB").asInt()).isEqualTo(2);
        assertThat(api.json(api.get("/api/v1/institutions/" + iid, admin.accessToken())).has("corrections")).isFalse();
    }
}
