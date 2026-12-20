package org.schoolfollowup.notifications.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.schoolfollowup.auth.api.CurrentUser;
import org.schoolfollowup.notifications.api.NotificationDtos.DeviceTokenRemoveRequest;
import org.schoolfollowup.notifications.api.NotificationDtos.DeviceTokenRequest;
import org.schoolfollowup.notifications.domain.NotificationService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** Push tokens of the signed-in user's devices. */
@Tag(name = "notifications")
@RestController
@RequestMapping("/api/v1/me/device-tokens")
public class DeviceTokenController {

    private final NotificationService service;
    private final CurrentUser currentUser;

    public DeviceTokenController(NotificationService service, CurrentUser currentUser) {
        this.service = service;
        this.currentUser = currentUser;
    }

    /** Upsert by token: a token registered by someone else on a shared device moves to the caller. */
    @Operation(operationId = "registerDeviceToken")
    @PutMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void register(@Valid @RequestBody DeviceTokenRequest body) {
        service.registerToken(currentUser.id(), body.platform(), body.token());
    }

    /**
     * Removes the token only if it is the caller's; 204 either way. A POST with the token in the body, not a DELETE
     * with it in the query: URLs end up in access logs.
     */
    @Operation(operationId = "removeDeviceToken")
    @PostMapping("/remove")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void remove(@Valid @RequestBody DeviceTokenRemoveRequest body) {
        service.removeToken(currentUser.id(), body.token());
    }
}
