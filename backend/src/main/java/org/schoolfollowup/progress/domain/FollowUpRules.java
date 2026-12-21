package org.schoolfollowup.progress.domain;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.sessions.domain.Attendance;

/** Pure follow-up rule: the first matching reason wins. */
public final class FollowUpRules {

    public static final int NO_NEW_DAYS = 14;

    private FollowUpRules() {
    }

    /**
     * @param lastTwoNewestFirst the student's own last (at most 2) attendance rows in the class, any status
     * @param attendedDates dates of PRESENT or LATE rows in the class
     * @param lastNewEntryDate the newest NEW entry of any rating
     * @param enrolledOn start date of the open enrolment in the class
     */
    public record Input(List<Attendance> lastTwoNewestFirst, List<LocalDate> attendedDates,
                        @Nullable LocalDate lastNewEntryDate, LocalDate enrolledOn, boolean weakRevision) {
    }

    /** First day of the 14-day window that includes {@code today}. */
    public static LocalDate windowStart(LocalDate today) {
        return today.minusDays(NO_NEW_DAYS - 1);
    }

    public static Optional<FollowUpReason> evaluate(Input in, LocalDate today) {
        List<Attendance> last = in.lastTwoNewestFirst();
        if (last.size() == 2 && last.stream().allMatch(a -> a == Attendance.ABSENT)) {
            return Optional.of(FollowUpReason.ABSENT_TWICE);
        }
        if (in.weakRevision()) {
            return Optional.of(FollowUpReason.WEAK_REVISION);
        }
        LocalDate start = windowStart(today);
        boolean enrolledLongEnough = !in.enrolledOn().isAfter(today.minusDays(NO_NEW_DAYS));
        boolean attendedInWindow = in.attendedDates().stream().anyMatch(d -> !d.isBefore(start));
        LocalDate lastNew = in.lastNewEntryDate();
        boolean noRecentNew = lastNew == null || lastNew.isBefore(start);
        if (enrolledLongEnough && attendedInWindow && noRecentNew) {
            return Optional.of(FollowUpReason.NO_NEW_MEMORIZATION);
        }
        return Optional.empty();
    }
}
