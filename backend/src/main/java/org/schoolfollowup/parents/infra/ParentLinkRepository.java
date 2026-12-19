package org.schoolfollowup.parents.infra;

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

    /** Returns 1 if the link existed. */
    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from ParentLink l where l.parentUserId = :uid and l.studentId = :sid")
    int unlink(@Param("uid") UUID parentUserId, @Param("sid") UUID studentId);
}
