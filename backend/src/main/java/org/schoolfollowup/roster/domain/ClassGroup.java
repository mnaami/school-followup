package org.schoolfollowup.roster.domain;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.Table;
import java.util.HashSet;
import java.util.Set;
import java.util.UUID;
import org.schoolfollowup.common.domain.UuidV7;

@Entity
@Table(name = "class_group")
public class ClassGroup {

    @Id
    private UUID id;

    @Column(name = "institution_id", nullable = false)
    private UUID institutionId;

    @Column(nullable = false)
    private String name;

    @Column(name = "subject_hint")
    private String subjectHint;

    @Column(nullable = false)
    private boolean archived;

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "class_teacher", joinColumns = @JoinColumn(name = "class_id"))
    @Column(name = "user_id", nullable = false)
    private Set<UUID> teacherIds = new HashSet<>();

    protected ClassGroup() {}

    public ClassGroup(UUID institutionId, String name, String subjectHint) {
        this.id = UuidV7.next();
        this.institutionId = institutionId;
        this.name = name;
        this.subjectHint = subjectHint;
    }

    public void rename(String newName, String newSubjectHint) {
        this.name = newName;
        this.subjectHint = newSubjectHint;
    }

    public void archive() {
        this.archived = true;
    }

    public void setTeachers(Set<UUID> userIds) {
        teacherIds.clear();
        teacherIds.addAll(userIds);
    }

    public UUID getId() { return id; }
    public UUID getInstitutionId() { return institutionId; }
    public String getName() { return name; }
    public String getSubjectHint() { return subjectHint; }
    public boolean isArchived() { return archived; }
    public Set<UUID> getTeacherIds() { return Set.copyOf(teacherIds); }
}
