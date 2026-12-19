package org.schoolfollowup.sessions.infra;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.sessions.domain.Subject;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface SubjectRepository extends JpaRepository<Subject, UUID> {

    /** Built-ins (in code order of creation) first, then the institution's non-archived subjects. */
    @Query("select s from Subject s where s.archived = false and (s.institutionId is null or s.institutionId = :iid)"
        + " order by case when s.institutionId is null then 0 else 1 end, s.id")
    List<Subject> findVisible(@Param("iid") UUID institutionId);

    @Query("select s from Subject s where s.id = :id and (s.institutionId is null or s.institutionId = :iid)")
    Optional<Subject> findVisibleById(@Param("id") UUID id, @Param("iid") UUID institutionId);

    long countByInstitutionId(UUID institutionId);
}
