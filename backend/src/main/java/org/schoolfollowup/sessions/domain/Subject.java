package org.schoolfollowup.sessions.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.util.UUID;
import org.schoolfollowup.common.domain.UuidV7;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.common.i18n.Messages;

@Entity
@Table(name = "subject")
public class Subject {

    @Id
    private UUID id;

    /** Null for built-in subjects. */
    @Column(name = "institution_id")
    private UUID institutionId;

    @Column(nullable = false)
    private String code;

    @Column(name = "name_ar", nullable = false)
    private String nameAr;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private SubjectKind kind;

    @Column(nullable = false)
    private boolean archived;

    protected Subject() {}

    public Subject(UUID institutionId, String code, String nameAr, SubjectKind kind) {
        this.id = UuidV7.next();
        this.institutionId = institutionId;
        this.code = code;
        this.nameAr = nameAr;
        this.kind = kind;
    }

    public void rename(String newNameAr) {
        this.nameAr = newNameAr;
    }

    public void archive() {
        this.archived = true;
    }

    public boolean isBuiltIn() { return institutionId == null; }
    public UUID getId() { return id; }
    public UUID getInstitutionId() { return institutionId; }
    public String getCode() { return code; }
    public String getNameAr() { return nameAr; }
    /** Built-in subjects are translated; an institution's own keep the name it typed. */
    public String name(AppLanguage language) {
        return isBuiltIn() ? Messages.get(language, "subject." + code) : nameAr;
    }
    public SubjectKind getKind() { return kind; }
    public boolean isArchived() { return archived; }
}
