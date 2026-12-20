package org.schoolfollowup.notifications.domain;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Executor;
import java.util.stream.Collectors;
import org.schoolfollowup.notifications.infra.DeviceTokenRepository;
import org.schoolfollowup.notifications.infra.NotificationRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.event.EventListener;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Component;

/**
 * Turns freshly committed notifications into pushes. {@link NotificationCreated} is published outside any
 * transaction, so this is a plain event listener (a transactional one would never fire); a bounded executor keeps it off
 * the thread that saved the session (own bounded executor; a full queue drops and logs the ids). A failure here is logged (ids only) and never reaches anyone.
 */
@Component
public class PushDispatcher {

    private static final Logger log = LoggerFactory.getLogger(PushDispatcher.class);

    static final List<DevicePlatform> PUSH_PLATFORMS = List.of(DevicePlatform.ANDROID, DevicePlatform.WEB);

    private final NotificationRepository notifications;
    private final DeviceTokenRepository tokens;
    private final PushSender sender;
    private final Executor executor;

    public PushDispatcher(NotificationRepository notifications, DeviceTokenRepository tokens, PushSender sender,
                          @Qualifier("pushExecutor") Executor executor) {
        this.notifications = notifications;
        this.tokens = tokens;
        this.sender = sender;
        this.executor = executor;
    }

    @EventListener
    public void on(NotificationCreated event) {
        try {
            executor.execute(() -> dispatch(event));
        } catch (RuntimeException e) {
            log.warn("Push queue full: pushes for notifications {} dropped ({})", event.notificationIds(),
                e.getClass().getSimpleName());
        }
    }

    void dispatch(NotificationCreated event) {
        List<Notification> loaded;
        Set<UUID> usersWithDevices;
        try {
            loaded = notifications.findAllById(event.notificationIds());
            usersWithDevices = tokens.findByUserIdInAndPlatformIn(
                    loaded.stream().map(Notification::getUserId).collect(Collectors.toSet()), PUSH_PLATFORMS).stream()
                .map(DeviceToken::getUserId).collect(Collectors.toSet());
        } catch (RuntimeException e) {
            log.warn("Loading {} notifications for push failed ({})", event.notificationIds().size(),
                e.getClass().getSimpleName());
            return;
        }
        for (Notification n : loaded) {
            if (!usersWithDevices.contains(n.getUserId())) {
                continue;
            }
            try {
                sender.send(new PushMessage(n.getUserId(), n.getTitleAr(), n.getBodyAr(),
                    Map.of("notificationId", n.getId().toString(), "studentId", n.getStudentId().toString())));
            } catch (RuntimeException e) {
                log.warn("Push for notification {} failed ({})", n.getId(), e.getClass().getSimpleName());
            }
        }
    }
}
