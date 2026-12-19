package org.schoolfollowup.roster.infra;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.roster.domain.ClassGroup;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ClassGroupRepository extends JpaRepository<ClassGroup, UUID> {

    interface OpenCount {
        UUID getClassId();
        long getTotal();
    }

    Optional<ClassGroup> findByIdAndInstitutionId(UUID id, UUID institutionId);

    List<ClassGroup> findByInstitutionIdAndArchivedOrderByNameAsc(UUID institutionId, boolean archived);

    @Query("select count(c) > 0 from ClassGroup c where c.institutionId = :iid and c.archived = false"
        + " and lower(c.name) = :lowerName and (:excludeId is null or c.id <> :excludeId)")
    boolean activeNameTaken(@Param("iid") UUID institutionId, @Param("lowerName") String lowerName,
                            @Param("excludeId") UUID excludeId);

    @Query(value = "select class_id as classId, count(*) as total from enrollment"
        + " where end_date is null and class_id in (:ids) group by class_id", nativeQuery = true)
    List<OpenCount> openEnrollmentCounts(@Param("ids") Collection<UUID> classIds);

    @Query(value = "select count(*) from enrollment where end_date is null and class_id = :id", nativeQuery = true)
    long openEnrollmentCount(@Param("id") UUID classId);
}
