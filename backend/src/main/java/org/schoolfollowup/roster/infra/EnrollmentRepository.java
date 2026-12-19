package org.schoolfollowup.roster.infra;

import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.roster.domain.Enrollment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface EnrollmentRepository extends JpaRepository<Enrollment, UUID> {

    Optional<Enrollment> findByStudentIdAndEndDateIsNull(UUID studentId);

    List<Enrollment> findByStudentIdInAndEndDateIsNull(Collection<UUID> studentIds);

    /** Oldest first. Same-day moves leave a closed row and an open row with equal start dates: closed first. */
    @Query("select e from Enrollment e where e.studentId = :studentId order by e.startDate asc, e.endDate asc nulls last")
    List<Enrollment> history(@Param("studentId") UUID studentId);

    /** Of {@code studentIds}, those in the class on {@code date}: {@code start <= date < end} (open end allowed). */
    @Query("select e.studentId from Enrollment e where e.classId = :classId and e.studentId in :ids"
        + " and e.startDate <= :date and (e.endDate is null or e.endDate > :date)")
    List<UUID> enrolledOn(@Param("classId") UUID classId, @Param("ids") Collection<UUID> studentIds,
                          @Param("date") LocalDate date);
}
