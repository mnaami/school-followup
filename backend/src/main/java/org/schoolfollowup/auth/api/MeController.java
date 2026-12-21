package org.schoolfollowup.auth.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.schoolfollowup.auth.domain.ChildrenCounter;
import org.schoolfollowup.auth.domain.MembershipCounter;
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
    private final ChildrenCounter children;
    private final MembershipCounter memberships;

    public MeController(CurrentUser currentUser, AppUserRepository users, ChildrenCounter children,
                        MembershipCounter memberships) {
        this.currentUser = currentUser;
        this.users = users;
        this.children = children;
        this.memberships = memberships;
    }

    @Operation(operationId = "getMe")
    @GetMapping
    public MeDto me() {
        return users.findById(currentUser.id()).map(u -> MeDto.from(u, children.countChildren(u.getId()),
            memberships.activeMemberships(u.getId())))
            .orElseThrow(() -> new UnauthorizedException("Authentication required"));
    }
}
