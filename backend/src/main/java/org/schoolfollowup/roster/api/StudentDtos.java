package org.schoolfollowup.roster.api;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import org.schoolfollowup.roster.domain.Enrollment;
import org.schoolfollowup.roster.domain.StudentService.Draft;
import org.schoolfollowup.roster.domain.StudentService.StudentView;

public final class StudentDtos {

    private StudentDtos() {}

    /** Create body; {@code classId} is only read on create. */
    public record StudentRequest(String firstName, String lastName, String gender, String birthDate, String riwaya,
                                 String direction, String trackingUnit, Integer targetFromIdx, Integer targetToIdx,
                                 String classId) {
        Draft draft() {
            return new Draft(firstName, lastName, gender, birthDate, riwaya, direction, trackingUnit, targetFromIdx,
                targetToIdx);
        }
    }

    public record MoveRequest(String classId, String date) {}

    public record StudentResponse(UUID id, String firstName, String lastName, String gender, LocalDate birthDate,
                                  String riwaya, String effectiveRiwaya, String direction, String trackingUnit,
                                  Integer targetFromIdx, Integer targetToIdx, boolean active, UUID classId,
                                  Instant createdAt) {
        static StudentResponse from(StudentView v) {
            var s = v.student();
            return new StudentResponse(s.getId(), s.getFirstName(), s.getLastName(), s.getGender().name(),
                s.getBirthDate(), s.getRiwaya(), v.effectiveRiwaya().name(), s.getDirection().name(),
                s.getTrackingUnit().name(), s.getTargetFromIdx(), s.getTargetToIdx(), s.isActive(), v.classId(),
                s.getCreatedAt());
        }
    }

    public record EnrollmentResponse(UUID id, UUID classId, LocalDate startDate, LocalDate endDate) {
        static EnrollmentResponse from(Enrollment e) {
            return new EnrollmentResponse(e.getId(), e.getClassId(), e.getStartDate(), e.getEndDate());
        }
    }
}
