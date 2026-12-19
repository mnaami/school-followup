package org.schoolfollowup.tenancy.api;

import java.util.EnumSet;
import java.util.List;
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

@RestController
@RequestMapping("/api/v1/institutions/{iid}/members")
public class MemberController {

    private final InstitutionService service;
    private final TenantAccess access;

    public MemberController(InstitutionService service, TenantAccess access) {
        this.service = service;
        this.access = access;
    }

    @GetMapping
    public List<MemberResponse> list(@PathVariable UUID iid) {
        access.member(iid);
        return service.members(iid).stream().map(MemberResponse::from).toList();
    }

    @PutMapping("/{membershipId}")
    public MemberResponse update(@PathVariable UUID iid, @PathVariable UUID membershipId,
                                 @RequestBody MemberUpdateRequest body) {
        access.admin(iid);
        Set<Role> roles = EnumSet.noneOf(Role.class);
        MembershipStatus status;
        try {
            if (body.roles() != null) {
                body.roles().forEach(r -> roles.add(Role.valueOf(r.trim().toUpperCase())));
            }
            status = MembershipStatus.valueOf(body.status() == null ? "" : body.status().trim().toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("roles must be ADMIN or TEACHER and status ACTIVE or DISABLED");
        }
        return MemberResponse.from(service.updateMember(iid, membershipId, roles, status));
    }
}
