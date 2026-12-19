package org.schoolfollowup.sessions.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.sessions.api.SessionsDtos.RatingLevelRequest;
import org.schoolfollowup.sessions.api.SessionsDtos.RatingLevelResponse;
import org.schoolfollowup.sessions.domain.RatingScaleService;
import org.schoolfollowup.sessions.domain.RatingScaleService.Draft;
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

@Tag(name = "ratingScale")
@RestController
@RequestMapping("/api/v1/institutions/{iid}/rating-scale")
public class RatingScaleController {

    private final RatingScaleService service;
    private final TenantAccess access;

    public RatingScaleController(RatingScaleService service, TenantAccess access) {
        this.service = service;
        this.access = access;
    }

    @Operation(operationId = "listRatingLevels")
    @GetMapping
    public List<RatingLevelResponse> list(@PathVariable UUID iid, @RequestParam(defaultValue = "false") boolean archived) {
        access.member(iid);
        return service.list(iid, archived).stream().map(RatingLevelResponse::from).toList();
    }

    @Operation(operationId = "createRatingLevel")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public RatingLevelResponse create(@PathVariable UUID iid, @RequestBody RatingLevelRequest body) {
        access.admin(iid);
        return RatingLevelResponse.from(service.create(iid, draft(body)));
    }

    @Operation(operationId = "updateRatingLevel")
    @PutMapping("/{id}")
    public RatingLevelResponse update(@PathVariable UUID iid, @PathVariable UUID id, @RequestBody RatingLevelRequest body) {
        access.admin(iid);
        return RatingLevelResponse.from(service.update(iid, id, draft(body)));
    }

    @Operation(operationId = "archiveRatingLevel")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void archive(@PathVariable UUID iid, @PathVariable UUID id) {
        access.admin(iid);
        service.archive(iid, id);
    }

    private static Draft draft(RatingLevelRequest b) {
        return new Draft(b.rank(), b.labelAr(), b.countsAsMemorized(), b.flagsRevision(), b.color());
    }
}
