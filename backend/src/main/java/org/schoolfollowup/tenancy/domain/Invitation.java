package org.schoolfollowup.tenancy.domain;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.MapKeyColumn;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.schoolfollowup.common.domain.UuidV7;

@Entity
@Table(name = "invitation")
public class Invitation {

    @Id
    private UUID id;

    @Column(name = "institution_id", nullable = false)
    private UUID institutionId;

    @Column(nullable = false)
    private String email;

    @Enumerated(EnumType.STRING)
    @Column(name = "intended", nullable = false)
    private InvitationKind kind;

    /**
     * Students a PARENT invitation links on acceptance, each with its relation (FATHER, MOTHER or GUARDIAN: the
     * parents feature's Relation, kept as text here); empty for staff invitations.
     */
    @ElementCollection
    @CollectionTable(name = "invitation_student", joinColumns = @JoinColumn(name = "invitation_id"))
    @MapKeyColumn(name = "student_id")
    @Column(name = "relation", nullable = false)
    private Map<UUID, String> students = new HashMap<>();

    @Column(name = "token_hash", nullable = false)
    private String tokenHash;

    @Column(name = "expires_at", nullable = false)
    private Instant expiresAt;

    @Column(name = "accepted_at")
    private Instant acceptedAt;

    @Column(name = "revoked_at")
    private Instant revokedAt;

    @Column(name = "created_by", nullable = false)
    private UUID createdBy;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected Invitation() {}

    public Invitation(UUID institutionId, String email, Role role, String tokenHash, Instant expiresAt,
                      UUID createdBy, Instant createdAt) {
        this(institutionId, email, InvitationKind.of(role), tokenHash, expiresAt, createdBy, createdAt);
    }

    private Invitation(UUID institutionId, String email, InvitationKind kind, String tokenHash, Instant expiresAt,
                       UUID createdBy, Instant createdAt) {
        this.id = UuidV7.next();
        this.institutionId = institutionId;
        this.email = email;
        this.kind = kind;
        this.tokenHash = tokenHash;
        this.expiresAt = expiresAt;
        this.createdBy = createdBy;
        this.createdAt = createdAt;
    }

    /** A PARENT invitation without students yet; add them with {@link #addStudent}. */
    public static Invitation forParent(UUID institutionId, String email, String tokenHash, Instant expiresAt,
                                       UUID createdBy, Instant createdAt) {
        return new Invitation(institutionId, email, InvitationKind.PARENT, tokenHash, expiresAt, createdBy, createdAt);
    }

    /** Re-sends a pending PARENT invitation: new token, new expiry. */
    public void renewForParent(String tokenHash, Instant expiresAt) {
        this.tokenHash = tokenHash;
        this.expiresAt = expiresAt;
    }

    /** Adds the student, or changes its relation when it is already on the invitation. */
    public void putStudent(UUID studentId, String relation) {
        students.put(studentId, relation);
    }

    /** Removes the student and returns true if it was on the invitation. */
    public boolean removeStudent(UUID studentId) {
        return students.remove(studentId) != null;
    }

    public void revoke(Instant now) {
        this.revokedAt = now;
    }

    /** Marks a pending invitation used; the caller holds its row lock. */
    public void markAccepted(Instant now) {
        this.acceptedAt = now;
    }

    public UUID getId() { return id; }
    public UUID getInstitutionId() { return institutionId; }
    public String getEmail() { return email; }
    public InvitationKind getKind() { return kind; }
    /** The membership role of a staff invitation; null for PARENT. */
    public Role getRole() { return kind.role(); }
    /** Student ID to relation, for a PARENT invitation. */
    public Map<UUID, String> getStudents() { return Map.copyOf(students); }
    public Set<UUID> getStudentIds() { return Set.copyOf(students.keySet()); }
    public UUID getCreatedBy() { return createdBy; }
    public Instant getExpiresAt() { return expiresAt; }
}
