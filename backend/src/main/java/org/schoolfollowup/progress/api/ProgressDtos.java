package org.schoolfollowup.progress.api;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public final class ProgressDtos {

    private ProgressDtos() {}

    public record RangeDto(int fromIdx, int toIdx) {}

    public record LabeledRange(int fromIdx, int toIdx, String label) {}

    public record RevisionDto(int fromIdx, int toIdx, String label, LocalDate since, boolean weak) {}

    public record HizbDto(int number, double memorizedFraction, boolean needsRevision) {}

    public record ProgressResponse(UUID studentId, String riwaya, String direction, String trackingUnit,
                                   BigDecimal percent, BigDecimal targetPercent, LabeledRange reached,
                                   LabeledRange nextNew, List<RevisionDto> needsRevision, List<HizbDto> hizbs,
                                   List<RangeDto> memorized) {}

    public record EntryDto(UUID id, String kind, int fromIdx, int toIdx, String label, LocalDate date,
                           UUID ratingLevelId, String ratingLabel, String mistakesNote, String privateNote,
                           UUID sessionId) {}

    public record AttendanceDto(UUID sessionId, LocalDate date, UUID classId, UUID subjectId, String attendance,
                                String teacherNote, String privateNote) {}

    public record HistoryResponse(List<EntryDto> entries, List<AttendanceDto> attendance) {}

    static BigDecimal round(double v) {
        return BigDecimal.valueOf(v).setScale(4, RoundingMode.HALF_UP);
    }
}
