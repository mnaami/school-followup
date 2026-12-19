package org.schoolfollowup.notifications.domain;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import org.schoolfollowup.notifications.infra.DeviceTokenRepository;
import org.schoolfollowup.notifications.infra.NotificationRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.event.EventListener;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;

/**
 * Turns freshly committed notifications into pushes. {@link NotificationCreated} is published outside any
 * transaction, so this is a plain event listener (a transactional one would never fire); {@code @Async} keeps it off
 * the thread that saved the session. A failure here is logged (ids only) and never reaches anyone.
 */
@Component
public class PushDispatcher {

    private static final Logger log = LoggerFactory.getLogger(PushDispatcher.class);

    static final List<DevicePlatform> PUSH_PLATFORMS = List.of(DevicePlatform.ANDROID, DevicePlatform.WEB);

    private final NotificationRepository notifications;
    private final DeviceTokenRepository tokens;
    private final PushSender sender;

    public PushDispatcher(NotificationRepository notifications, DeviceTokenRepository tokens, PushSender sender) {
        this.notifications = notifications;
        this.tokens = tokens;
        this.sender = sender;
    }

    @EventListener
    @Async("pushExecutor")
    public void on(NotificationCreated event) {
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
