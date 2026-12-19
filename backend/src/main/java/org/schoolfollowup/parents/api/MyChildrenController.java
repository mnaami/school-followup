package org.schoolfollowup.parents.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.schoolfollowup.auth.api.CurrentUser;
import org.schoolfollowup.parents.api.MyChildrenDtos.ChildSummaryDto;
import org.schoolfollowup.parents.api.MyChildrenDtos.ParentAttendanceDto;
import org.schoolfollowup.parents.api.MyChildrenDtos.ParentEntryDto;
import org.schoolfollowup.parents.api.MyChildrenDtos.ParentHistoryResponse;
import org.schoolfollowup.parents.domain.MyChildrenService;
import org.schoolfollowup.parents.domain.MyChildrenService.Child;
import org.schoolfollowup.progress.api.ProgressDtos.ProgressResponse;
import org.schoolfollowup.progress.api.ProgressMapper;
import org.schoolfollowup.progress.domain.AttendanceRow;
import org.schoolfollowup.progress.domain.ProgressService;
import org.schoolfollowup.roster.domain.Student;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * The parent read API. Needs only a signed-in user: every child endpoint resolves the student through the caller's
 * {@code parent_student} link (unlinked, unknown or inactive → 404), never through a membership.
 */
@Tag(name = "children")
@RestController
@RequestMapping("/api/v1/me/children")
public class MyChildrenController {

    private final MyChildrenService children;
    private final ProgressService progress;
    private final ProgressMapper mapper;
    private final CurrentUser currentUser;

    public MyChildrenController(MyChildrenService children, ProgressService progress, ProgressMapper mapper,
                                CurrentUser currentUser) {
        this.children = children;
        this.progress = progress;
        this.mapper = mapper;
        this.currentUser = currentUser;
    }

    @Operation(operationId = "listMyChildren")
    @GetMapping
    public List<ChildSummaryDto> list() {
        return children.overview(currentUser.id()).stream().map(c -> {
            Student s = c.student();
            return new ChildSummaryDto(s.getId(), s.getFirstName(), s.getLastName(), c.institution().getId(),
                c.institution().getName(), c.className(), progress.effectiveRiwaya(c.institution(), s),
                ProgressMapper.percent(c.progress().percent()),
                mapper.labeled(c.institution(), s, c.progress().reached()), c.relation());
        }).toList();
    }

    @Operation(operationId = "getChildProgress")
    @GetMapping("/{sid}/progress")
    public ProgressResponse progress(@PathVariable UUID sid) {
        Child c = children.child(currentUser.id(), sid);
        return mapper.progress(c.institution(), c.student());
    }

    @Operation(operationId = "getChildHistory")
    @GetMapping("/{sid}/history")
    public ParentHistoryResponse history(@PathVariable UUID sid, @RequestParam(required = false) String from,
                                         @RequestParam(required = false) String to) {
        Child c = children.child(currentUser.id(), sid);
        var h = progress.history(c.institution().getId(), c.student(), from, to);
        return new ParentHistoryResponse(h.entries().stream()
            .map(e -> ParentEntryDto.from(mapper.entry(c.institution(), c.student(), e))).toList());
    }

    @Operation(operationId = "getChildAttendance")
    @GetMapping("/{sid}/attendance")
    public List<ParentAttendanceDto> attendance(@PathVariable UUID sid, @RequestParam(required = false) String from,
                                                @RequestParam(required = false) String to) {
        Child c = children.child(currentUser.id(), sid);
        List<AttendanceRow> rows = progress.history(c.institution().getId(), c.student(), from, to).attendance();
        Map<UUID, String> subjectNames = children.subjectNames(rows.stream().map(AttendanceRow::subjectId).toList());
        return rows.stream().map(a -> new ParentAttendanceDto(a.sessionId(), a.date(), subjectNames.get(a.subjectId()),
            a.attendance(), a.teacherNote())).toList();
    }
}
