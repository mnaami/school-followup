package org.schoolfollowup.sessions.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.sessions.domain.BaselineService;
import org.schoolfollowup.sessions.domain.BaselineService.Range;
import org.schoolfollowup.tenancy.domain.Caller;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.jspecify.annotations.Nullable;

@Tag(name = "students")
@RestController
@RequestMapping("/api/v1/institutions/{iid}/students/{sid}/baseline")
public class BaselineController {

    public record BaselineRequest(@Nullable String date, List<Range> ranges) {}

    public record BaselineResponse(UUID studentId, LocalDate date, List<Range> ranges) {}

    private final BaselineService service;
    private final TenantAccess access;

    public BaselineController(BaselineService service, TenantAccess access) {
        this.service = service;
        this.access = access;
    }

    /**
     * Replaces the student's whole baseline; an empty list clears it. ADMIN, or a teacher of the student's current
     * class (checked in the service).
     */
    @Operation(operationId = "replaceBaseline")
    @PostMapping
    public BaselineResponse replace(@PathVariable UUID iid, @PathVariable UUID sid, @RequestBody BaselineRequest body) {
        Caller caller = access.teacher(iid);
        var result = service.replace(caller, sid, body.date(), body.ranges());
        return new BaselineResponse(result.studentId(), result.date(), result.ranges());
    }
}
