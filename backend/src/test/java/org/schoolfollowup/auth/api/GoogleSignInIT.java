package org.schoolfollowup.auth.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.auth.domain.GoogleIdentity;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.CapturingMailer;
import org.schoolfollowup.support.FakeGoogleTokenVerifier;
import org.schoolfollowup.support.TestUsers;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class GoogleSignInIT {

    @LocalServerPort
    int port;

    @Autowired
    FakeGoogleTokenVerifier google;

    private String signIn(Api api, String token, GoogleIdentity identity) throws Exception {
        google.register(token, identity);
        return "{\"idToken\":\"" + token + "\"}";
    }

    private static String sub() {
        return "sub-" + UUID.randomUUID();
    }

    @Test
    void newUserCreated() throws Exception {
        var api = new Api(port);
        String email = "g-" + UUID.randomUUID() + "@Example.com";
        var response = api.post("/api/v1/auth/google", null,
            signIn(api, "t1-" + email, new GoogleIdentity(sub(), "  " + email + " ", true, "Google Ali")));
        assertThat(response.statusCode()).isEqualTo(200);
        var me = api.json(api.get("/api/v1/me", api.json(response).get("accessToken").asText()));
        assertThat(me.get("email").asText()).isEqualTo(email.toLowerCase());
        assertThat(me.get("emailVerified").asBoolean()).isTrue();
        assertThat(me.get("displayName").asText()).isEqualTo("Google Ali");
    }

    @Test
    void blankNameFallsBackToEmailLocalPart() throws Exception {
        var api = new Api(port);
        String local = "noname-" + UUID.randomUUID();
        var response = api.post("/api/v1/auth/google", null,
            signIn(api, "t-" + local, new GoogleIdentity(sub(), local + "@example.com", true, " ")));
        var me = api.json(api.get("/api/v1/me", api.json(response).get("accessToken").asText()));
        assertThat(me.get("displayName").asText()).isEqualTo(local);
    }

    @Test
    void existingGoogleUserSignsIn() throws Exception {
        var api = new Api(port);
        String sub = sub();
        var identity = new GoogleIdentity(sub, "g2-" + UUID.randomUUID() + "@example.com", true, "G");
        var first = api.post("/api/v1/auth/google", null, signIn(api, "a-" + sub, identity));
        var second = api.post("/api/v1/auth/google", null, signIn(api, "b-" + sub, identity));
        assertThat(second.statusCode()).isEqualTo(200);
        var id1 = api.json(api.get("/api/v1/me", api.json(first).get("accessToken").asText())).get("id").asText();
        var id2 = api.json(api.get("/api/v1/me", api.json(second).get("accessToken").asText())).get("id").asText();
        assertThat(id2).isEqualTo(id1);
    }

    @Test
    void linksVerifiedPasswordAccount() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "lv");
        verifyEmail(api, user);
        String sub = sub();
        var response = api.post("/api/v1/auth/google", null,
            signIn(api, "lv-" + sub, new GoogleIdentity(sub, user.email().toUpperCase(), true, "Other Name")));
        assertThat(response.statusCode()).isEqualTo(200);
        var me = api.json(api.get("/api/v1/me", api.json(response).get("accessToken").asText()));
        assertThat(me.get("id").asText()).isEqualTo(user.id().toString());
        var login = api.post("/api/v1/auth/login", null,
            "{\"email\":\"" + user.email() + "\",\"password\":\"password123\"}");
        assertThat(login.statusCode()).isEqualTo(200);
        var refresh = api.post("/api/v1/auth/refresh", null, "{\"refreshToken\":\"" + user.refreshToken() + "\"}");
        assertThat(refresh.statusCode()).isEqualTo(200);
    }

    @Test
    void linksUnverifiedAccountAndClearsPassword() throws Exception {
        var api = new Api(port);
        var user = TestUsers.register(api, "lu");
        String sub = sub();
        var response = api.post("/api/v1/auth/google", null,
            signIn(api, "lu-" + sub, new GoogleIdentity(sub, user.email(), true, "Owner")));
        assertThat(response.statusCode()).isEqualTo(200);
        var me = api.json(api.get("/api/v1/me", api.json(response).get("accessToken").asText()));
        assertThat(me.get("id").asText()).isEqualTo(user.id().toString());
        assertThat(me.get("emailVerified").asBoolean()).isTrue();

        var login = api.post("/api/v1/auth/login", null,
            "{\"email\":\"" + user.email() + "\",\"password\":\"password123\"}");
        assertThat(login.statusCode()).isEqualTo(401);
        // the session issued by the Google sign-in itself works (checked first: replaying the revoked
        // token below triggers reuse detection, which revokes the whole family)
        var newRefresh = api.post("/api/v1/auth/refresh", null,
            "{\"refreshToken\":\"" + api.json(response).get("refreshToken").asText() + "\"}");
        assertThat(newRefresh.statusCode()).isEqualTo(200);
        var refresh = api.post("/api/v1/auth/refresh", null, "{\"refreshToken\":\"" + user.refreshToken() + "\"}");
        assertThat(refresh.statusCode()).isEqualTo(401);
    }

    @Test
    void unverifiedGoogleEmailRejected() throws Exception {
        var api = new Api(port);
        String body = signIn(api, "uv", new GoogleIdentity(sub(), "uv-" + UUID.randomUUID() + "@example.com", false, "X"));
        var response = api.post("/api/v1/auth/google", null, body);
        assertThat(response.statusCode()).isEqualTo(400);
        assertThat(api.json(response).get("detail").asText()).isEqualTo("Google account email is not verified");
    }

    @Test
    void missingEmailClaimRejected() throws Exception {
        var api = new Api(port);
        var response = api.post("/api/v1/auth/google", null, signIn(api, "noemail", new GoogleIdentity(sub(), null, true, "X")));
        assertThat(response.statusCode()).isEqualTo(400);
        assertThat(api.json(response).get("detail").asText()).isEqualTo("Google account email is not verified");
    }

    @Test
    void differentGoogleSubForLinkedEmailIsConflict() throws Exception {
        var api = new Api(port);
        String email = "dg-" + UUID.randomUUID() + "@example.com";
        String subA = sub();
        var first = api.post("/api/v1/auth/google", null, signIn(api, "dga-" + subA, new GoogleIdentity(subA, email, true, "A")));
        String idA = api.json(api.get("/api/v1/me", api.json(first).get("accessToken").asText())).get("id").asText();

        var conflict = api.post("/api/v1/auth/google", null,
            signIn(api, "dgb", new GoogleIdentity(sub(), email, true, "B")));
        assertThat(conflict.statusCode()).isEqualTo(409);

        var again = api.post("/api/v1/auth/google", null, "{\"idToken\":\"dga-" + subA + "\"}");
        assertThat(again.statusCode()).isEqualTo(200);
        var idAgain = api.json(api.get("/api/v1/me", api.json(again).get("accessToken").asText())).get("id").asText();
        assertThat(idAgain).isEqualTo(idA);
    }

    @Test
    void unknownTokenRejected() throws Exception {
        var response = new Api(port).post("/api/v1/auth/google", null, "{\"idToken\":\"nope\"}");
        assertThat(response.statusCode()).isEqualTo(400);
    }

    @Test
    void blankTokenRejected() throws Exception {
        var response = new Api(port).post("/api/v1/auth/google", null, "{\"idToken\":\" \"}");
        assertThat(response.statusCode()).isEqualTo(400);
    }

    @Autowired
    CapturingMailer mailer;

    /** Verifies the user's email through the real link flow, reading the token from the captured mail. */
    private void verifyEmail(Api api, TestUsers.TestUser user) throws Exception {
        String token = CapturingMailer.extractToken(mailer.awaitTo(user.email(), Duration.ofSeconds(10)).orElseThrow().body());
        assertThat(api.post("/api/v1/auth/email/verify", user.accessToken(), "{\"token\":\"" + token + "\"}").statusCode()).isEqualTo(204);
    }
}
