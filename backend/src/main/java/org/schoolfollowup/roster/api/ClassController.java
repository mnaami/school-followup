package org.schoolfollowup.roster.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.schoolfollowup.roster.api.ClassDtos.ClassRequest;
import org.schoolfollowup.roster.api.ClassDtos.ClassResponse;
import org.schoolfollowup.roster.api.ClassDtos.TeachersRequest;
import org.schoolfollowup.roster.domain.ClassService;
import org.schoolfollowup.roster.domain.ClassService.ClassView;
import org.schoolfollowup.schedule.domain.Slot;
import org.schoolfollowup.schedule.api.ScheduleDtos.ScheduledSlotDto;
import org.schoolfollowup.schedule.domain.PrayerCalendar;
import org.schoolfollowup.schedule.domain.PrayerSettingsService;
import org.schoolfollowup.schedule.domain.ScheduleService;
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
    private final ScheduleService schedule;
    private final TenantAccess access;
    private final PrayerSettingsService prayers;
    private final Clock clock;

    public ClassController(ClassService service, ScheduleService schedule, TenantAccess access,
                           PrayerSettingsService prayers, Clock clock) {
        this.service = service;
        this.schedule = schedule;
        this.access = access;
        this.prayers = prayers;
        this.clock = clock;
    }

    private ClassResponse response(UUID iid, ClassView v) {
        return responses(iid, List.of(v)).get(0);
    }

    /** One slot read and one institution read, however many classes. */
    private List<ClassResponse> responses(UUID iid, List<ClassView> views) {
        Map<UUID, List<Slot>> byClass = schedule.slotsOf(views.stream().map(v -> v.group().getId()).toList());
        PrayerCalendar calendar = prayers.calendar(iid);
        LocalDate today = calendar.today(clock);
        return views.stream().map(v -> ClassResponse.from(v,
            ScheduledSlotDto.listOf(byClass.getOrDefault(v.group().getId(), List.of()), calendar, today))).toList();
    }

    @Operation(operationId = "listClasses")
    @GetMapping
    public List<ClassResponse> list(@PathVariable UUID iid, @RequestParam(defaultValue = "false") boolean archived) {
        access.member(iid);
        return responses(iid, service.list(iid, archived));
    }

    @Operation(operationId = "createClass")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ClassResponse create(@PathVariable UUID iid, @RequestBody ClassRequest body) {
        access.admin(iid);
        return response(iid, service.create(iid, body.name(), body.subjectHint()));
    }

    @Operation(operationId = "getClass")
    @GetMapping("/{cid}")
    public ClassResponse get(@PathVariable UUID iid, @PathVariable UUID cid) {
        access.member(iid);
        return response(iid, service.get(iid, cid));
    }

    @Operation(operationId = "updateClass")
    @PutMapping("/{cid}")
    public ClassResponse update(@PathVariable UUID iid, @PathVariable UUID cid, @RequestBody ClassRequest body) {
        access.admin(iid);
        return response(iid, service.update(iid, cid, body.name(), body.subjectHint()));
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
        return response(iid, service.setTeachers(iid, cid, body.userIds()));
    }
}
