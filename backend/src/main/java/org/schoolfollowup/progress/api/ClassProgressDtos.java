package org.schoolfollowup.progress.api;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.progress.api.ProgressDtos.LabeledRange;
import org.jspecify.annotations.Nullable;
import io.swagger.v3.oas.annotations.media.Schema;
import org.schoolfollowup.progress.domain.EntryKind;
import org.schoolfollowup.progress.domain.FollowUpReason;

public final class ClassProgressDtos {

    private ClassProgressDtos() {}

    public record TemplateStudent(UUID studentId, String firstName, String lastName,
                                  @Schema(allowableValues = {"WARSH", "HAFS"}) String riwaya,
                                  @Nullable LabeledRange suggestedNew, @Nullable LabeledRange suggestedRevision) {}

    public record TemplateResponse(UUID classId, UUID subjectId, LocalDate date, List<UUID> existingSessionIds,
                                   List<TemplateStudent> students) {}

    public record Reached(String label) {}

    public record LastResultDto(LocalDate date, @Nullable String ratingLabel, EntryKind kind) {}

    public record OverviewEntry(UUID studentId, String firstName, String lastName,
                                @Schema(allowableValues = {"WARSH", "HAFS"}) String riwaya, BigDecimal percent,
                                @Nullable Reached reached, @Nullable LastResultDto lastResult, int attendanceStreak, int absentStreak,
                                int needsRevisionCount, int presentLast30, int absentLast30,
                                @Nullable FollowUpReason followUp) {}
}
