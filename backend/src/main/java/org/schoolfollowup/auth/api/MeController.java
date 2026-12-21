package org.schoolfollowup.auth.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import org.schoolfollowup.auth.domain.ChildrenCounter;
import org.schoolfollowup.auth.domain.MembershipCounter;
import org.schoolfollowup.auth.infra.AppUserRepository;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.UnauthorizedException;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "auth")
@RestController
@RequestMapping("/api/v1/me")
public class MeController {

    public record LocaleRequest(@Schema(description = "A supported language code: ar, en") @NotBlank String locale) {}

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

    /** The language of the user's emails, notifications and, on their next sign-in, of the app. */
    @Operation(operationId = "setMyLocale")
    @PutMapping("/locale")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void setLocale(@Valid @RequestBody LocaleRequest request) {
        AppLanguage language = AppLanguage.supported(request.locale())
            .orElseThrow(() -> new BadRequestException("Unsupported locale"));
        if (users.changeLocale(currentUser.id(), language.code()) != 1) {
            throw new UnauthorizedException("Authentication required");
        }
    }
}
