package org.schoolfollowup.auth.domain;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Locale;
import java.util.UUID;
import org.schoolfollowup.auth.api.AuthDtos.TokenPair;
import org.schoolfollowup.auth.infra.AppUserRepository;
import org.schoolfollowup.auth.infra.JwtService;
import org.schoolfollowup.auth.infra.RefreshTokenRepository;
import org.schoolfollowup.auth.infra.UserTokenRepository;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.ConflictException;
import org.schoolfollowup.common.api.UnauthorizedException;
import org.schoolfollowup.common.infra.MailDispatcher;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

@Service
public class AuthService {

    static final Duration REFRESH_TTL = Duration.ofDays(30);
    static final long ACCESS_EXPIRES_IN_SECONDS = 900;
    private static final String INVALID_CREDENTIALS = "Invalid email or password";
    private static final String INVALID_LINK = "Invalid or expired link";
    private static final Duration VERIFY_TTL = Duration.ofHours(48);
    private static final Duration RESET_TTL = Duration.ofHours(1);
    private static final String INVALID_REFRESH = "Invalid refresh token";

    private final AppUserRepository users;
    private final RefreshTokenRepository refreshTokens;
    private final JwtService jwt;
    private final Clock clock;
    private final UserTokenRepository userTokens;
    private final PasswordEncoder encoder;
    private final MailDispatcher mailer;
    private final AccountEmails emails;
    private final GoogleTokenVerifier google;
    private final TransactionTemplate tx;
    private final ApplicationEventPublisher events;
    /** Compared against when the email is unknown, so both failure paths cost the same. */
    private final String dummyHash;

    public AuthService(AppUserRepository users, RefreshTokenRepository refreshTokens, UserTokenRepository userTokens,
                       JwtService jwt, Clock clock, PasswordEncoder encoder, MailDispatcher mailer, AccountEmails emails,
                       GoogleTokenVerifier google, TransactionTemplate tx, ApplicationEventPublisher events) {
        this.users = users;
        this.refreshTokens = refreshTokens;
        this.userTokens = userTokens;
        this.jwt = jwt;
        this.clock = clock;
        this.encoder = encoder;
        this.mailer = mailer;
        this.emails = emails;
        this.google = google;
        this.tx = tx;
        this.events = events;
        this.dummyHash = encoder.encode("dummy-password");
    }

