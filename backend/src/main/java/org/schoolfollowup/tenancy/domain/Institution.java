package org.schoolfollowup.tenancy.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;
import org.schoolfollowup.common.domain.UuidV7;

@Entity
@Table(name = "institution")
public class Institution {

    @Id
    private UUID id;

    @Column(nullable = false)
    private String name;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private InstitutionKind kind;

    private String city;

    @Column(nullable = false)
    private String timezone;

    @Column(name = "default_riwaya", nullable = false)
    private String defaultRiwaya;

    @Column(name = "revision_interval_days", nullable = false)
    private int revisionIntervalDays;

    @Column(name = "created_by", nullable = false)
    private UUID createdBy;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected Institution() {}

    public Institution(UUID createdBy, Instant createdAt) {
        this.id = UuidV7.next();
        this.createdBy = createdBy;
        this.createdAt = createdAt;
    }

    /** Replaces every editable field (PUT semantics). */
    public void apply(String name, InstitutionKind kind, String city, String timezone, String defaultRiwaya,
                      int revisionIntervalDays) {
        this.name = name;
        this.kind = kind;
        this.city = city;
        this.timezone = timezone;
        this.defaultRiwaya = defaultRiwaya;
        this.revisionIntervalDays = revisionIntervalDays;
    }

    public UUID getId() { return id; }
    public String getName() { return name; }
    public InstitutionKind getKind() { return kind; }
    public String getCity() { return city; }
    public String getTimezone() { return timezone; }
    public String getDefaultRiwaya() { return defaultRiwaya; }
    public int getRevisionIntervalDays() { return revisionIntervalDays; }
    public UUID getCreatedBy() { return createdBy; }
    public Instant getCreatedAt() { return createdAt; }
}
