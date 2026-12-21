package org.schoolfollowup.notifications.api;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.notifications.domain.DevicePlatform;
import org.schoolfollowup.notifications.domain.Notification;
import org.schoolfollowup.notifications.domain.NotificationService;
import org.schoolfollowup.notifications.domain.NotificationType;

public final class NotificationDtos {

    private NotificationDtos() {}

    public record NotificationDto(UUID id, NotificationType type, UUID studentId, UUID sessionId, String title,
                                  String body, @Nullable Instant readAt, Instant createdAt) {
        public static NotificationDto from(Notification n) {
            return new NotificationDto(n.getId(), n.getType(), n.getStudentId(), n.getSessionId(), n.getTitleAr(),
                n.getBodyAr(), n.getReadAt(), n.getCreatedAt());
        }
    }

    /** One page, newest first; {@code unreadCount} counts the whole inbox, not the page. */
    public record NotificationsPage(List<NotificationDto> items, int unreadCount) {
        static NotificationsPage from(NotificationService.Page page) {
            return new NotificationsPage(page.items().stream().map(NotificationDto::from).toList(),
                Math.toIntExact(page.unreadCount()));
        }
    }

    public record DeviceTokenRequest(@NotNull DevicePlatform platform, @NotBlank @Size(max = 2048) String token) {}

    public record DeviceTokenRemoveRequest(@NotBlank @Size(max = 2048) String token) {}
}
