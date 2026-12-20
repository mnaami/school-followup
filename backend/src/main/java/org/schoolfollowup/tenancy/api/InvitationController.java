package org.schoolfollowup.tenancy.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.auth.api.CurrentUser;
import org.schoolfollowup.tenancy.api.TenancyDtos.AcceptInvitationResult;
import org.schoolfollowup.tenancy.api.TenancyDtos.InvitationPreview;
import org.schoolfollowup.tenancy.api.TenancyDtos.InvitationResponse;
import org.schoolfollowup.tenancy.api.TenancyDtos.InviteRequest;
import org.schoolfollowup.tenancy.domain.InvitationService;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "invitations")
@RestController
public class InvitationController {

    private final InvitationService service;
    private final TenantAccess access;
    private final CurrentUser currentUser;

    public InvitationController(InvitationService service, TenantAccess access, CurrentUser currentUser) {
        this.service = service;
        this.access = access;
        this.currentUser = currentUser;
    }

    @Operation(operationId = "createInvitation")
    @PostMapping("/api/v1/institutions/{iid}/invitations")
    @ResponseStatus(HttpStatus.CREATED)
    public InvitationResponse invite(@PathVariable UUID iid, @RequestBody InviteRequest body) {
        var caller = access.admin(iid);
        return InvitationResponse.from(service.invite(iid, caller.userId(), body.email(), body.role()));
    }

    @Operation(operationId = "listInvitations")
    @GetMapping("/api/v1/institutions/{iid}/invitations")
    public List<InvitationResponse> pending(@PathVariable UUID iid) {
        access.admin(iid);
        return service.pending(iid).stream().map(InvitationResponse::from).toList();
    }

    @Operation(operationId = "revokeInvitation")
    @DeleteMapping("/api/v1/institutions/{iid}/invitations/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void revoke(@PathVariable UUID iid, @PathVariable UUID id) {
        access.admin(iid);
        service.revoke(iid, id);
    }

    @Operation(operationId = "previewInvitation")
    @GetMapping("/api/v1/invitations/{token}")
    public InvitationPreview preview(@PathVariable String token) {
        return InvitationPreview.from(service.preview(token));
    }

    @Operation(operationId = "acceptInvitation")
    @PostMapping("/api/v1/invitations/{token}/accept")
    public AcceptInvitationResult accept(@PathVariable String token) {
        return AcceptInvitationResult.from(service.accept(token, currentUser.id()));
    }
}
