package org.schoolfollowup.sessions.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.util.UUID;
import org.schoolfollowup.common.domain.UuidV7;
import org.schoolfollowup.common.i18n.AppLanguage;

@Entity
@Table(name = "rating_scale_level")
public class RatingLevel {

    @Id
    private UUID id;

    @Column(name = "institution_id", nullable = false)
    private UUID institutionId;

    @Column(name = "\"rank\"", nullable = false)
    private int rank;

    @Column(name = "label_ar", nullable = false)
    private String labelAr;

    @Column(name = "counts_as_memorized", nullable = false)
    private boolean countsAsMemorized;

    @Column(name = "flags_revision", nullable = false)
    private boolean flagsRevision;

    @Column(nullable = false)
    private String color;

    @Column(nullable = false)
    private boolean archived;

    protected RatingLevel() {}

    public RatingLevel(UUID institutionId, int rank, String labelAr, boolean countsAsMemorized, boolean flagsRevision,
                       String color) {
        this.id = UuidV7.next();
        this.institutionId = institutionId;
        change(rank, labelAr, countsAsMemorized, flagsRevision, color);
    }

    public void change(int newRank, String newLabelAr, boolean newCountsAsMemorized, boolean newFlagsRevision,
                       String newColor) {
        this.rank = newRank;
        this.labelAr = newLabelAr;
        this.countsAsMemorized = newCountsAsMemorized;
        this.flagsRevision = newFlagsRevision;
        this.color = newColor;
    }

    public void archive() {
        this.archived = true;
    }

    public UUID getId() { return id; }
    public UUID getInstitutionId() { return institutionId; }
    public int getRank() { return rank; }
    public String getLabelAr() { return labelAr; }
    public String label(AppLanguage language) { return DefaultRatingScale.displayLabel(labelAr, language); }
    public boolean isCountsAsMemorized() { return countsAsMemorized; }
    public boolean isFlagsRevision() { return flagsRevision; }
    public String getColor() { return color; }
    public boolean isArchived() { return archived; }
}
