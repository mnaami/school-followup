package org.schoolfollowup.parents.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.UUID;
import org.schoolfollowup.parents.api.ParentLinkDtos.AddParentRequest;
import org.schoolfollowup.parents.api.ParentLinkDtos.AddParentResult;
import org.schoolfollowup.parents.api.ParentLinkDtos.StudentParentsResponse;
import org.schoolfollowup.parents.domain.ParentLinkService;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** Staff side of parent linking: any active member (admin or teacher) of the student's institution. */
@Tag(name = "parents")
@RestController
@RequestMapping("/api/v1/institutions/{iid}/students/{sid}")
public class StudentParentsController {

    private final ParentLinkService service;
    private final TenantAccess access;

    public StudentParentsController(ParentLinkService service, TenantAccess access) {
        this.service = service;
        this.access = access;
    }

    @Operation(operationId = "listStudentParents")
    @GetMapping("/parents")
    public StudentParentsResponse list(@PathVariable UUID iid, @PathVariable UUID sid) {
        access.member(iid);
        return StudentParentsResponse.from(service.list(iid, sid));
    }

    @Operation(operationId = "addStudentParent")
    @PostMapping("/parents")
    public AddParentResult add(@PathVariable UUID iid, @PathVariable UUID sid,
                               @Valid @RequestBody AddParentRequest body) {
        var caller = access.teacher(iid);
        return new AddParentResult(service.add(iid, sid, caller.userId(), body.email(), body.relation()));
    }

    @Operation(operationId = "removeStudentParent")
    @DeleteMapping("/parents/{parentUserId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void remove(@PathVariable UUID iid, @PathVariable UUID sid, @PathVariable UUID parentUserId) {
        access.teacher(iid);
        service.unlink(iid, sid, parentUserId);
    }

    @Operation(operationId = "removePendingParent")
    @DeleteMapping("/parent-invitations/{invitationId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void removePending(@PathVariable UUID iid, @PathVariable UUID sid, @PathVariable UUID invitationId) {
        access.teacher(iid);
        service.removePending(iid, sid, invitationId);
    }
}
