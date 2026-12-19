package org.schoolfollowup.progress.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.UUID;
import org.schoolfollowup.progress.api.ProgressDtos.HistoryResponse;
import org.schoolfollowup.progress.api.ProgressDtos.ProgressResponse;
import org.schoolfollowup.progress.domain.ProgressService;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.tenancy.domain.Institution;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "progress")
@RestController
@RequestMapping("/api/v1/institutions/{iid}/students/{sid}")
public class ProgressController {

    private final ProgressService service;
    private final ProgressMapper mapper;
    private final TenantAccess access;

    public ProgressController(ProgressService service, ProgressMapper mapper, TenantAccess access) {
        this.service = service;
        this.mapper = mapper;
        this.access = access;
    }

    @Operation(operationId = "getStudentProgress")
    @GetMapping("/progress")
    public ProgressResponse progress(@PathVariable UUID iid, @PathVariable UUID sid) {
        access.member(iid);
        Student s = service.student(iid, sid);
        return mapper.progress(service.institution(iid), s);
    }

    @Operation(operationId = "getStudentHistory")
    @GetMapping("/history")
    public HistoryResponse history(@PathVariable UUID iid, @PathVariable UUID sid,
                                   @RequestParam(required = false) String from,
                                   @RequestParam(required = false) String to) {
        access.member(iid);
        Student s = service.student(iid, sid);
        Institution inst = service.institution(iid);
        return mapper.history(inst, s, service.history(iid, s, from, to));
    }
}
