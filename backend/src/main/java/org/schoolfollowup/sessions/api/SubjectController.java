package org.schoolfollowup.sessions.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.sessions.api.SessionsDtos.SubjectCreateRequest;
import org.schoolfollowup.sessions.api.SessionsDtos.SubjectResponse;
import org.schoolfollowup.sessions.api.SessionsDtos.SubjectUpdateRequest;
import org.schoolfollowup.sessions.domain.SubjectService;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "subjects")
@RestController
@RequestMapping("/api/v1/institutions/{iid}/subjects")
public class SubjectController {

    private final SubjectService service;
    private final TenantAccess access;

    public SubjectController(SubjectService service, TenantAccess access) {
        this.service = service;
        this.access = access;
    }

    @Operation(operationId = "listSubjects")
    @GetMapping
    public List<SubjectResponse> list(@PathVariable UUID iid) {
        access.member(iid);
        return service.list(iid).stream().map(SubjectResponse::from).toList();
    }

    @Operation(operationId = "createSubject")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public SubjectResponse create(@PathVariable UUID iid, @RequestBody SubjectCreateRequest body) {
        access.admin(iid);
        return SubjectResponse.from(service.create(iid, body.nameAr(), body.kind()));
    }

    @Operation(operationId = "updateSubject")
    @PutMapping("/{id}")
    public SubjectResponse update(@PathVariable UUID iid, @PathVariable UUID id, @RequestBody SubjectUpdateRequest body) {
        access.admin(iid);
        return SubjectResponse.from(service.rename(iid, id, body.nameAr()));
    }

    @Operation(operationId = "archiveSubject")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void archive(@PathVariable UUID iid, @PathVariable UUID id) {
        access.admin(iid);
        service.archive(iid, id);
    }
}
