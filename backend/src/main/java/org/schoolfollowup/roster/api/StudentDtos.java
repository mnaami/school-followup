package org.schoolfollowup.roster.api;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import org.schoolfollowup.roster.domain.Enrollment;
import org.schoolfollowup.roster.domain.StudentService.Draft;
import org.schoolfollowup.roster.domain.StudentService.StudentView;
import org.jspecify.annotations.Nullable;
import io.swagger.v3.oas.annotations.media.Schema;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.roster.domain.Direction;
import org.schoolfollowup.roster.domain.Gender;
import org.schoolfollowup.roster.domain.TrackingUnit;

public final class StudentDtos {

    private StudentDtos() {}

    /** Create body; {@code classId} is only read on create. */
    public record StudentRequest(String firstName, String lastName,
                                 @Schema(allowableValues = {"MALE", "FEMALE"}) String gender,
                                 @Nullable String birthDate,
                                 @Nullable @Schema(allowableValues = {"WARSH", "HAFS"}) String riwaya,
                                 @Nullable @Schema(allowableValues = {"BACKWARD", "FORWARD"}) String direction,
                                 @Nullable @Schema(allowableValues = {"SURAH", "JUZ", "HIZB", "SMALL", "CUSTOM"})
                                 String trackingUnit,
                                 @Nullable Integer targetFromIdx, @Nullable Integer targetToIdx,
                                 @Nullable String classId) {
        Draft draft() {
            return new Draft(firstName, lastName, gender, birthDate, riwaya, direction, trackingUnit, targetFromIdx,
                targetToIdx);
        }
    }

    public record MoveRequest(String classId, @Nullable String date) {}

    public record StudentResponse(UUID id, String firstName, String lastName, Gender gender,
                                  @Nullable LocalDate birthDate,
                                  @Nullable @Schema(allowableValues = {"WARSH", "HAFS"}) String riwaya,
                                  Riwaya effectiveRiwaya, Direction direction, TrackingUnit trackingUnit,
                                  @Nullable Integer targetFromIdx, @Nullable Integer targetToIdx, boolean active,
                                  @Nullable UUID classId, Instant createdAt) {
        static StudentResponse from(StudentView v) {
            var s = v.student();
            return new StudentResponse(s.getId(), s.getFirstName(), s.getLastName(), s.getGender(),
                s.getBirthDate(), s.getRiwaya(), v.effectiveRiwaya(), s.getDirection(),
                s.getTrackingUnit(), s.getTargetFromIdx(), s.getTargetToIdx(), s.isActive(), v.classId(),
                s.getCreatedAt());
        }
    }

    public record EnrollmentResponse(UUID id, UUID classId, LocalDate startDate, @Nullable LocalDate endDate) {
        static EnrollmentResponse from(Enrollment e) {
            return new EnrollmentResponse(e.getId(), e.getClassId(), e.getStartDate(), e.getEndDate());
        }
    }
}
