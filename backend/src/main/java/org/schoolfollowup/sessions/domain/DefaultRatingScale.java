package org.schoolfollowup.sessions.domain;

import java.util.List;
import java.util.UUID;
import org.schoolfollowup.sessions.infra.RatingLevelRepository;
import org.springframework.stereotype.Component;

/** The five levels every new institution starts with. */
@Component
public class DefaultRatingScale {

    private record Spec(int rank, String labelAr, boolean countsAsMemorized, boolean flagsRevision, String color) {}

    private static final List<Spec> SPECS = List.of(
        new Spec(5, "ممتاز", true, false, "#2E7D32"),
        new Spec(4, "جيد", true, false, "#558B2F"),
        new Spec(3, "متوسط", true, false, "#F9A825"),
        new Spec(2, "ضعيف", true, true, "#EF6C00"),
        new Spec(1, "لم يحفظ", false, false, "#C62828"));

    private final RatingLevelRepository levels;

    public DefaultRatingScale(RatingLevelRepository levels) {
        this.levels = levels;
    }

    public void createFor(UUID institutionId) {
        levels.saveAll(SPECS.stream()
            .map(s -> new RatingLevel(institutionId, s.rank(), s.labelAr(), s.countsAsMemorized(), s.flagsRevision(),
                s.color()))
            .toList());
    }
}
