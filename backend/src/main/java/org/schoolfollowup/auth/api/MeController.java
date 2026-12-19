package org.schoolfollowup.auth.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.schoolfollowup.auth.infra.AppUserRepository;
import org.schoolfollowup.common.api.UnauthorizedException;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "auth")
@RestController
@RequestMapping("/api/v1/me")
public class MeController {

    private final CurrentUser currentUser;
    private final AppUserRepository users;

    public MeController(CurrentUser currentUser, AppUserRepository users) {
        this.currentUser = currentUser;
        this.users = users;
    }

    @Operation(operationId = "getMe")
    @GetMapping
    public MeDto me() {
        return users.findById(currentUser.id()).map(MeDto::from)
            .orElseThrow(() -> new UnauthorizedException("Authentication required"));
    }
}
