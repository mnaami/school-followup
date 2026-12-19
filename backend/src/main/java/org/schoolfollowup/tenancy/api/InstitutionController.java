package org.schoolfollowup.tenancy.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.auth.api.CurrentUser;
import org.schoolfollowup.tenancy.api.TenancyDtos.InstitutionRequest;
import org.schoolfollowup.tenancy.api.TenancyDtos.InstitutionResponse;
import org.schoolfollowup.tenancy.api.TenancyDtos.InstitutionSummary;
import org.schoolfollowup.tenancy.domain.InstitutionService;
import org.schoolfollowup.tenancy.domain.InstitutionService.Draft;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "institutions")
@RestController
@RequestMapping("/api/v1/institutions")
public class InstitutionController {

    private final InstitutionService service;
    private final TenantAccess access;
    private final CurrentUser currentUser;

    public InstitutionController(InstitutionService service, TenantAccess access, CurrentUser currentUser) {
        this.service = service;
        this.access = access;
        this.currentUser = currentUser;
    }

    @Operation(operationId = "createInstitution")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public InstitutionResponse create(@RequestBody InstitutionRequest body) {
        return InstitutionResponse.from(service.create(currentUser.id(), toDraft(body)));
    }

    @Operation(operationId = "listInstitutions")
    @GetMapping
    public List<InstitutionSummary> mine() {
        return service.listFor(currentUser.id()).stream()
            .map(e -> InstitutionSummary.from(e.getKey(), e.getValue()))
            .toList();
    }

    @Operation(operationId = "getInstitution")
    @GetMapping("/{iid}")
    public InstitutionResponse get(@PathVariable UUID iid) {
        access.member(iid);
        return InstitutionResponse.from(service.get(iid));
    }

    @Operation(operationId = "updateInstitution")
    @PutMapping("/{iid}")
    public InstitutionResponse update(@PathVariable UUID iid, @RequestBody InstitutionRequest body) {
        access.admin(iid);
        return InstitutionResponse.from(service.update(iid, toDraft(body)));
    }

    private static Draft toDraft(InstitutionRequest b) {
        return new Draft(b.name(), b.kind(), b.city(), b.timezone(), b.defaultRiwaya(), b.revisionIntervalDays());
    }
}
