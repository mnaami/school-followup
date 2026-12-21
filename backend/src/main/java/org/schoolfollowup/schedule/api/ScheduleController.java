package org.schoolfollowup.schedule.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.Clock;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.roster.api.ClassDtos.ClassResponse;
import org.schoolfollowup.roster.domain.ClassService;
import org.schoolfollowup.schedule.api.ScheduleDtos.ScheduleRequest;
import org.schoolfollowup.schedule.api.ScheduleDtos.ScheduledSlotDto;
import org.schoolfollowup.schedule.domain.PrayerCalendar;
import org.schoolfollowup.schedule.domain.PrayerSettingsService;
import org.schoolfollowup.schedule.domain.ScheduleService;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "schedule")
@RestController
public class ScheduleController {

    private final ScheduleService schedule;
    private final ClassService classes;
    private final TenantAccess access;
    private final PrayerSettingsService prayers;
    private final Clock clock;

    public ScheduleController(ScheduleService schedule, ClassService classes, TenantAccess access,
                              PrayerSettingsService prayers, Clock clock) {
        this.schedule = schedule;
        this.classes = classes;
        this.access = access;
        this.prayers = prayers;
        this.clock = clock;
    }

    @Operation(operationId = "setClassSchedule")
    @PutMapping("/api/v1/institutions/{iid}/classes/{cid}/schedule")
    public ClassResponse set(@PathVariable UUID iid, @PathVariable UUID cid, @RequestBody ScheduleRequest body) {
        access.admin(iid);
        if (body == null || body.slots() == null) {
            throw new BadRequestException("slots is required");
        }
        var wanted = body.slots().stream().map(s -> {
            if (s == null) {
                throw new BadRequestException("slots must not contain null");
            }
            return s.toDomain();
        }).toList();
        schedule.replace(iid, cid, wanted);
        PrayerCalendar calendar = prayers.calendar(iid);
        return ClassResponse.from(classes.get(iid, cid), ScheduledSlotDto.listOf(
            schedule.slotsOf(List.of(cid)).getOrDefault(cid, List.of()), calendar, calendar.today(clock)));
    }
}
