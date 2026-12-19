package org.schoolfollowup.auth.infra;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.nimbusds.jose.JOSEException;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.RSASSASigner;
import com.nimbusds.jose.jwk.JWKSet;
import com.nimbusds.jose.jwk.RSAKey;
import com.nimbusds.jose.jwk.gen.RSAKeyGenerator;
import com.nimbusds.jose.jwk.source.ImmutableJWKSet;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Date;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.common.api.BadRequestException;

class NimbusGoogleTokenVerifierTest {

    private static final String CLIENT_ID = "client-1.apps.googleusercontent.com";
    private static final Instant NOW = Instant.parse("2026-12-19T10:00:00Z");
    private static final Clock CLOCK = Clock.fixed(NOW, ZoneOffset.UTC);

    private final RSAKey key = generate("kid-1");
    private final RSAKey otherKey = generate("kid-1");

    private static RSAKey generate(String kid) {
        try {
            return new RSAKeyGenerator(2048).keyID(kid).generate();
        } catch (JOSEException e) {
            throw new IllegalStateException(e);
        }
    }

    private NimbusGoogleTokenVerifier verifier(List<String> clientIds) {
        return new NimbusGoogleTokenVerifier(new GoogleProperties(clientIds), CLOCK,
            new ImmutableJWKSet<>(new JWKSet(key.toPublicJWK())));
    }

    private String token(RSAKey signer, String iss, String aud, Instant exp, Object emailVerified) throws Exception {
        var claims = new JWTClaimsSet.Builder()
            .issuer(iss).audience(aud).subject("sub-123")
            .issueTime(Date.from(NOW.minusSeconds(60))).expirationTime(Date.from(exp))
            .claim("email", "Ali@Example.com").claim("name", "Ali");
        if (emailVerified != null) {
            claims.claim("email_verified", emailVerified);
        }
        var jwt = new SignedJWT(new JWSHeader.Builder(JWSAlgorithm.RS256).keyID(signer.getKeyID()).build(), claims.build());
        jwt.sign(new RSASSASigner(signer));
        return jwt.serialize();
    }

    private String valid() throws Exception {
        return token(key, "https://accounts.google.com", CLIENT_ID, NOW.plusSeconds(600), true);
    }

    @Test
    void validTokenYieldsIdentity() throws Exception {
        var identity = verifier(List.of("other", CLIENT_ID)).verify(valid());
        assertThat(identity.sub()).isEqualTo("sub-123");
        assertThat(identity.email()).isEqualTo("Ali@Example.com");
        assertThat(identity.emailVerified()).isTrue();
        assertThat(identity.name()).isEqualTo("Ali");
    }

    @Test
    void bareIssuerAccepted() throws Exception {
        String t = token(key, "accounts.google.com", CLIENT_ID, NOW.plusSeconds(600), true);
        assertThat(verifier(List.of(CLIENT_ID)).verify(t).sub()).isEqualTo("sub-123");
    }

    @Test
    void stringEmailVerifiedClaimAccepted() throws Exception {
        String t = token(key, "https://accounts.google.com", CLIENT_ID, NOW.plusSeconds(600), "true");
        assertThat(verifier(List.of(CLIENT_ID)).verify(t).emailVerified()).isTrue();
    }

    @Test
    void missingEmailVerifiedClaimMeansNotVerified() throws Exception {
        String t = token(key, "https://accounts.google.com", CLIENT_ID, NOW.plusSeconds(600), null);
        assertThat(verifier(List.of(CLIENT_ID)).verify(t).emailVerified()).isFalse();
    }

    @Test
    void wrongAudienceRejected() throws Exception {
        assertThatThrownBy(() -> verifier(List.of("someone-else")).verify(valid()))
            .isInstanceOf(BadRequestException.class).hasMessage("Invalid Google ID token");
    }

    @Test
    void wrongIssuerRejected() throws Exception {
        String t = token(key, "https://evil.example.com", CLIENT_ID, NOW.plusSeconds(600), true);
        assertThatThrownBy(() -> verifier(List.of(CLIENT_ID)).verify(t))
            .isInstanceOf(BadRequestException.class).hasMessage("Invalid Google ID token");
    }

    @Test
    void expiredRejected() throws Exception {
        String t = token(key, "https://accounts.google.com", CLIENT_ID, NOW.minusSeconds(120), true);
        assertThatThrownBy(() -> verifier(List.of(CLIENT_ID)).verify(t))
            .isInstanceOf(BadRequestException.class).hasMessage("Invalid Google ID token");
    }

    @Test
    void badSignatureRejected() throws Exception {
        String t = token(otherKey, "https://accounts.google.com", CLIENT_ID, NOW.plusSeconds(600), true);
        assertThatThrownBy(() -> verifier(List.of(CLIENT_ID)).verify(t))
            .isInstanceOf(BadRequestException.class).hasMessage("Invalid Google ID token");
    }

    @Test
    void malformedRejected() {
        assertThatThrownBy(() -> verifier(List.of(CLIENT_ID)).verify("not-a-jwt"))
            .isInstanceOf(BadRequestException.class).hasMessage("Invalid Google ID token");
    }

    @Test
    void emptyClientIdsRejected() throws Exception {
        assertThatThrownBy(() -> verifier(List.of()).verify(valid()))
            .isInstanceOf(BadRequestException.class).hasMessage("Google sign-in is not configured");
    }
}
