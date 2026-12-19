package org.schoolfollowup.progress.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDate;
import java.util.UUID;

/** A memorized range of a student, derived from entries. Behaviour and repository arrive with the progress task. */
@Entity
@Table(name = "student_quran_segment")
public class StudentQuranSegment {

    @Id
    private UUID id;

    @Column(name = "student_id", nullable = false)
    private UUID studentId;

    @Column(nullable = false)
    private String riwaya;

    @Column(name = "from_idx", nullable = false)
    private int fromIdx;

    @Column(name = "to_idx", nullable = false)
    private int toIdx;

    @Column(name = "memorized_on", nullable = false)
    private LocalDate memorizedOn;

    @Column(name = "last_revised_on")
    private LocalDate lastRevisedOn;

    @Column(name = "last_rating_level_id")
    private UUID lastRatingLevelId;

    @Column(name = "last_flags_revision", nullable = false)
    private boolean lastFlagsRevision;

    @Column(name = "last_entry_id")
    private UUID lastEntryId;

    protected StudentQuranSegment() {}

    public StudentQuranSegment(UUID id, UUID studentId, String riwaya, int fromIdx, int toIdx, LocalDate memorizedOn,
                               LocalDate lastRevisedOn, UUID lastRatingLevelId, boolean lastFlagsRevision,
                               UUID lastEntryId) {
        this.id = id;
        this.studentId = studentId;
        this.riwaya = riwaya;
        this.fromIdx = fromIdx;
        this.toIdx = toIdx;
        this.memorizedOn = memorizedOn;
        this.lastRevisedOn = lastRevisedOn;
        this.lastRatingLevelId = lastRatingLevelId;
        this.lastFlagsRevision = lastFlagsRevision;
        this.lastEntryId = lastEntryId;
    }

    public UUID getId() { return id; }
    public UUID getStudentId() { return studentId; }
    public String getRiwaya() { return riwaya; }
    public int getFromIdx() { return fromIdx; }
    public int getToIdx() { return toIdx; }
    public LocalDate getMemorizedOn() { return memorizedOn; }
    public LocalDate getLastRevisedOn() { return lastRevisedOn; }
    public UUID getLastRatingLevelId() { return lastRatingLevelId; }
    public boolean isLastFlagsRevision() { return lastFlagsRevision; }
    public UUID getLastEntryId() { return lastEntryId; }
}
