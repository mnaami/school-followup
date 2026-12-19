package org.schoolfollowup.sessions.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

/** A teaching session. The id is client-generated; {@code teacherId} is whoever first recorded it. */
@Entity
@Table(name = "session")
public class Session {

    @Id
    private UUID id;

    @Column(name = "institution_id", nullable = false)
    private UUID institutionId;

    @Column(name = "class_id", nullable = false)
    private UUID classId;

    @Column(name = "subject_id", nullable = false)
    private UUID subjectId;

    @Column(name = "teacher_id", nullable = false)
    private UUID teacherId;

    @Column(name = "date", nullable = false)
    private LocalDate date;

    private String note;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    protected Session() {}

    public Session(UUID id, UUID institutionId, UUID classId, UUID subjectId, UUID teacherId, LocalDate date,
                   String note, Instant now) {
        this.id = id;
        this.institutionId = institutionId;
        this.classId = classId;
        this.subjectId = subjectId;
        this.teacherId = teacherId;
        this.date = date;
        this.note = note;
        this.createdAt = now;
        this.updatedAt = now;
    }

    /** Replaces the editable fields; the creator ({@code teacherId}) and {@code createdAt} stay. */
    public void update(UUID newClassId, UUID newSubjectId, LocalDate newDate, String newNote, Instant now) {
        this.classId = newClassId;
        this.subjectId = newSubjectId;
        this.date = newDate;
        this.note = newNote;
        this.updatedAt = now;
    }

    public UUID getId() { return id; }
    public UUID getInstitutionId() { return institutionId; }
    public UUID getClassId() { return classId; }
    public UUID getSubjectId() { return subjectId; }
    public UUID getTeacherId() { return teacherId; }
    public LocalDate getDate() { return date; }
    public String getNote() { return note; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
