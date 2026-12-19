package org.schoolfollowup.roster.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import org.schoolfollowup.common.domain.UuidV7;

@Entity
@Table(name = "student")
public class Student {

    @Id
    private UUID id;

    @Column(name = "institution_id", nullable = false)
    private UUID institutionId;

    @Column(name = "first_name", nullable = false)
    private String firstName;

    @Column(name = "last_name", nullable = false)
    private String lastName;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Gender gender;

    @Column(name = "birth_date")
    private LocalDate birthDate;

    /** Riwaya code, or null to follow the institution's default. */
    private String riwaya;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Direction direction;

    @Enumerated(EnumType.STRING)
    @Column(name = "tracking_unit", nullable = false)
    private TrackingUnit trackingUnit;

    @Column(name = "target_from_idx")
    private Integer targetFromIdx;

    @Column(name = "target_to_idx")
    private Integer targetToIdx;

    @Column(nullable = false)
    private boolean active = true;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected Student() {}

    public Student(UUID institutionId, Instant createdAt) {
        this.id = UuidV7.next();
        this.institutionId = institutionId;
        this.createdAt = createdAt;
    }

    /** Replaces every editable field (PUT semantics); never touches enrollment or the active flag. */
    public void apply(String firstName, String lastName, Gender gender, LocalDate birthDate, String riwaya,
                      Direction direction, TrackingUnit trackingUnit, Integer targetFromIdx, Integer targetToIdx) {
        this.firstName = firstName;
        this.lastName = lastName;
        this.gender = gender;
        this.birthDate = birthDate;
        this.riwaya = riwaya;
        this.direction = direction;
        this.trackingUnit = trackingUnit;
        this.targetFromIdx = targetFromIdx;
        this.targetToIdx = targetToIdx;
    }

    public void deactivate() {
        this.active = false;
    }

    public UUID getId() { return id; }
    public UUID getInstitutionId() { return institutionId; }
    public String getFirstName() { return firstName; }
    public String getLastName() { return lastName; }
    public Gender getGender() { return gender; }
    public LocalDate getBirthDate() { return birthDate; }
    public String getRiwaya() { return riwaya; }
    public Direction getDirection() { return direction; }
    public TrackingUnit getTrackingUnit() { return trackingUnit; }
    public Integer getTargetFromIdx() { return targetFromIdx; }
    public Integer getTargetToIdx() { return targetToIdx; }
    public boolean isActive() { return active; }
    public Instant getCreatedAt() { return createdAt; }
}
