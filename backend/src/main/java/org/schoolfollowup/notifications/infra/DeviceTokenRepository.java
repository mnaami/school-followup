package org.schoolfollowup.notifications.infra;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.notifications.domain.DevicePlatform;
import org.schoolfollowup.notifications.domain.DeviceToken;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;

public interface DeviceTokenRepository extends JpaRepository<DeviceToken, UUID> {

    /** Inserts the token, or moves an existing one to this user and platform and bumps {@code last_seen_at}. */
    @Modifying
    @Query(value = "insert into device_token (id, user_id, platform, token, last_seen_at)"
        + " values (:id, :uid, :platform, :token, :now)"
        + " on conflict (token) do update set user_id = excluded.user_id, platform = excluded.platform,"
        + " last_seen_at = excluded.last_seen_at", nativeQuery = true)
    void upsert(@Param("id") UUID id, @Param("uid") UUID userId, @Param("platform") String platform,
                @Param("token") String token, @Param("now") Instant now);

    @Modifying
    @Query("delete from DeviceToken t where t.token = :token and t.userId = :uid")
    int deleteOwn(@Param("uid") UUID userId, @Param("token") String token);

    List<DeviceToken> findByUserIdIn(Collection<UUID> userIds);

    List<DeviceToken> findByUserIdAndPlatformIn(UUID userId, Collection<DevicePlatform> platforms);

    List<DeviceToken> findByUserIdInAndPlatformIn(Collection<UUID> userIds, Collection<DevicePlatform> platforms);

    /** Own transaction: called from push threads, outside any request. */
    @Transactional
    @Modifying
    @Query("delete from DeviceToken t where t.token = :token")
    int deleteByToken(@Param("token") String token);
}
