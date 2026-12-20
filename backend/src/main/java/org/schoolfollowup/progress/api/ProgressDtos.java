package org.schoolfollowup.progress.api;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.progress.domain.EntryKind;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.roster.domain.Direction;
import org.schoolfollowup.roster.domain.TrackingUnit;
import org.schoolfollowup.sessions.domain.Attendance;

public final class ProgressDtos {

    private ProgressDtos() {}

    public record RangeDto(int fromIdx, int toIdx) {}

    public record LabeledRange(int fromIdx, int toIdx, String label) {}

    public record RevisionDto(int fromIdx, int toIdx, String label, LocalDate since, boolean weak) {}

    public record HizbDto(int number, double memorizedFraction, boolean needsRevision) {}

    public record ProgressResponse(UUID studentId, Riwaya riwaya, Direction direction, TrackingUnit trackingUnit,
                                   BigDecimal percent, @Nullable BigDecimal targetPercent,
                                   @Nullable LabeledRange reached, @Nullable LabeledRange nextNew,
                                   List<RevisionDto> needsRevision, List<HizbDto> hizbs,
                                   List<RangeDto> memorized) {}

    public record EntryDto(UUID id, EntryKind kind, int fromIdx, int toIdx, String label, LocalDate date,
                           @Nullable UUID ratingLevelId, @Nullable String ratingLabel,
                           @Nullable String mistakesNote, @Nullable String privateNote, @Nullable UUID sessionId) {}

    public record AttendanceDto(UUID sessionId, LocalDate date, UUID classId, UUID subjectId, Attendance attendance,
                                @Nullable String teacherNote, @Nullable String privateNote) {}

    public record HistoryResponse(List<EntryDto> entries, List<AttendanceDto> attendance) {}

    /**
     * 4 dp HALF_UP, after snapping float noise (9/480 is 0.018749999… in binary) so exact fractions round as written.
     * The one rounding helper for the student and class progress DTOs and the home rates.
     */
    public static BigDecimal round(double v) {
        return BigDecimal.valueOf(Math.round(v * 1e9) / 1e9).setScale(4, RoundingMode.HALF_UP);
    }
}
