package org.schoolfollowup.sessions.api;

import java.util.UUID;
import org.schoolfollowup.common.i18n.RequestLanguage;
import org.schoolfollowup.sessions.domain.RatingLevel;
import org.schoolfollowup.sessions.domain.Subject;
import org.schoolfollowup.sessions.domain.SubjectKind;
import io.swagger.v3.oas.annotations.media.Schema;

public final class SessionsDtos {

    private SessionsDtos() {}

    public record SubjectCreateRequest(String nameAr, @Schema(allowableValues = {"QURAN", "GENERAL"}) String kind) {}

    public record SubjectUpdateRequest(String nameAr) {}

    /** {@code name} is the one to show, in the request's language; {@code nameAr} is the stored one. */
    public record SubjectResponse(UUID id, String code, String nameAr, String name, SubjectKind kind, boolean builtIn,
                                  boolean archived) {
        static SubjectResponse from(Subject s) {
            return new SubjectResponse(s.getId(), s.getCode(), s.getNameAr(), s.name(RequestLanguage.current()),
                s.getKind(), s.isBuiltIn(), s.isArchived());
        }
    }

    public record RatingLevelRequest(Integer rank, String labelAr, Boolean countsAsMemorized, Boolean flagsRevision,
                                     String color) {}

    /** {@code label} is the one to show, in the request's language; {@code labelAr} is the stored one. */
    public record RatingLevelResponse(UUID id, int rank, String labelAr, String label, boolean countsAsMemorized,
                                      boolean flagsRevision, String color, boolean archived) {
        static RatingLevelResponse from(RatingLevel l) {
            return new RatingLevelResponse(l.getId(), l.getRank(), l.getLabelAr(), l.label(RequestLanguage.current()),
                l.isCountsAsMemorized(),
                l.isFlagsRevision(), l.getColor(), l.isArchived());
        }
    }
}
