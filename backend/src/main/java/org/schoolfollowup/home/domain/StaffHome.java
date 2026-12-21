package org.schoolfollowup.home.domain;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.progress.domain.AttendanceTally;
import org.schoolfollowup.progress.domain.FollowUpReason;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.schedule.domain.Occurrence;
import org.schoolfollowup.tenancy.domain.Institution;

/** The home summary of a staff member in one institution: a part per role they hold there. */
public record StaffHome(Institution institution, LocalDate today, @Nullable TeacherPart teacher,
                        @Nullable AdminPart admin, long unreadNotifications) {

    /**
     * {@code today} is every occurrence today in time order, {@code next} the first one from today on; {@code
     * scheduled} says the class has any slot at all.
     */
    public record ClassLine(UUID classId, String name, long studentCount, boolean recordedToday,
                            @Nullable LocalDate lastSessionDate, List<Occurrence> today, @Nullable Occurrence next,
                            boolean scheduled) {}

    public record FollowUpLine(Student student, UUID classId, String className, FollowUpReason reason) {}

    /** {@code newHizbThisMonth} is unrounded. */
    public record TeacherPart(List<ClassLine> classes, AttendanceTally week, AttendanceTally previousWeek,
                              double newHizbThisMonth, List<FollowUpLine> followUp) {

        public long recordedTodayCount() {
            return classes.stream().filter(ClassLine::recordedToday).count();
        }

        /** Classes on today, without any schedule, or recorded today anyway. */
        public int expectedTodayCount() {
            return Math.toIntExact(classes.stream()
                .filter(c -> !c.today().isEmpty() || !c.scheduled() || c.recordedToday()).count());
        }
    }

    public record StaleClass(UUID classId, String name, @Nullable LocalDate lastSessionDate) {}

    public record AdminPart(long studentCount, int classCount, long sessionsLast7Days, AttendanceTally week,
                            List<StaleClass> staleClasses, int pendingInvitations) {}
}
