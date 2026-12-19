package org.schoolfollowup.parents.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;

/** A verified parent account linked to one student; the only way a parent reaches a student's data. */
@Entity
@Table(name = "parent_student")
@IdClass(ParentLinkId.class)
public class ParentLink {

    @Id
    @Column(name = "parent_user_id")
    private UUID parentUserId;

    @Id
    @Column(name = "student_id")
    private UUID studentId;

    @Column(name = "institution_id", nullable = false)
    private UUID institutionId;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Relation relation;

    @Column(name = "created_by", nullable = false)
    private UUID createdBy;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected ParentLink() {}

    public ParentLink(UUID parentUserId, UUID studentId, UUID institutionId, Relation relation, UUID createdBy,
                      Instant createdAt) {
        this.parentUserId = parentUserId;
        this.studentId = studentId;
        this.institutionId = institutionId;
        this.relation = relation;
        this.createdBy = createdBy;
        this.createdAt = createdAt;
    }

    public void changeRelation(Relation relation) {
        this.relation = relation;
    }

    public UUID getParentUserId() { return parentUserId; }
    public UUID getStudentId() { return studentId; }
    public UUID getInstitutionId() { return institutionId; }
    public Relation getRelation() { return relation; }
    public UUID getCreatedBy() { return createdBy; }
    public Instant getCreatedAt() { return createdAt; }
}
