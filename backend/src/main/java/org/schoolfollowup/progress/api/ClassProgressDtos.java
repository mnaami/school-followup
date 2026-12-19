package org.schoolfollowup.progress.api;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.progress.api.ProgressDtos.LabeledRange;

public final class ClassProgressDtos {

    private ClassProgressDtos() {}

    public record TemplateStudent(UUID studentId, String firstName, String lastName, String riwaya,
                                  LabeledRange suggestedNew, LabeledRange suggestedRevision) {}

    public record TemplateResponse(UUID classId, UUID subjectId, LocalDate date, List<UUID> existingSessionIds,
                                   List<TemplateStudent> students) {}

    public record Reached(String label) {}

    public record LastResultDto(LocalDate date, String ratingLabel, String kind) {}

    public record OverviewEntry(UUID studentId, String firstName, String lastName, String riwaya, BigDecimal percent,
                                Reached reached, LastResultDto lastResult, int attendanceStreak, int absentStreak,
                                int needsRevisionCount) {}
}
