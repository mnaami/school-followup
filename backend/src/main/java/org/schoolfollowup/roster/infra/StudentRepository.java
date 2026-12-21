package org.schoolfollowup.roster.infra;

import jakarta.persistence.LockModeType;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.roster.domain.Student;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface StudentRepository extends JpaRepository<Student, UUID> {

    Optional<Student> findByIdAndInstitutionId(UUID id, UUID institutionId);

    /** Row lock serialising enrolment changes of one student. */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select s from Student s where s.id = :id and s.institutionId = :iid")
    Optional<Student> findForUpdate(@Param("id") UUID id, @Param("iid") UUID institutionId);

    List<Student> findByInstitutionIdAndActiveOrderByLastNameAscFirstNameAscIdAsc(UUID institutionId, boolean active);

    long countByInstitutionIdAndActive(UUID institutionId, boolean active);

    @Query("select s from Student s where s.institutionId = :iid and s.active = :active and exists ("
        + "select 1 from Enrollment e where e.studentId = s.id and e.classId = :classId and e.endDate is null)"
        + " order by s.lastName, s.firstName, s.id")
    List<Student> findInClass(@Param("iid") UUID institutionId, @Param("active") boolean active,
                              @Param("classId") UUID classId);

    /** Active students in the class on {@code date}: {@code start <= date < end} (open end allowed). */
    @Query("select s from Student s where s.institutionId = :iid and s.active = true and exists ("
        + "select 1 from Enrollment e where e.studentId = s.id and e.classId = :classId"
        + " and e.startDate <= :date and (e.endDate is null or e.endDate > :date))"
        + " order by s.lastName, s.firstName, s.id")
    List<Student> findEnrolledOn(@Param("iid") UUID institutionId, @Param("classId") UUID classId,
                                 @Param("date") java.time.LocalDate date);

    /** Native on purpose: roster does not depend on the sessions package that owns {@code quran_entry}. */
    @Query(value = "select exists (select 1 from quran_entry where student_id = :id)", nativeQuery = true)
    boolean hasQuranEntries(@Param("id") UUID studentId);

    List<Student> findByInstitutionIdAndIdIn(UUID institutionId, Collection<UUID> ids);

    /** Row locks in ascending id order (the only order anyone locks several students in). */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select s from Student s where s.institutionId = :iid and s.id in :ids order by s.id")
    List<Student> lockAll(@Param("iid") UUID institutionId, @Param("ids") Collection<UUID> ids);
}
