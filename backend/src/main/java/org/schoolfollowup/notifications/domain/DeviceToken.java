package org.schoolfollowup.notifications.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;

/** A push token of one device; it belongs to the last user who registered it. Upserted by native SQL. */
@Entity
@Table(name = "device_token")
public class DeviceToken {

    @Id
    private UUID id;

    @Column(name = "user_id", nullable = false)
    private UUID userId;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private DevicePlatform platform;

    @Column(nullable = false)
    private String token;

    @Column(name = "last_seen_at", nullable = false)
    private Instant lastSeenAt;

    protected DeviceToken() {}

    public UUID getId() { return id; }
    public UUID getUserId() { return userId; }
    public DevicePlatform getPlatform() { return platform; }
    public String getToken() { return token; }
    public Instant getLastSeenAt() { return lastSeenAt; }
}
