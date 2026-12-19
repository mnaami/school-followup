package org.schoolfollowup.auth.infra;

import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.jwk.source.JWKSource;
import com.nimbusds.jose.jwk.source.JWKSourceBuilder;
import com.nimbusds.jose.proc.JWSVerificationKeySelector;
import com.nimbusds.jose.proc.SecurityContext;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.proc.DefaultJWTProcessor;
import java.net.MalformedURLException;
import java.net.URI;
import java.time.Clock;
import java.time.Duration;
import java.util.List;
import java.util.Set;
import org.schoolfollowup.auth.domain.GoogleIdentity;
import org.schoolfollowup.auth.domain.GoogleTokenVerifier;
import org.schoolfollowup.common.api.BadRequestException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

/** Verifies Google ID tokens: RS256 signature against Google's JWKS, issuer, audience and expiry. */
@Component
public class NimbusGoogleTokenVerifier implements GoogleTokenVerifier {

    private static final String JWKS_URL = "https://www.googleapis.com/oauth2/v3/certs";
    private static final Set<String> ISSUERS = Set.of("accounts.google.com", "https://accounts.google.com");
    private static final Duration EXPIRY_LEEWAY = Duration.ofSeconds(60);
    private static final String INVALID = "Invalid Google ID token";

    private final List<String> clientIds;
    private final Clock clock;
    private final DefaultJWTProcessor<SecurityContext> processor = new DefaultJWTProcessor<>();

    @Autowired
    public NimbusGoogleTokenVerifier(GoogleProperties properties, Clock clock) {
        this(properties, clock, remoteJwks());
    }

    NimbusGoogleTokenVerifier(GoogleProperties properties, Clock clock, JWKSource<SecurityContext> jwks) {
        this.clientIds = properties.clientIds();
        this.clock = clock;
        processor.setJWSKeySelector(new JWSVerificationKeySelector<>(JWSAlgorithm.RS256, jwks));
        // Claims are all checked in verify(): two valid issuer spellings, and expiry must use the Clock bean
        // (Nimbus's default verifier would compare against the system time).
        processor.setJWTClaimsSetVerifier((claims, context) -> { });
    }

    private static JWKSource<SecurityContext> remoteJwks() {
        try {
            return JWKSourceBuilder.create(URI.create(JWKS_URL).toURL()).build();
        } catch (MalformedURLException e) {
            throw new IllegalStateException(e);
        }
    }

    @Override
    public GoogleIdentity verify(String idToken) {
        if (clientIds.isEmpty()) {
            throw new BadRequestException("Google sign-in is not configured");
        }
        try {
            JWTClaimsSet claims = processor.process(idToken, null);
            if (claims.getIssuer() == null || !ISSUERS.contains(claims.getIssuer())) {
                throw new BadRequestException(INVALID);
            }
            List<String> audience = claims.getAudience();
            if (audience == null || audience.stream().noneMatch(clientIds::contains)) {
                throw new BadRequestException(INVALID);
            }
            var exp = claims.getExpirationTime();
            if (exp == null || !exp.toInstant().plus(EXPIRY_LEEWAY).isAfter(clock.instant())) {
                throw new BadRequestException(INVALID);
            }
            String sub = claims.getSubject();
            if (sub == null || sub.isBlank()) {
                throw new BadRequestException(INVALID);
            }
            return new GoogleIdentity(sub, claims.getStringClaim("email"), emailVerified(claims),
                claims.getStringClaim("name"));
        } catch (BadRequestException e) {
            throw e;
        } catch (Exception e) {
            throw new BadRequestException(INVALID);
        }
    }

    /** Google sends a boolean; some token paths send the string "true". Anything else is not verified. */
    private static boolean emailVerified(JWTClaimsSet claims) {
        Object value = claims.getClaim("email_verified");
        return Boolean.TRUE.equals(value) || "true".equals(value);
    }
}
