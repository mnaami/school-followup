package org.schoolfollowup.tenancy.domain;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.HashSet;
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

    /** FATHER, MOTHER or GUARDIAN for a PARENT invitation; null for staff (parents' Relation, kept as text here). */
    private String relation;

    /** Students a PARENT invitation links on acceptance; empty for staff invitations. */
    @ElementCollection
    @CollectionTable(name = "invitation_student", joinColumns = @JoinColumn(name = "invitation_id"))
    @Column(name = "student_id", nullable = false)
    private Set<UUID> studentIds = new HashSet<>();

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
        this(institutionId, email, InvitationKind.of(role), null, tokenHash, expiresAt, createdBy, createdAt);
    }

    private Invitation(UUID institutionId, String email, InvitationKind kind, String relation, String tokenHash,
                       Instant expiresAt, UUID createdBy, Instant createdAt) {
        this.id = UuidV7.next();
        this.institutionId = institutionId;
        this.email = email;
        this.kind = kind;
        this.relation = relation;
        this.tokenHash = tokenHash;
        this.expiresAt = expiresAt;
        this.createdBy = createdBy;
        this.createdAt = createdAt;
    }

    /** A PARENT invitation without students yet; add them with {@link #addStudent}. */
    public static Invitation forParent(UUID institutionId, String email, String relation, String tokenHash,
                                       Instant expiresAt, UUID createdBy, Instant createdAt) {
        return new Invitation(institutionId, email, InvitationKind.PARENT, relation, tokenHash, expiresAt, createdBy,
            createdAt);
    }

    /** Re-sends a pending PARENT invitation: new token, new expiry, the latest relation. */
    public void renewForParent(String relation, String tokenHash, Instant expiresAt) {
        this.relation = relation;
        this.tokenHash = tokenHash;
        this.expiresAt = expiresAt;
    }

    public void addStudent(UUID studentId) {
        studentIds.add(studentId);
    }

    /** Removes the student and returns true if it was on the invitation. */
    public boolean removeStudent(UUID studentId) {
        return studentIds.remove(studentId);
    }

    public void revoke(Instant now) {
        this.revokedAt = now;
    }

    public UUID getId() { return id; }
    public UUID getInstitutionId() { return institutionId; }
    public String getEmail() { return email; }
    public InvitationKind getKind() { return kind; }
    /** The membership role of a staff invitation; null for PARENT. */
    public Role getRole() { return kind.role(); }
    public String getRelation() { return relation; }
    public Set<UUID> getStudentIds() { return Set.copyOf(studentIds); }
    public Instant getExpiresAt() { return expiresAt; }
}
