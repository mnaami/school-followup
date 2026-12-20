package org.schoolfollowup.auth.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;
import org.schoolfollowup.common.domain.UuidV7;

@Entity
@Table(name = "refresh_token")
public class RefreshToken {

    @Id
    private UUID id;

    @Column(name = "user_id", nullable = false)
    private UUID userId;

    @Column(name = "token_hash", nullable = false, unique = true)
    private String tokenHash;

    @Column(name = "expires_at", nullable = false)
    private Instant expiresAt;

    @Column(name = "revoked_at")
    private Instant revokedAt;

    @Column(name = "device_label")
    private String deviceLabel;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    /** When rotation replaced this token; logout and revoke-all leave it null. */
    @Column(name = "replaced_at")
    private Instant replacedAt;

    @Column(name = "replaced_by_id")
    private UUID replacedById;

    protected RefreshToken() {}

    public RefreshToken(UUID userId, String tokenHash, Instant expiresAt, Instant createdAt) {
        this.id = UuidV7.next();
        this.userId = userId;
        this.tokenHash = tokenHash;
        this.expiresAt = expiresAt;
        this.createdAt = createdAt;
    }

    public UUID getId() { return id; }
    public UUID getUserId() { return userId; }
    public String getTokenHash() { return tokenHash; }
    public Instant getExpiresAt() { return expiresAt; }
    public Instant getRevokedAt() { return revokedAt; }
    public boolean isRevoked() { return revokedAt != null; }
    public void revoke(Instant now) { this.revokedAt = now; }
    public Instant getReplacedAt() { return replacedAt; }
    public UUID getReplacedById() { return replacedById; }
    public void replacedBy(UUID successorId) { this.replacedById = successorId; }

    /** Live: not revoked and not expired. */
    public boolean isLive(Instant now) { return revokedAt == null && expiresAt.isAfter(now); }
}
