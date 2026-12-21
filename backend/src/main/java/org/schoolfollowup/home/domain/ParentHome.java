package org.schoolfollowup.home.domain;

import java.time.LocalDate;
import java.util.List;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.notifications.domain.NotificationService;
import org.schoolfollowup.parents.domain.MyChildrenService.ChildOverview;
import org.schoolfollowup.progress.domain.AttendanceTally;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.schedule.domain.Occurrence;

/** What a parent's home shows: the linked children across institutions and the latest notifications. */
public record ParentHome(List<ChildLine> children, NotificationService.Page notifications) {

    /** The newest NEW entry, already labelled in the student's unit and riwaya. */
    public record LastNew(LocalDate date, String label) {}

    public record ChildLine(ChildOverview overview, Riwaya riwaya, int hizbTotal,
                            @Nullable LocalDate lastSessionDate, @Nullable LastNew lastNew,
                            AttendanceTally attendance30d, @Nullable Occurrence nextClass) {}
}
