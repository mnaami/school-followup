package org.schoolfollowup.sessions.domain;

import java.util.List;
import java.util.UUID;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.common.i18n.Messages;
import org.schoolfollowup.sessions.infra.RatingLevelRepository;
import org.springframework.stereotype.Component;

/** The five levels every new institution starts with. */
@Component
public class DefaultRatingScale {

    private record Spec(int rank, String key, String labelAr, boolean countsAsMemorized, boolean flagsRevision, String color) {}

    private static final List<Spec> SPECS = List.of(
        new Spec(5, "rating.excellent", "ممتاز", true, false, "#2E7D32"),
        new Spec(4, "rating.good", "جيد", true, false, "#558B2F"),
        new Spec(3, "rating.average", "متوسط", true, false, "#F9A825"),
        new Spec(2, "rating.weak", "ضعيف", true, true, "#EF6C00"),
        new Spec(1, "rating.notMemorized", "لم يحفظ", false, false, "#C62828"));

    private final RatingLevelRepository levels;

    public DefaultRatingScale(RatingLevelRepository levels) {
        this.levels = levels;
    }

    /**
     * The label to show in {@code language}: a level still named as it was created is translated, one the institution
     * renamed is shown as typed.
     */
    public static String displayLabel(String labelAr, AppLanguage language) {
        return SPECS.stream().filter(s -> s.labelAr().equals(labelAr)).findFirst()
            .map(s -> Messages.get(language, s.key())).orElse(labelAr);
    }

    public void createFor(UUID institutionId) {
        levels.saveAll(SPECS.stream()
            .map(s -> new RatingLevel(institutionId, s.rank(), s.labelAr(), s.countsAsMemorized(), s.flagsRevision(),
                s.color()))
            .toList());
    }
}
