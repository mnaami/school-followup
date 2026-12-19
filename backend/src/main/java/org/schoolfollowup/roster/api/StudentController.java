package org.schoolfollowup.roster.api;

import java.util.List;
import java.util.UUID;
import org.schoolfollowup.roster.api.StudentDtos.EnrollmentResponse;
import org.schoolfollowup.roster.api.StudentDtos.MoveRequest;
import org.schoolfollowup.roster.api.StudentDtos.StudentRequest;
import org.schoolfollowup.roster.api.StudentDtos.StudentResponse;
import org.schoolfollowup.roster.domain.StudentService;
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

@RestController
@RequestMapping("/api/v1/institutions/{iid}/students")
public class StudentController {

    private final StudentService service;
    private final TenantAccess access;

    public StudentController(StudentService service, TenantAccess access) {
        this.service = service;
        this.access = access;
    }

    @GetMapping
    public List<StudentResponse> list(@PathVariable UUID iid, @RequestParam(required = false) UUID classId,
                                      @RequestParam(defaultValue = "true") boolean active) {
        access.member(iid);
        return service.list(iid, classId, active).stream().map(StudentResponse::from).toList();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public StudentResponse create(@PathVariable UUID iid, @RequestBody StudentRequest body) {
        access.teacher(iid);
        return StudentResponse.from(service.create(iid, body.draft(), body.classId()));
    }

    @GetMapping("/{sid}")
    public StudentResponse get(@PathVariable UUID iid, @PathVariable UUID sid) {
        access.member(iid);
        return StudentResponse.from(service.get(iid, sid));
    }

    @PutMapping("/{sid}")
    public StudentResponse update(@PathVariable UUID iid, @PathVariable UUID sid, @RequestBody StudentRequest body) {
        access.teacher(iid);
        return StudentResponse.from(service.update(iid, sid, body.draft()));
    }

    @DeleteMapping("/{sid}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deactivate(@PathVariable UUID iid, @PathVariable UUID sid) {
        access.teacher(iid);
        service.deactivate(iid, sid);
    }

    @PostMapping("/{sid}/move-class")
    public StudentResponse moveClass(@PathVariable UUID iid, @PathVariable UUID sid, @RequestBody MoveRequest body) {
        access.teacher(iid);
        return StudentResponse.from(service.moveClass(iid, sid, body.classId(), body.date()));
    }

    @GetMapping("/{sid}/enrollments")
    public List<EnrollmentResponse> enrollments(@PathVariable UUID iid, @PathVariable UUID sid) {
        access.member(iid);
        return service.history(iid, sid).stream().map(EnrollmentResponse::from).toList();
    }
}
