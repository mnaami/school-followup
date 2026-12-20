package org.schoolfollowup.home.api;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.progress.domain.FollowUpReason;

public final class HomeDtos {

    private HomeDtos() {}

    /** {@code teacher} is present iff the caller is a TEACHER there, {@code admin} iff an ADMIN. */
    public record HomeResponse(UUID institutionId, String institutionName, LocalDate today,
                               @Nullable TeacherHome teacher, @Nullable AdminHome admin, int unreadNotifications) {}

    /** Rates are 0..1 fractions at 4 dp, null without any present or absent row; new hizb at 1 dp. */
    public record TeacherHome(int classCount, int recordedTodayCount, @Nullable BigDecimal attendanceRate7d,
                              @Nullable BigDecimal attendanceRatePrevious7d, BigDecimal newHizbThisMonth,
                              int followUpCount, List<HomeClassDto> classes, List<FollowUpDto> followUp) {}

    public record HomeClassDto(UUID classId, String name, int studentCount, boolean recordedToday,
                               @Nullable LocalDate lastSessionDate) {}

    public record FollowUpDto(UUID studentId, String firstName, String lastName, UUID classId, String className,
                              FollowUpReason reason) {}

    public record AdminHome(int studentCount, int classCount, int sessionsLast7Days,
                            @Nullable BigDecimal attendanceRate7d, List<StaleClassDto> staleClasses,
                            int pendingInvitations) {}

    public record StaleClassDto(UUID classId, String name, @Nullable LocalDate lastSessionDate) {}
}
