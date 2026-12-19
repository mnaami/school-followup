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

    /**
     * Locks the level row {@code FOR UPDATE}: that conflicts with the {@code FOR KEY SHARE} an entry insert takes on
     * the level it references, so a concurrent session write cannot slip a new entry past the in-use check.
     */
    @Query(value = "select id from rating_scale_level where id = :id and institution_id = :iid for update",
        nativeQuery = true)
    Optional<UUID> lockForUpdate(@Param("id") UUID id, @Param("iid") UUID institutionId);

    /** Locks the institution's active levels {@code FOR UPDATE}, serialising concurrent archives. */
    @Query(value = "select id from rating_scale_level where institution_id = :iid and archived = false for update",
        nativeQuery = true)
    List<UUID> lockActiveIds(@Param("iid") UUID institutionId);

    @Query(value = "select exists (select 1 from quran_entry where rating_level_id = :id)", nativeQuery = true)
    boolean isUsedByEntries(@Param("id") UUID levelId);

    /** Archived levels included: old entries may still use them. */
    List<RatingLevel> findByInstitutionIdAndIdIn(UUID institutionId, Collection<UUID> ids);
}
