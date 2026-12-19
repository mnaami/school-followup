package org.schoolfollowup.notifications.infra;

import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.notifications.domain.Notification;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface NotificationRepository extends JpaRepository<Notification, UUID> {

    /** Returns 1 when inserted, 0 when the (user, session, student) row already exists. */
    @Modifying
    @Query(value = "insert into notification (id, user_id, type, student_id, session_id, institution_id, title_ar,"
        + " body_ar, created_at) values (:id, :uid, :type, :sid, :sessionId, :iid, :title, :body, :createdAt)"
        + " on conflict (user_id, session_id, student_id) do nothing", nativeQuery = true)
    int insertIfAbsent(@Param("id") UUID id, @Param("uid") UUID userId, @Param("type") String type,
                       @Param("sid") UUID studentId, @Param("sessionId") UUID sessionId,
                       @Param("iid") UUID institutionId, @Param("title") String title, @Param("body") String body,
                       @Param("createdAt") Instant createdAt);

    @Query("select n from Notification n where n.userId = :uid order by n.createdAt desc, n.id desc")
    List<Notification> newest(@Param("uid") UUID userId, Pageable page);

    @Query("select n from Notification n where n.userId = :uid and n.createdAt < :before"
        + " order by n.createdAt desc, n.id desc")
    List<Notification> newestBefore(@Param("uid") UUID userId, @Param("before") Instant before, Pageable page);

    long countByUserIdAndReadAtIsNull(UUID userId);

    boolean existsByIdAndUserId(UUID id, UUID userId);

    @Modifying
    @Query("update Notification n set n.readAt = :now where n.id = :id and n.userId = :uid and n.readAt is null")
    int markRead(@Param("id") UUID id, @Param("uid") UUID userId, @Param("now") Instant now);

    @Modifying
    @Query("update Notification n set n.readAt = :now where n.userId = :uid and n.readAt is null")
    int markAllRead(@Param("uid") UUID userId, @Param("now") Instant now);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from Notification n where n.userId = :uid and n.studentId = :sid")
    int deleteByUserAndStudent(@Param("uid") UUID userId, @Param("sid") UUID studentId);
}
