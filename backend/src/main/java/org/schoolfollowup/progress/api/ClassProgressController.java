package org.schoolfollowup.progress.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.progress.api.ProgressDtos.LabeledRange;
import org.schoolfollowup.progress.domain.ClassProgressService;
import org.schoolfollowup.progress.domain.ClassProgressService.OverviewRow;
import org.schoolfollowup.progress.domain.ClassProgressService.Suggestion;
import org.schoolfollowup.progress.domain.ClassProgressService.Template;
import org.schoolfollowup.progress.domain.ClassProgressService.TemplateRow;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "classes")
@RestController
@RequestMapping("/api/v1/institutions/{iid}/classes/{cid}")
public class ClassProgressController {

    private final ClassProgressService service;
    private final TenantAccess access;

    public ClassProgressController(ClassProgressService service, TenantAccess access) {
        this.service = service;
        this.access = access;
    }

    @Operation(operationId = "getSessionTemplate")
    @GetMapping("/session-template")
    public ClassProgressDtos.TemplateResponse template(@PathVariable UUID iid, @PathVariable UUID cid,
                                                       @RequestParam UUID subject,
                                                       @RequestParam(required = false) String date) {
        var caller = access.member(iid);
        Template t = service.template(caller, cid, subject, parseDate(date));
        return new ClassProgressDtos.TemplateResponse(t.classId(), t.subjectId(), t.date(), t.existingSessionIds(),
            t.students().stream().map(ClassProgressController::row).toList());
    }

    @Operation(operationId = "getClassOverview")
    @GetMapping("/overview")
    public List<ClassProgressDtos.OverviewEntry> overview(@PathVariable UUID iid, @PathVariable UUID cid) {
        access.member(iid);
        return service.overview(iid, cid).stream().map(ClassProgressController::entry).toList();
    }

    private static ClassProgressDtos.TemplateStudent row(TemplateRow r) {
        return new ClassProgressDtos.TemplateStudent(r.student().getId(), r.student().getFirstName(),
            r.student().getLastName(), r.riwaya(), labeled(r.suggestedNew()), labeled(r.suggestedRevision()));
    }

    private static ClassProgressDtos.OverviewEntry entry(OverviewRow r) {
        var lr = r.lastResult();
        return new ClassProgressDtos.OverviewEntry(r.student().getId(), r.student().getFirstName(),
            r.student().getLastName(), r.riwaya(), ProgressDtos.round(r.progress().percent()),
            r.reachedLabel() == null ? null : new ClassProgressDtos.Reached(r.reachedLabel()),
            lr == null ? null : new ClassProgressDtos.LastResultDto(lr.date(), lr.ratingLabel(), lr.kind()),
            r.attendanceStreak(), r.absentStreak(), r.progress().needsRevision().size(),
            r.presentLast30(), r.absentLast30(), r.followUp());
    }

    private static LabeledRange labeled(Suggestion s) {
        return s == null ? null : new LabeledRange(s.range().from(), s.range().to(), s.label());
    }

    private static LocalDate parseDate(String date) {
        if (date == null || date.isBlank()) {
            return null;
        }
        try {
            return LocalDate.parse(date.trim());
        } catch (java.time.format.DateTimeParseException e) {
            throw new BadRequestException("Invalid date");
        }
    }
}
