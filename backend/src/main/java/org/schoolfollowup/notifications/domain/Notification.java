package org.schoolfollowup.notifications.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

/** One in-app notification for a parent about one student in one session. Rows are inserted by native SQL. */
@Entity
@Table(name = "notification")
public class Notification {

    @Id
    private UUID id;

    @Column(name = "user_id", nullable = false)
    private UUID userId;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private NotificationType type;

    @Column(name = "student_id", nullable = false)
    private UUID studentId;

    @Column(name = "session_id", nullable = false)
    private UUID sessionId;

    @Column(name = "institution_id", nullable = false)
    private UUID institutionId;

    @Column(name = "title_ar", nullable = false)
    private String titleAr;

    @Column(name = "body_ar", nullable = false)
    private String bodyAr;

    @Column(name = "read_at")
    private @Nullable Instant readAt;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected Notification() {}

    public UUID getId() { return id; }
    public UUID getUserId() { return userId; }
    public NotificationType getType() { return type; }
    public UUID getStudentId() { return studentId; }
    public UUID getSessionId() { return sessionId; }
    public UUID getInstitutionId() { return institutionId; }
    public String getTitleAr() { return titleAr; }
    public String getBodyAr() { return bodyAr; }
    public @Nullable Instant getReadAt() { return readAt; }
    public Instant getCreatedAt() { return createdAt; }
}
