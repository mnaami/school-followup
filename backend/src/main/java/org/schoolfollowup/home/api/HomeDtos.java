package org.schoolfollowup.home.api;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.notifications.api.NotificationDtos.NotificationDto;
import org.schoolfollowup.progress.domain.FollowUpReason;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.schedule.api.ScheduleDtos.OccurrenceDto;

public final class HomeDtos {

    private HomeDtos() {}

    /** {@code teacher} is present iff the caller is a TEACHER there, {@code admin} iff an ADMIN. */
    public record HomeResponse(UUID institutionId, String institutionName, LocalDate today,
                               @Nullable TeacherHome teacher, @Nullable AdminHome admin, int unreadNotifications) {}

    /** {@code expectedTodayCount}: always filled by the server, nullable only so the contract does not require it (an older client or server may omit it): classes on today, without a schedule, or recorded today. Rates are 0..1 fractions at 4 dp, null without any present or absent row; new hizb at 1 dp. */
    public record TeacherHome(int classCount, int recordedTodayCount, @Nullable Integer expectedTodayCount, @Nullable BigDecimal attendanceRate7d,
                              @Nullable BigDecimal attendanceRatePrevious7d, BigDecimal newHizbThisMonth,
                              int followUpCount, List<HomeClassDto> classes, List<FollowUpDto> followUp) {}

    /** {@code today}: every occurrence today in time order; {@code next}: the first one from today on, if any. */
    public record HomeClassDto(UUID classId, String name, int studentCount, boolean recordedToday,
                               @Nullable LocalDate lastSessionDate, List<OccurrenceDto> today,
                               @Nullable OccurrenceDto next) {}

    public record FollowUpDto(UUID studentId, String firstName, String lastName, UUID classId, String className,
                              FollowUpReason reason) {}

    public record AdminHome(int studentCount, int classCount, int sessionsLast7Days,
                            @Nullable BigDecimal attendanceRate7d, List<StaleClassDto> staleClasses,
                            int pendingInvitations) {}

    public record StaleClassDto(UUID classId, String name, @Nullable LocalDate lastSessionDate) {}

    /** The parent home: children across institutions, and the three newest notifications. */
    public record ParentHomeResponse(List<ChildCardDto> children, List<NotificationDto> latestNotifications,
                                     int unreadNotifications) {}

    /**
     * {@code hizbMemorized} is at 1 dp, {@code percent} and {@code attendanceRate30d} (a 0..1 fraction, null without
     * a countable row) at 4 dp. Never carries a private note.
     */
    public record ChildCardDto(UUID studentId, String firstName, String lastName, UUID institutionId,
                               String institutionName, @Nullable String className, Riwaya riwaya,
                               BigDecimal hizbMemorized, int hizbTotal, BigDecimal percent,
                               @Nullable LocalDate lastSessionDate, @Nullable LastNewDto lastNew,
                               @Nullable BigDecimal attendanceRate30d, @Nullable OccurrenceDto nextClass) {}

    public record LastNewDto(LocalDate date, String label) {}
}
