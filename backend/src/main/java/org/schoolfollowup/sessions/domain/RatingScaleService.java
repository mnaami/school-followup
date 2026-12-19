package org.schoolfollowup.sessions.domain;

import java.util.List;
import java.util.UUID;
import java.util.regex.Pattern;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.ConflictException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.sessions.infra.RatingLevelRepository;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class RatingScaleService {

    static final int MAX_LABEL = 100;
    private static final Pattern COLOR = Pattern.compile("^#[0-9A-Fa-f]{6}$");
    private static final String DUPLICATE_RANK = "Another active level already has this rank";
    static final String LEVEL_IN_USE = "This level is used by recorded entries: archive it and create a new one";

    /** Raw, unvalidated level input. */
    public record Draft(Integer rank, String labelAr, Boolean countsAsMemorized, Boolean flagsRevision, String color) {}

    private final RatingLevelRepository levels;

    public RatingScaleService(RatingLevelRepository levels) {
        this.levels = levels;
    }

    @Transactional(readOnly = true)
    public List<RatingLevel> list(UUID iid, boolean archived) {
        return levels.findByArchived(iid, archived);
    }

    /** The institution's level, archived or not (an old entry may still use it); 404 if foreign or unknown. */
    @Transactional(readOnly = true)
    public RatingLevel requireLevel(UUID iid, UUID levelId) {
        return levels.findByIdAndInstitutionId(levelId, iid).orElseThrow(() -> new NotFoundException("Rating level not found"));
    }

    @Transactional
    public RatingLevel create(UUID iid, Draft draft) {
        Draft d = validate(draft);
        if (levels.activeRankTaken(iid, d.rank(), null)) {
            throw new ConflictException(DUPLICATE_RANK);
        }
        return saveChecked(new RatingLevel(iid, d.rank(), d.labelAr(), d.countsAsMemorized(), d.flagsRevision(), d.color()));
    }

    /**
     * Rank, label and colour are always editable. What a level means ({@code countsAsMemorized},
     * {@code flagsRevision}) is frozen once an entry uses it: the stored segments were derived with that meaning.
     */
    @Transactional
    public RatingLevel update(UUID iid, UUID levelId, Draft draft) {
        levels.lockForUpdate(levelId, iid).orElseThrow(() -> new NotFoundException("Rating level not found"));
        RatingLevel level = requireLevel(iid, levelId);
        Draft d = validate(draft);
        boolean meaningChanges = level.isCountsAsMemorized() != d.countsAsMemorized()
            || level.isFlagsRevision() != d.flagsRevision();
        if (meaningChanges && levels.isUsedByEntries(levelId)) {
            throw new BadRequestException(LEVEL_IN_USE);
        }
        if (!level.isArchived() && levels.activeRankTaken(iid, d.rank(), levelId)) {
            throw new ConflictException(DUPLICATE_RANK);
        }
        level.change(d.rank(), d.labelAr(), d.countsAsMemorized(), d.flagsRevision(), d.color());
        return saveChecked(level);
    }

    @Transactional
    public void archive(UUID iid, UUID levelId) {
        RatingLevel level = requireLevel(iid, levelId);
        if (level.isArchived()) {
            return;
        }
        // lock first so two concurrent archives cannot both see "another level is still active"
        if (levels.lockActiveIds(iid).stream().allMatch(levelId::equals)) {
            throw new BadRequestException("At least one rating level must stay active");
        }
        level.archive();
    }

    private RatingLevel saveChecked(RatingLevel level) {
        try {
            return levels.saveAndFlush(level);
        } catch (DataIntegrityViolationException e) {
            throw new ConflictException(DUPLICATE_RANK);
        }
    }

    private static Draft validate(Draft d) {
        if (d.rank() == null || d.rank() < 1 || d.rank() > 10) {
            throw new BadRequestException("rank must be between 1 and 10");
        }
        String label = d.labelAr() == null ? "" : d.labelAr().trim();
        if (label.isEmpty() || label.length() > MAX_LABEL) {
            throw new BadRequestException("labelAr must be 1 to " + MAX_LABEL + " characters");
        }
        if (d.countsAsMemorized() == null || d.flagsRevision() == null) {
            throw new BadRequestException("countsAsMemorized and flagsRevision are required");
        }
        if (d.color() == null || !COLOR.matcher(d.color()).matches()) {
            throw new BadRequestException("color must look like #RRGGBB");
        }
        return new Draft(d.rank(), label, d.countsAsMemorized(), d.flagsRevision(), d.color());
    }
}
