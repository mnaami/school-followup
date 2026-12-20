package org.schoolfollowup.parents.infra;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.parents.domain.ParentLink;
import org.schoolfollowup.parents.domain.ParentLinkId;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ParentLinkRepository extends JpaRepository<ParentLink, ParentLinkId> {

    List<ParentLink> findByStudentIdOrderByCreatedAtAsc(UUID studentId);

    List<ParentLink> findByParentUserIdOrderByCreatedAtAsc(UUID parentUserId);

    boolean existsByParentUserIdAndStudentId(UUID parentUserId, UUID studentId);

    @Query("select l.parentUserId from ParentLink l where l.studentId = :sid order by l.createdAt")
    List<UUID> findParentIds(@Param("sid") UUID studentId);

    List<ParentLink> findByStudentIdInOrderByCreatedAtAsc(Collection<UUID> studentIds);

    /** Links of the parent to active students. */
    @Query("select count(l) from ParentLink l, Student s where s.id = l.studentId and l.parentUserId = :uid"
        + " and s.active = true")
    long countActiveChildren(@Param("uid") UUID parentUserId);

    /**
     * Returns 1 when inserted, 0 when the link already exists (a concurrent insert included: it waits for that
     * transaction and then does nothing instead of failing).
     */
    @Modifying(flushAutomatically = true)
    @Query(value = "insert into parent_student (parent_user_id, student_id, institution_id, relation, created_by,"
        + " created_at) values (:uid, :sid, :iid, :relation, :createdBy, :createdAt)"
        + " on conflict (parent_user_id, student_id) do nothing", nativeQuery = true)
    int insertIfAbsent(@Param("uid") UUID parentUserId, @Param("sid") UUID studentId,
                       @Param("iid") UUID institutionId, @Param("relation") String relation,
                       @Param("createdBy") UUID createdBy, @Param("createdAt") Instant createdAt);

    /** Native, so no managed {@code ParentLink} of this transaction sees it; callers do not load the link first. */
    @Modifying(flushAutomatically = true)
    @Query(value = "update parent_student set relation = :relation where parent_user_id = :uid and student_id = :sid",
        nativeQuery = true)
    int changeRelation(@Param("uid") UUID parentUserId, @Param("sid") UUID studentId,
                       @Param("relation") String relation);

    /** Returns 1 if the link existed. */
    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from ParentLink l where l.parentUserId = :uid and l.studentId = :sid")
    int unlink(@Param("uid") UUID parentUserId, @Param("sid") UUID studentId);
}
