package org.schoolfollowup.tenancy.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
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

    @Column(name = "prayer_wilaya")
    private String prayerWilaya;

    @Column(name = "prayer_fajr_correction", nullable = false)
    private int prayerFajrCorrection;

    @Column(name = "prayer_dhuhr_correction", nullable = false)
    private int prayerDhuhrCorrection;

    @Column(name = "prayer_asr_correction", nullable = false)
    private int prayerAsrCorrection;

    @Column(name = "prayer_maghrib_correction", nullable = false)
    private int prayerMaghribCorrection;

    @Column(name = "prayer_isha_correction", nullable = false)
    private int prayerIshaCorrection;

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

    /** Replaces the wilaya and all five corrections; not part of {@link #apply}, which the institution PUT uses. */
    public void applyPrayerSettings(@Nullable String wilaya, int fajr, int dhuhr, int asr, int maghrib, int isha) {
        this.prayerWilaya = wilaya;
        this.prayerFajrCorrection = fajr;
        this.prayerDhuhrCorrection = dhuhr;
        this.prayerAsrCorrection = asr;
        this.prayerMaghribCorrection = maghrib;
        this.prayerIshaCorrection = isha;
    }

    public UUID getId() { return id; }
    public String getName() { return name; }
    public InstitutionKind getKind() { return kind; }
    public String getCity() { return city; }
    public String getTimezone() { return timezone; }
    public String getDefaultRiwaya() { return defaultRiwaya; }
    public int getRevisionIntervalDays() { return revisionIntervalDays; }
    public @Nullable String getPrayerWilaya() { return prayerWilaya; }
    public int getPrayerFajrCorrection() { return prayerFajrCorrection; }
    public int getPrayerDhuhrCorrection() { return prayerDhuhrCorrection; }
    public int getPrayerAsrCorrection() { return prayerAsrCorrection; }
    public int getPrayerMaghribCorrection() { return prayerMaghribCorrection; }
    public int getPrayerIshaCorrection() { return prayerIshaCorrection; }
    public UUID getCreatedBy() { return createdBy; }
    public Instant getCreatedAt() { return createdAt; }
}