    public static String normalizeEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }

    @Transactional
    public TokenPair register(String email, String password, String displayName) {
        String normalized = normalizeEmail(email);
        PasswordPolicy.check(password);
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
        sendVerification(user);
        return issueTokens(user);
    }

    @Transactional
    public TokenPair login(String email, String password) {
        if (PasswordPolicy.tooLong(password)) {
            throw new UnauthorizedException(INVALID_CREDENTIALS);
        }
        AppUser user = users.findByEmail(normalizeEmail(email)).orElse(null);
        String hash = user != null && user.getPasswordHash() != null ? user.getPasswordHash() : dummyHash;
        boolean matches = encoder.matches(password, hash);
        if (user == null || user.getPasswordHash() == null || !matches) {
            throw new UnauthorizedException(INVALID_CREDENTIALS);
        }
        return issueTokens(user);
    }

    /** Verifies the token (a possible JWKS fetch) before any transaction, so no DB connection is held meanwhile. */
    public TokenPair googleSignIn(String idToken) {
        GoogleIdentity identity = google.verify(idToken);
        return tx.execute(status -> signInVerified(identity));
    }

    private TokenPair signInVerified(GoogleIdentity identity) {
        if (!identity.emailVerified() || identity.email() == null || identity.email().isBlank()) {
            throw new BadRequestException("Google account email is not verified");
        }
        AppUser user = users.findByGoogleSub(identity.sub()).orElse(null);
        if (user == null) {
            String email = normalizeEmail(identity.email());
            user = users.findByEmail(email).map(existing -> linkGoogle(existing, identity.sub())).orElse(null);
            if (user == null) {
                user = createGoogleUser(email, identity);
            }
        }
        events.publishEvent(new ParentClaimable(user.getId(), user.getEmail()));
        return issueTokens(user);
    }

    /** An unverified account may have been registered by someone else with this address: drop its password and sessions. */
    private AppUser linkGoogle(AppUser user, String sub) {
        if (user.getGoogleSub() != null && !user.getGoogleSub().equals(sub)) {
            throw new ConflictException("This email is linked to another Google account");
        }
        if (!user.isEmailVerified()) {
            user.setPasswordHash(null);
            refreshTokens.revokeAllForUser(user.getId(), clock.instant());
        }
        user.setGoogleSub(sub);
        user.setEmailVerified(true);
        return user;
    }

    private AppUser createGoogleUser(String email, GoogleIdentity identity) {
        String name = identity.name() == null ? "" : identity.name().trim();
        AppUser user = new AppUser(email, name.isEmpty() ? email.substring(0, email.indexOf('@')) : name, clock.instant());
        user.setEmailVerified(true);
        user.setGoogleSub(identity.sub());
        try {
            return users.saveAndFlush(user);
        } catch (DataIntegrityViolationException e) {
            throw new ConflictException("Account already exists, try again");
        }
    }

    /** Reuse of a revoked token revokes the user's whole family; that must commit despite the 401. */
    @Transactional(noRollbackFor = UnauthorizedException.class)
    public TokenPair refresh(String rawToken) {
        Instant now = clock.instant();
        String hash = TokenHasher.hash(rawToken);
        // Conditional update: of two concurrent refreshes with the same token only one affects a row.
        if (refreshTokens.consume(hash, now) != 1) {
            refreshTokens.findByTokenHash(hash).filter(RefreshToken::isRevoked)
                .ifPresent(t -> refreshTokens.revokeAllForUser(t.getUserId(), now));
            throw new UnauthorizedException(INVALID_REFRESH);
        }
        RefreshToken token = refreshTokens.findByTokenHash(hash).orElseThrow();
        AppUser user = users.findById(token.getUserId())
            .orElseThrow(() -> new UnauthorizedException(INVALID_REFRESH));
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

    /** Sends a fresh verification link; nothing is sent when the address is already verified. */
    @Transactional
    public void requestEmailVerification(UUID userId) {
        AppUser user = users.findById(userId).orElseThrow(() -> new UnauthorizedException("Authentication required"));
        if (!user.isEmailVerified()) {
            sendVerification(user);
        }
    }

    /** Only the signed-in owner of the token may verify; anyone else gets the generic invalid-link error. */
    @Transactional
    public void verifyEmail(UUID callerId, String rawToken) {
        userTokens.findByTokenHash(TokenHasher.hash(rawToken))
            .filter(t -> t.getPurpose() == UserToken.Purpose.VERIFY_EMAIL && t.getUserId().equals(callerId))
            .orElseThrow(() -> new BadRequestException(INVALID_LINK));
        useToken(rawToken, UserToken.Purpose.VERIFY_EMAIL);
        users.findById(callerId).ifPresent(u -> {
            u.setEmailVerified(true);
            events.publishEvent(new ParentClaimable(u.getId(), u.getEmail()));
        });
    }

    /** Always silent about whether the email exists. */
    @Transactional
    public void forgotPassword(String email) {
        users.findByEmail(normalizeEmail(email)).ifPresent(user -> {
            String raw = issueUserToken(user, UserToken.Purpose.RESET_PASSWORD, RESET_TTL);
            var mail = emails.passwordReset(raw);
            mailer.sendAfterCommit(user.getEmail(), mail.subject(), mail.body());
        });
    }

    @Transactional
    public void resetPassword(String rawToken, String newPassword) {
        PasswordPolicy.check(newPassword);
        UserToken token = useToken(rawToken, UserToken.Purpose.RESET_PASSWORD);
        AppUser user = users.findById(token.getUserId()).orElseThrow(() -> new BadRequestException(INVALID_LINK));
        user.setPasswordHash(encoder.encode(newPassword));
        refreshTokens.revokeAllForUser(user.getId(), clock.instant());
    }

    private void sendVerification(AppUser user) {
        String raw = issueUserToken(user, UserToken.Purpose.VERIFY_EMAIL, VERIFY_TTL);
        var mail = emails.verification(raw);
        mailer.sendAfterCommit(user.getEmail(), mail.subject(), mail.body());
    }

    private String issueUserToken(AppUser user, UserToken.Purpose purpose, Duration ttl) {
        Instant now = clock.instant();
        String raw = TokenHasher.newToken();
        userTokens.save(new UserToken(user.getId(), purpose, TokenHasher.hash(raw), now.plus(ttl), now));
        return raw;
    }

    /** Marks a single-use token as used; unknown, wrong-purpose, used or expired all look the same. */
    private UserToken useToken(String rawToken, UserToken.Purpose purpose) {
        Instant now = clock.instant();
        String hash = TokenHasher.hash(rawToken);
        UserToken token = userTokens.findByTokenHash(hash)
            .filter(t -> t.getPurpose() == purpose)
            .orElseThrow(() -> new BadRequestException(INVALID_LINK));
        // Conditional update: of two concurrent requests with the same token only one affects a row.
        if (userTokens.consume(hash, purpose, now) != 1) {
            throw new BadRequestException(INVALID_LINK);
        }
        return token;
    }
}
