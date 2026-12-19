package org.schoolfollowup.notifications.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.auth.api.CurrentUser;
import org.schoolfollowup.notifications.api.NotificationDtos.NotificationsPage;
import org.schoolfollowup.notifications.domain.NotificationService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** The signed-in user's own notifications; another user's id is 404. */
@Tag(name = "notifications")
@RestController
@RequestMapping("/api/v1/me/notifications")
public class MyNotificationsController {

    private final NotificationService service;
    private final CurrentUser currentUser;

    public MyNotificationsController(NotificationService service, CurrentUser currentUser) {
        this.service = service;
        this.currentUser = currentUser;
    }

    @Operation(operationId = "listMyNotifications")
    @GetMapping
    public NotificationsPage list(
        @Parameter(description = "Only notifications created strictly before this ISO date-time (a createdAt)")
        @RequestParam(required = false) @Nullable String before,
        @Parameter(description = "1..50, default 30") @RequestParam(required = false) @Nullable Integer limit) {
        return NotificationsPage.from(service.list(currentUser.id(), before, limit));
    }

    @Operation(operationId = "markNotificationRead")
    @PostMapping("/{id}/read")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void markRead(@PathVariable UUID id) {
        service.markRead(currentUser.id(), id);
    }

    @Operation(operationId = "markAllNotificationsRead")
    @PostMapping("/read-all")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void markAllRead() {
        service.markAllRead(currentUser.id());
    }
}
