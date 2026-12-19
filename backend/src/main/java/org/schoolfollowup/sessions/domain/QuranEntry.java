package org.schoolfollowup.sessions.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import org.schoolfollowup.progress.domain.EntryKind;

/** One recitation range recorded for a student. The id is client-generated; BASELINE entries have no session. */
@Entity
@Table(name = "quran_entry")
public class QuranEntry {

    @Id
    private UUID id;

    @Column(name = "institution_id", nullable = false)
    private UUID institutionId;

    @Column(name = "student_id", nullable = false)
    private UUID studentId;

    @Column(name = "session_id")
    private UUID sessionId;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private EntryKind kind;

    @Column(nullable = false)
    private String riwaya;

    @Column(name = "from_idx", nullable = false)
    private int fromIdx;

    @Column(name = "to_idx", nullable = false)
    private int toIdx;

    @Column(name = "rating_level_id")
    private UUID ratingLevelId;

    @Column(name = "entry_date", nullable = false)
    private LocalDate entryDate;

    @Column(name = "mistakes_note")
    private String mistakesNote;

    @Column(name = "private_note")
    private String privateNote;

    @Column(name = "recorded_by", nullable = false)
    private UUID recordedBy;

    @Column(name = "recorded_at", nullable = false)
    private Instant recordedAt;

    protected QuranEntry() {}

    public QuranEntry(UUID id, UUID institutionId, UUID studentId, UUID sessionId, EntryKind kind, String riwaya,
                      int fromIdx, int toIdx, UUID ratingLevelId, LocalDate entryDate, String mistakesNote,
                      String privateNote, UUID recordedBy, Instant recordedAt) {
        this.id = id;
        this.institutionId = institutionId;
        this.studentId = studentId;
        this.sessionId = sessionId;
        this.kind = kind;
        this.riwaya = riwaya;
        this.fromIdx = fromIdx;
        this.toIdx = toIdx;
        this.ratingLevelId = ratingLevelId;
        this.entryDate = entryDate;
        this.mistakesNote = mistakesNote;
        this.privateNote = privateNote;
        this.recordedBy = recordedBy;
        this.recordedAt = recordedAt;
    }

    public UUID getId() { return id; }
    public UUID getInstitutionId() { return institutionId; }
    public UUID getStudentId() { return studentId; }
    public UUID getSessionId() { return sessionId; }
    public EntryKind getKind() { return kind; }
    public String getRiwaya() { return riwaya; }
    public int getFromIdx() { return fromIdx; }
    public int getToIdx() { return toIdx; }
    public UUID getRatingLevelId() { return ratingLevelId; }
    public LocalDate getEntryDate() { return entryDate; }
    public String getMistakesNote() { return mistakesNote; }
    public String getPrivateNote() { return privateNote; }
    public UUID getRecordedBy() { return recordedBy; }
    public Instant getRecordedAt() { return recordedAt; }
}
