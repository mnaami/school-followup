package org.schoolfollowup.auth.domain;

import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Locale;
import org.schoolfollowup.auth.api.AuthDtos.TokenPair;
import org.schoolfollowup.auth.infra.AppUserRepository;
import org.schoolfollowup.auth.infra.JwtService;
import org.schoolfollowup.auth.infra.RefreshTokenRepository;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.ConflictException;
import org.schoolfollowup.common.api.UnauthorizedException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.crypto.factory.PasswordEncoderFactories;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuthService {

    static final Duration REFRESH_TTL = Duration.ofDays(30);
    static final long ACCESS_EXPIRES_IN_SECONDS = 900;
    private static final String INVALID_CREDENTIALS = "Invalid email or password";
    private static final String INVALID_REFRESH = "Invalid refresh token";

    private final AppUserRepository users;
    private final RefreshTokenRepository refreshTokens;
    private final JwtService jwt;
    private final Clock clock;
    private final PasswordEncoder encoder = PasswordEncoderFactories.createDelegatingPasswordEncoder();
    /** Compared against when the email is unknown, so both failure paths cost the same. */
    private final String dummyHash = encoder.encode("dummy-password");

    public AuthService(AppUserRepository users, RefreshTokenRepository refreshTokens, JwtService jwt, Clock clock) {
        this.users = users;
        this.refreshTokens = refreshTokens;
        this.jwt = jwt;
        this.clock = clock;
    }

    public static String normalizeEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }

    @Transactional
    public TokenPair register(String email, String password, String displayName) {
        String normalized = normalizeEmail(email);
        if (password.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new BadRequestException("Password is too long");
        }
        if (users.findByEmail(normalized).isPresent()) {
            throw new ConflictException("Email already registered");
        }
        AppUser user = new AppUser(normalized, displayName.trim(), clock.instant());
        user.setPasswordHash(encoder.encode(password));
        try {
            users.saveAndFlush(user);
        } catch (DataIntegrityViolationException e) {
            throw new ConflictException("Email already registered");
        }
        return issueTokens(user);
    }

    @Transactional
    public TokenPair login(String email, String password) {
        AppUser user = users.findByEmail(normalizeEmail(email)).orElse(null);
        String hash = user != null && user.getPasswordHash() != null ? user.getPasswordHash() : dummyHash;
        boolean matches = encoder.matches(password, hash);
        if (user == null || user.getPasswordHash() == null || !matches) {
            throw new UnauthorizedException(INVALID_CREDENTIALS);
        }
        return issueTokens(user);
    }

    /** Reuse of a revoked token revokes the user's whole family; that must commit despite the 401. */
    @Transactional(noRollbackFor = UnauthorizedException.class)
    public TokenPair refresh(String rawToken) {
        Instant now = clock.instant();
        RefreshToken token = refreshTokens.findByTokenHash(TokenHasher.hash(rawToken))
            .orElseThrow(() -> new UnauthorizedException(INVALID_REFRESH));
        if (token.isRevoked()) {
            refreshTokens.revokeAllForUser(token.getUserId(), now);
            throw new UnauthorizedException(INVALID_REFRESH);
        }
        if (!token.getExpiresAt().isAfter(now)) {
            throw new UnauthorizedException(INVALID_REFRESH);
        }
        AppUser user = users.findById(token.getUserId())
            .orElseThrow(() -> new UnauthorizedException(INVALID_REFRESH));
        token.revoke(now);
        return issueTokens(user);
    }

    @Transactional
    public void logout(String rawToken) {
        refreshTokens.findByTokenHash(TokenHasher.hash(rawToken)).ifPresent(t -> {
            if (!t.isRevoked()) {
                t.revoke(clock.instant());
            }
        });
    }

    @Transactional
    public TokenPair issueTokens(AppUser user) {
        Instant now = clock.instant();
        String raw = TokenHasher.newToken();
        refreshTokens.save(new RefreshToken(user.getId(), TokenHasher.hash(raw), now.plus(REFRESH_TTL), now));
        return new TokenPair(jwt.issueAccessToken(user.getId()), raw, ACCESS_EXPIRES_IN_SECONDS);
    }
}
