package org.schoolfollowup.roster.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.roster.api.ClassDtos.ClassRequest;
import org.schoolfollowup.roster.api.ClassDtos.ClassResponse;
import org.schoolfollowup.roster.api.ClassDtos.TeachersRequest;
import org.schoolfollowup.roster.domain.ClassService;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "classes")
@RestController
@RequestMapping("/api/v1/institutions/{iid}/classes")
public class ClassController {

    private final ClassService service;
    private final TenantAccess access;

    public ClassController(ClassService service, TenantAccess access) {
        this.service = service;
        this.access = access;
    }

    @Operation(operationId = "listClasses")
    @GetMapping
    public List<ClassResponse> list(@PathVariable UUID iid, @RequestParam(defaultValue = "false") boolean archived) {
        access.member(iid);
        return service.list(iid, archived).stream().map(ClassResponse::from).toList();
    }

    @Operation(operationId = "createClass")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ClassResponse create(@PathVariable UUID iid, @RequestBody ClassRequest body) {
        access.admin(iid);
        return ClassResponse.from(service.create(iid, body.name(), body.subjectHint()));
    }

    @Operation(operationId = "getClass")
    @GetMapping("/{cid}")
    public ClassResponse get(@PathVariable UUID iid, @PathVariable UUID cid) {
        access.member(iid);
        return ClassResponse.from(service.get(iid, cid));
    }

    @Operation(operationId = "updateClass")
    @PutMapping("/{cid}")
    public ClassResponse update(@PathVariable UUID iid, @PathVariable UUID cid, @RequestBody ClassRequest body) {
        access.admin(iid);
        return ClassResponse.from(service.update(iid, cid, body.name(), body.subjectHint()));
    }

    @Operation(operationId = "archiveClass")
    @DeleteMapping("/{cid}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void archive(@PathVariable UUID iid, @PathVariable UUID cid) {
        access.admin(iid);
        service.archive(iid, cid);
    }

    @Operation(operationId = "setClassTeachers")
    @PutMapping("/{cid}/teachers")
    public ClassResponse setTeachers(@PathVariable UUID iid, @PathVariable UUID cid, @RequestBody TeachersRequest body) {
        access.admin(iid);
        return ClassResponse.from(service.setTeachers(iid, cid, body.userIds()));
    }
}
