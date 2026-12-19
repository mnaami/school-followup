package org.schoolfollowup.sessions.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.sessions.api.SessionDtos.SessionResponse;
import org.schoolfollowup.sessions.api.SessionDtos.SessionSummaryResponse;
import org.schoolfollowup.sessions.domain.SessionCommand;
import org.schoolfollowup.sessions.domain.SessionService;
import org.schoolfollowup.tenancy.domain.Caller;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "sessions")
@RestController
@RequestMapping("/api/v1/institutions/{iid}/sessions")
public class SessionController {

    private final SessionService service;
    private final TenantAccess access;

    public SessionController(SessionService service, TenantAccess access) {
        this.service = service;
        this.access = access;
    }

    @Operation(operationId = "listSessions")
    @GetMapping
    public List<SessionSummaryResponse> list(@PathVariable UUID iid, @RequestParam(required = false) UUID classId,
                                             @RequestParam(required = false) String from,
                                             @RequestParam(required = false) String to) {
        access.member(iid);
        return service.list(iid, classId, from, to).stream().map(SessionSummaryResponse::from).toList();
    }

    @Operation(operationId = "getSession")
    @GetMapping("/{id}")
    public SessionResponse get(@PathVariable UUID iid, @PathVariable UUID id) {
        access.member(iid);
        return SessionResponse.from(service.get(iid, id));
    }

    /** Idempotent upsert; who may record is decided per class by {@link SessionService#requireCanRecord}. */
    @Operation(operationId = "putSession")
    @PutMapping("/{id}")
    public SessionResponse put(@PathVariable UUID iid, @PathVariable UUID id, @RequestBody SessionCommand body) {
        Caller caller = access.member(iid);
        return SessionResponse.from(service.save(caller, id, body));
    }

    @Operation(operationId = "deleteSession")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID iid, @PathVariable UUID id) {
        Caller caller = access.member(iid);
        service.delete(caller, id);
    }
}
