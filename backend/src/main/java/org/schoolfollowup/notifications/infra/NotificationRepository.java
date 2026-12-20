package org.schoolfollowup.notifications.infra;

import java.time.Instant;
import java.util.Collection;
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

    /**
     * Corrects an existing (user, session, student) row in place: type and text follow the session. It stays read when
     * the type is unchanged and becomes unread when it changes (absent became present, say). Returns 0 when there is
     * no such row.
     */
    @Modifying
    @Query(value = "update notification set read_at = case when type = :type then read_at end, type = :type,"
        + " title_ar = :title, body_ar = :body where user_id = :uid and session_id = :sessionId and student_id = :sid",
        nativeQuery = true)
    int correct(@Param("uid") UUID userId, @Param("sessionId") UUID sessionId, @Param("sid") UUID studentId,
                @Param("type") String type, @Param("title") String title, @Param("body") String body);

    boolean existsBySessionId(UUID sessionId);

    /** No clearing: it runs inside the session delete, whose managed entities must stay attached. */
    @Modifying(flushAutomatically = true)
    @Query("delete from Notification n where n.sessionId = :sessionId and n.institutionId = :iid")
    int deleteBySession(@Param("iid") UUID institutionId, @Param("sessionId") UUID sessionId);

    /** The session's notifications about students who are no longer in it. */
    @Modifying(flushAutomatically = true)
    @Query("delete from Notification n where n.sessionId = :sessionId and n.institutionId = :iid"
        + " and n.studentId not in :kept")
    int deleteBySessionExcept(@Param("iid") UUID institutionId, @Param("sessionId") UUID sessionId,
                              @Param("kept") Collection<UUID> keptStudentIds);

    @Query(value = "select 1 from pg_advisory_xact_lock(:key)", nativeQuery = true)
    int lockSession(@Param("key") long key);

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
