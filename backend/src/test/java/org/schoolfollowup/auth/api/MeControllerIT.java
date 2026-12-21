package org.schoolfollowup.auth.api;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.auth.domain.AppUser;
import org.schoolfollowup.auth.infra.AppUserRepository;
import org.schoolfollowup.auth.infra.JwtService;
import org.schoolfollowup.common.domain.UuidV7;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestParents;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.tenancy.domain.MembershipStatus;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class MeControllerIT {

    @LocalServerPort
    int port;

    @Autowired
    AppUserRepository users;

    @Autowired
    JwtService jwt;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    MembershipRepository memberships;

    @Test
    void meWithToken() throws Exception {
        var user = users.save(new AppUser("me-" + UuidV7.next() + "@example.com", "Ali", Instant.now()));
        var api = new Api(port);
        var response = api.get("/api/v1/me", jwt.issueAccessToken(user.getId()));
        assertThat(response.statusCode()).isEqualTo(200);
        var json = api.json(response);
        assertThat(json.get("id").asText()).isEqualTo(user.getId().toString());
        assertThat(json.get("email").asText()).isEqualTo(user.getEmail());
        assertThat(json.get("displayName").asText()).isEqualTo("Ali");
        assertThat(json.get("emailVerified").asBoolean()).isFalse();
        assertThat(json.get("platformAdmin").asBoolean()).isFalse();
        assertThat(json.get("childrenCount").asInt()).isZero();
    }

    @Test
    void childrenCountCountsActiveLinks() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "me-kids-admin");
        UUID iid = TestTenants.institution(api, admin);
        UUID first = TestParents.student(api, admin, iid, "Zaid");
        UUID second = TestParents.student(api, admin, iid, "Amina");
        UUID inactive = TestParents.student(api, admin, iid, "Nuh");
        var parent = TestUsers.register(api, "me-kids-parent");
        jdbc.update("update app_user set email_verified = true where id = ?", parent.id());
        for (UUID sid : List.of(first, second, inactive)) {
            TestParents.add(api, admin.accessToken(), iid, sid, parent.email(), "FATHER");
        }
        assertThat(api.delete("/api/v1/institutions/" + iid + "/students/" + inactive, admin.accessToken())
            .statusCode()).isEqualTo(204);

        assertThat(api.json(api.get("/api/v1/me", parent.accessToken())).get("childrenCount").asInt()).isEqualTo(2);
        assertThat(api.json(api.get("/api/v1/me", admin.accessToken())).get("childrenCount").asInt()).isZero();
    }

    @Test
    void membershipCountCountsActiveMemberships() throws Exception {
        var api = new Api(port);
        var owner = TestUsers.register(api, "me-mem-owner");
        UUID first = TestTenants.institution(api, owner);
        UUID second = TestTenants.institution(api, owner);
        UUID third = TestTenants.institution(api, TestUsers.register(api, "me-mem-other"));
        var user = TestUsers.register(api, "me-mem-user");
        TestTenants.addMember(memberships, first, user, Role.TEACHER);
        memberships.findByInstitutionIdAndUserId(first, user.id()).ifPresent(m -> {
            m.change(m.getRoles(), MembershipStatus.DISABLED);
            memberships.save(m);
        });
        TestTenants.addMember(memberships, second, user, Role.TEACHER);
        TestTenants.addMember(memberships, third, user, Role.TEACHER);

        assertThat(api.json(api.get("/api/v1/me", owner.accessToken())).get("membershipCount").asInt()).isEqualTo(2);
        assertThat(api.json(api.get("/api/v1/me", user.accessToken())).get("membershipCount").asInt()).isEqualTo(2);
        assertThat(api.json(api.get("/api/v1/me", user.accessToken())).get("childrenCount").asInt()).isZero();
    }

    @Test
    void localeIsArabicUntilChosen() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "me-locale");
        assertThat(api.json(api.get("/api/v1/me", user.accessToken())).get("locale").asText()).isEqualTo("ar");

        assertThat(api.put("/api/v1/me/locale", user.accessToken(), "{\"locale\":\"en\"}").statusCode()).isEqualTo(204);
        assertThat(api.json(api.get("/api/v1/me", user.accessToken())).get("locale").asText()).isEqualTo("en");

        for (String bad : List.of("{\"locale\":\"fr\"}", "{\"locale\":\"EN\"}", "{\"locale\":\"\"}", "{}")) {
            assertThat(api.put("/api/v1/me/locale", user.accessToken(), bad).statusCode()).as(bad).isEqualTo(400);
        }
        assertThat(api.json(api.get("/api/v1/me", user.accessToken())).get("locale").asText()).isEqualTo("en");
        assertThat(api.put("/api/v1/me/locale", null, "{\"locale\":\"en\"}").statusCode()).isEqualTo(401);
    }

    @Test
    void newAccountKeepsTheLanguageItSignedUpIn() throws Exception {
        var english = new Api(port, "en");
        var user = TestUsers.register(english, "me-locale-en");
        assertThat(english.json(english.get("/api/v1/me", user.accessToken())).get("locale").asText()).isEqualTo("en");
        var french = new Api(port, "fr-FR,fr;q=0.9,en;q=0.8");
        var other = TestUsers.register(french, "me-locale-fr");
        assertThat(french.json(french.get("/api/v1/me", other.accessToken())).get("locale").asText()).isEqualTo("ar");
    }

    @Test
    void meWithoutToken() throws Exception {
        var response = new Api(port).get("/api/v1/me", null);
        assertThat(response.statusCode()).isEqualTo(401);
        assertThat(response.headers().firstValue("Content-Type").orElse("")).contains("application/problem+json");
    }

    @Test
    void meWithGarbageToken() throws Exception {
        var response = new Api(port).get("/api/v1/me", "not-a-jwt");
        assertThat(response.statusCode()).isEqualTo(401);
        assertThat(response.headers().firstValue("Content-Type").orElse("")).contains("application/problem+json");
    }

    @Test
    void filterLevel403IsProblemJson() throws Exception {
        var response = new Api(port).get("/test-errors/forbidden", jwt.issueAccessToken(UuidV7.next()));
        assertThat(response.statusCode()).isEqualTo(403);
        assertThat(response.headers().firstValue("Content-Type").orElse("")).contains("application/problem+json");
        assertThat(new Api(port).json(response).get("status").asInt()).isEqualTo(403);
    }

    @Test
    void unauthenticatedAdvertisesBearer() throws Exception {
        var response = new Api(port).get("/api/v1/me", null);
        assertThat(response.headers().firstValue("WWW-Authenticate").orElse("")).startsWith("Bearer");
    }

    @Test
    void quranStillPublic() throws Exception {
        assertThat(new Api(port).get("/api/v1/quran/WARSH/structure", null).statusCode()).isEqualTo(200);
    }
}
