package org.schoolfollowup.progress.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.UUID;
import org.schoolfollowup.progress.api.ProgressDtos.AttendanceDto;
import org.schoolfollowup.progress.api.ProgressDtos.EntryDto;
import org.schoolfollowup.progress.api.ProgressDtos.HistoryResponse;
import org.schoolfollowup.progress.api.ProgressDtos.HizbDto;
import org.schoolfollowup.progress.api.ProgressDtos.LabeledRange;
import org.schoolfollowup.progress.api.ProgressDtos.ProgressResponse;
import org.schoolfollowup.progress.api.ProgressDtos.RangeDto;
import org.schoolfollowup.progress.api.ProgressDtos.RevisionDto;
import org.schoolfollowup.progress.domain.Progress;
import org.schoolfollowup.progress.domain.ProgressService;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.sessions.domain.QuranEntry;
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
    private final TenantAccess access;

    public ProgressController(ProgressService service, TenantAccess access) {
        this.service = service;
        this.access = access;
    }

    @Operation(operationId = "getStudentProgress")
    @GetMapping("/progress")
    public ProgressResponse progress(@PathVariable UUID iid, @PathVariable UUID sid) {
        access.member(iid);
        Student s = service.student(iid, sid);
        Institution inst = service.institution(iid);
        Progress p = service.forStudents(inst, java.util.List.of(s)).get(s.getId());
        return new ProgressResponse(s.getId(), service.effectiveRiwaya(inst, s).name(), s.getDirection().name(),
            s.getTrackingUnit().name(), ProgressDtos.round(p.percent()),
            p.targetPercent() == null ? null : ProgressDtos.round(p.targetPercent()),
            labeled(inst, s, p.reached()), labeled(inst, s, p.nextNew()),
            p.needsRevision().stream().map(r -> new RevisionDto(r.range().from(), r.range().to(),
                service.label(inst, s, r.range()), r.since(), r.weak())).toList(),
            p.hizbs().stream().map(h -> new HizbDto(h.number(), h.memorizedFraction(), h.needsRevision())).toList(),
            p.memorized().ranges().stream().map(r -> new RangeDto(r.from(), r.to())).toList());
    }

    @Operation(operationId = "getStudentHistory")
    @GetMapping("/history")
    public HistoryResponse history(@PathVariable UUID iid, @PathVariable UUID sid,
                                   @RequestParam(required = false) String from,
                                   @RequestParam(required = false) String to) {
        access.member(iid);
        Student s = service.student(iid, sid);
        Institution inst = service.institution(iid);
        ProgressService.History h = service.history(iid, s, from, to);
        return new HistoryResponse(h.entries().stream().map(he -> {
            QuranEntry e = he.entry();
            return new EntryDto(e.getId(), e.getKind().name(), e.getFromIdx(), e.getToIdx(),
                service.label(inst, s, new AyahRange(e.getFromIdx(), e.getToIdx())), e.getEntryDate(),
                e.getRatingLevelId(), he.ratingLabel(), e.getMistakesNote(), e.getPrivateNote(), e.getSessionId());
        }).toList(), h.attendance().stream().map(a -> new AttendanceDto(a.sessionId(), a.date(), a.classId(),
            a.subjectId(), a.attendance().name(), a.teacherNote(), a.privateNote())).toList());
    }

    private LabeledRange labeled(Institution inst, Student s, AyahRange r) {
        return r == null ? null : new LabeledRange(r.from(), r.to(), service.label(inst, s, r));
    }
}
