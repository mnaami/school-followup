package org.schoolfollowup.sessions.infra;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.sessions.domain.RatingLevel;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface RatingLevelRepository extends JpaRepository<RatingLevel, UUID> {

    Optional<RatingLevel> findByIdAndInstitutionId(UUID id, UUID institutionId);

    @Query("select l from RatingLevel l where l.institutionId = :iid and l.archived = :archived"
        + " order by l.rank desc, l.id")
    List<RatingLevel> findByArchived(@Param("iid") UUID institutionId, @Param("archived") boolean archived);

    @Query("select count(l) > 0 from RatingLevel l where l.institutionId = :iid and l.archived = false"
        + " and l.rank = :rank and (:excludeId is null or l.id <> :excludeId)")
    boolean activeRankTaken(@Param("iid") UUID institutionId, @Param("rank") int rank,
                            @Param("excludeId") UUID excludeId);

    /** Archived levels included: old entries may still use them. */
    List<RatingLevel> findByInstitutionIdAndIdIn(UUID institutionId, Collection<UUID> ids);
}
