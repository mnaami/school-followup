package org.schoolfollowup.auth.infra;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.security.oauth2.jwt.JwtException;

class JwtServiceTest {

    private final Clock clock = Clock.fixed(Instant.parse("2026-12-19T10:00:00Z"), ZoneOffset.UTC);
    private final JwtService service =
        new JwtService(new JwtProperties("unit-test-secret-0123456789abcdefghij"), clock);

    @Test
    void roundTrip() {
        UUID user = UUID.randomUUID();
        var jwt = service.decoder().decode(service.issueAccessToken(user));
        assertThat(jwt.getSubject()).isEqualTo(user.toString());
        assertThat(Duration.between(jwt.getIssuedAt(), jwt.getExpiresAt()).toSeconds()).isEqualTo(900);
    }

    @Test
    void rejectsTamperedToken() {
        String token = service.issueAccessToken(UUID.randomUUID());
        // Flip a character in the middle of the signature (the final base64url char carries unused padding bits).
        int i = token.length() - 10;
        String tampered = token.substring(0, i) + (token.charAt(i) == 'A' ? 'B' : 'A') + token.substring(i + 1);
        assertThatThrownBy(() -> service.decoder().decode(tampered)).isInstanceOf(JwtException.class);
    }

    @Test
    void rejectsShortSecret() {
        assertThatThrownBy(() -> new JwtProperties("too-short")).isInstanceOf(IllegalArgumentException.class);
    }
}
