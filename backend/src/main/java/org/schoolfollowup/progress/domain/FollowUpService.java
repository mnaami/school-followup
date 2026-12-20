package org.schoolfollowup.progress.domain;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.schoolfollowup.roster.domain.Enrollment;
import org.schoolfollowup.roster.infra.EnrollmentRepository;
import org.schoolfollowup.sessions.domain.Attendance;
import org.schoolfollowup.sessions.infra.QuranEntryRepository;
import org.schoolfollowup.sessions.infra.QuranEntryRepository.StudentDate;
import org.schoolfollowup.sessions.infra.SessionStudentRepository;
import org.schoolfollowup.sessions.infra.SessionStudentRepository.LastAttendance;
import org.schoolfollowup.sessions.infra.SessionStudentRepository.StudentClassDate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Loads the inputs of {@link FollowUpRules} for many students at once: four queries whatever the student count.
 * Attendance is judged in the student's current class only, so a moved student starts afresh.
 */
@Service
public class FollowUpService {

    private final SessionStudentRepository sessionStudents;
    private final QuranEntryRepository entries;
    private final EnrollmentRepository enrollments;

    public FollowUpService(SessionStudentRepository sessionStudents, QuranEntryRepository entries,
                           EnrollmentRepository enrollments) {
        this.sessionStudents = sessionStudents;
        this.entries = entries;
        this.enrollments = enrollments;
    }

    /**
     * @param classOfStudent each student's current class
     * @param progressOf each student's progress (for the weak-revision rule); a missing entry means none
     * @return the flagged students only
     */
    @Transactional(readOnly = true)
    public Map<UUID, FollowUpReason> evaluate(UUID iid, LocalDate today, Map<UUID, UUID> classOfStudent,
                                              Map<UUID, Progress> progressOf) {
        Map<UUID, FollowUpReason> result = new HashMap<>();
        if (classOfStudent.isEmpty()) {
            return result;
        }
        Set<UUID> ids = classOfStudent.keySet();
        Set<UUID> classIds = new HashSet<>(classOfStudent.values());

        Map<UUID, List<LastAttendance>> last = new HashMap<>();
        for (LastAttendance a : sessionStudents.lastTwoPerStudent(iid, classIds)) {
            if (a.getClassId().equals(classOfStudent.get(a.getStudentId()))) {
                last.computeIfAbsent(a.getStudentId(), k -> new ArrayList<>()).add(a);
            }
        }
        Map<UUID, List<LocalDate>> attended = new HashMap<>();
        for (StudentClassDate d : sessionStudents.attendedBetween(iid, classIds, FollowUpRules.windowStart(today),
            today)) {
            if (d.getClassId().equals(classOfStudent.get(d.getStudentId()))) {
                attended.computeIfAbsent(d.getStudentId(), k -> new ArrayList<>()).add(d.getDate());
            }
        }
        Map<UUID, LocalDate> lastNew = new HashMap<>();
        for (StudentDate d : entries.lastNewDates(ids)) {
            lastNew.put(d.getStudentId(), d.getDate());
        }
        Map<UUID, LocalDate> enrolledOn = new HashMap<>();
        for (Enrollment e : enrollments.findByStudentIdInAndEndDateIsNull(ids)) {
            if (e.getClassId().equals(classOfStudent.get(e.getStudentId()))) {
                enrolledOn.put(e.getStudentId(), e.getStartDate());
            }
        }

        for (UUID id : ids) {
            List<Attendance> lastTwo = last.getOrDefault(id, List.of()).stream()
                .sorted(Comparator.comparingLong(LastAttendance::getRn))
                .map(a -> Attendance.valueOf(a.getAttendance()))
                .toList();
            Progress p = progressOf.get(id);
            boolean weak = p != null && p.needsRevision().stream().anyMatch(RevisionItem::weak);
            // Without an open enrolment in the class (a move dated later), treat the student as enrolled today.
            var in = new FollowUpRules.Input(lastTwo, attended.getOrDefault(id, List.of()), lastNew.get(id),
                enrolledOn.getOrDefault(id, today), weak);
            FollowUpRules.evaluate(in, today).ifPresent(r -> result.put(id, r));
        }
        return result;
    }
}
