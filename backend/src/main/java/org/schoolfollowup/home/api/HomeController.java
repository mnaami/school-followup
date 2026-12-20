package org.schoolfollowup.home.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.UUID;
import org.schoolfollowup.home.api.HomeDtos.AdminHome;
import org.schoolfollowup.home.api.HomeDtos.FollowUpDto;
import org.schoolfollowup.home.api.HomeDtos.HomeClassDto;
import org.schoolfollowup.home.api.HomeDtos.HomeResponse;
import org.schoolfollowup.home.api.HomeDtos.StaleClassDto;
import org.schoolfollowup.home.api.HomeDtos.TeacherHome;
import org.schoolfollowup.home.domain.StaffHome;
import org.schoolfollowup.home.domain.StaffHome.AdminPart;
import org.schoolfollowup.home.domain.StaffHome.TeacherPart;
import org.schoolfollowup.home.domain.StaffHomeService;
import org.schoolfollowup.progress.api.ProgressDtos;
import org.schoolfollowup.progress.domain.AttendanceTally;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "home")
@RestController
public class HomeController {

    private final StaffHomeService service;
    private final TenantAccess access;

    public HomeController(StaffHomeService service, TenantAccess access) {
        this.service = service;
        this.access = access;
    }

    @Operation(operationId = "getInstitutionHome")
    @GetMapping("/api/v1/institutions/{iid}/home")
    public HomeResponse home(@PathVariable UUID iid) {
        StaffHome h = service.home(access.member(iid));
        return new HomeResponse(h.institution().getId(), h.institution().getName(), h.today(),
            h.teacher() == null ? null : teacher(h.teacher()), h.admin() == null ? null : admin(h.admin()),
            Math.toIntExact(h.unreadNotifications()));
    }

    private static TeacherHome teacher(TeacherPart t) {
        return new TeacherHome(t.classes().size(), Math.toIntExact(t.recordedTodayCount()), rate(t.week()),
            rate(t.previousWeek()), oneDecimal(t.newHizbThisMonth()), t.followUp().size(),
            t.classes().stream().map(c -> new HomeClassDto(c.classId(), c.name(), Math.toIntExact(c.studentCount()),
                c.recordedToday(), c.lastSessionDate())).toList(),
            t.followUp().stream().map(f -> new FollowUpDto(f.student().getId(), f.student().getFirstName(),
                f.student().getLastName(), f.classId(), f.className(), f.reason())).toList());
    }

    private static AdminHome admin(AdminPart a) {
        return new AdminHome(Math.toIntExact(a.studentCount()), a.classCount(), Math.toIntExact(a.sessionsLast7Days()),
            rate(a.week()),
            a.staleClasses().stream().map(c -> new StaleClassDto(c.classId(), c.name(), c.lastSessionDate())).toList(),
            a.pendingInvitations());
    }

    private static BigDecimal rate(AttendanceTally tally) {
        Double r = tally.rate();
        return r == null ? null : ProgressDtos.round(r);
    }

    /** 1 dp HALF_UP, after snapping float noise like {@link ProgressDtos#round}. */
    private static BigDecimal oneDecimal(double v) {
        return BigDecimal.valueOf(Math.round(v * 1e9) / 1e9).setScale(1, RoundingMode.HALF_UP);
    }
}
