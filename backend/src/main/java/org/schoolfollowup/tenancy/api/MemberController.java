package org.schoolfollowup.tenancy.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.EnumSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.tenancy.api.TenancyDtos.MemberResponse;
import org.schoolfollowup.tenancy.api.TenancyDtos.MemberUpdateRequest;
import org.schoolfollowup.tenancy.domain.InstitutionService;
import org.schoolfollowup.tenancy.domain.MembershipStatus;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "members")
@RestController
@RequestMapping("/api/v1/institutions/{iid}/members")
public class MemberController {

    private static final String INVALID = "roles must be ADMIN or TEACHER and status ACTIVE or DISABLED";

    private final InstitutionService service;
    private final TenantAccess access;

    public MemberController(InstitutionService service, TenantAccess access) {
        this.service = service;
        this.access = access;
    }

    @Operation(operationId = "listMembers")
    @GetMapping
    public List<MemberResponse> list(@PathVariable UUID iid) {
        access.member(iid);
        return service.members(iid).stream().map(MemberResponse::from).toList();
    }

    @Operation(operationId = "updateMember")
    @PutMapping("/{membershipId}")
    public MemberResponse update(@PathVariable UUID iid, @PathVariable UUID membershipId,
                                 @RequestBody MemberUpdateRequest body) {
        access.admin(iid);
        Set<Role> roles = EnumSet.noneOf(Role.class);
        MembershipStatus status;
        try {
            if (body.roles() != null) {
                for (String r : body.roles()) {
                    if (r == null) {
                        throw new BadRequestException(INVALID);
                    }
                    roles.add(Role.valueOf(r.trim().toUpperCase(Locale.ROOT)));
                }
            }
            status = MembershipStatus.valueOf(body.status() == null ? "" : body.status().trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException e) {
            throw new BadRequestException(INVALID);
        }
        return MemberResponse.from(service.updateMember(iid, membershipId, roles, status));
    }
}
