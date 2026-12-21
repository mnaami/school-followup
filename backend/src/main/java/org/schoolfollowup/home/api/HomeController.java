package org.schoolfollowup.home.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.UUID;
import org.schoolfollowup.auth.api.CurrentUser;
import org.schoolfollowup.home.api.HomeDtos.AdminHome;
import org.schoolfollowup.home.api.HomeDtos.ChildCardDto;
import org.schoolfollowup.home.api.HomeDtos.FollowUpDto;
import org.schoolfollowup.home.api.HomeDtos.HomeClassDto;
import org.schoolfollowup.home.api.HomeDtos.HomeResponse;
import org.schoolfollowup.home.api.HomeDtos.LastNewDto;
import org.schoolfollowup.home.api.HomeDtos.ParentHomeResponse;
import org.schoolfollowup.home.api.HomeDtos.StaleClassDto;
import org.schoolfollowup.home.api.HomeDtos.TeacherHome;
import org.schoolfollowup.home.domain.ParentHome;
import org.schoolfollowup.home.domain.ParentHomeService;
import org.schoolfollowup.home.domain.StaffHome;
import org.schoolfollowup.home.domain.StaffHome.AdminPart;
import org.schoolfollowup.home.domain.StaffHome.TeacherPart;
import org.schoolfollowup.home.domain.StaffHomeService;
import org.schoolfollowup.notifications.api.NotificationDtos.NotificationDto;
import org.schoolfollowup.progress.api.ProgressDtos;
import org.schoolfollowup.progress.domain.AttendanceTally;
import org.schoolfollowup.schedule.api.ScheduleDtos.OccurrenceDto;
import org.schoolfollowup.tenancy.domain.TenantAccess;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "home")
@RestController
public class HomeController {

    private final StaffHomeService service;
    private final ParentHomeService parentService;
    private final TenantAccess access;
    private final CurrentUser currentUser;

    public HomeController(StaffHomeService service, ParentHomeService parentService, TenantAccess access,
                          CurrentUser currentUser) {
        this.service = service;
        this.parentService = parentService;
        this.access = access;
        this.currentUser = currentUser;
    }

    @Operation(operationId = "getInstitutionHome")
    @GetMapping("/api/v1/institutions/{iid}/home")
    public HomeResponse home(@PathVariable UUID iid) {
        StaffHome h = service.home(access.member(iid));
        return new HomeResponse(h.institution().getId(), h.institution().getName(), h.today(),
            h.teacher() == null ? null : teacher(h.teacher()), h.admin() == null ? null : admin(h.admin()),
            Math.toIntExact(h.unreadNotifications()));
    }

    /** Signed-in only: the children come from the caller's parent links, never from a membership. */
    @Operation(operationId = "getMyHome")
    @GetMapping("/api/v1/me/home")
    public ParentHomeResponse myHome() {
        ParentHome h = parentService.home(currentUser.id());
        return new ParentHomeResponse(h.children().stream().map(HomeController::card).toList(),
            h.notifications().items().stream().map(NotificationDto::from).toList(),
            Math.toIntExact(h.notifications().unreadCount()));
    }

    private static ChildCardDto card(ParentHome.ChildLine l) {
        var c = l.overview();
        var s = c.student();
        return new ChildCardDto(s.getId(), s.getFirstName(), s.getLastName(), c.institution().getId(),
            c.institution().getName(), c.className(), l.riwaya(), oneDecimal(c.progress().percent() * l.hizbTotal()),
            l.hizbTotal(), ProgressDtos.round(c.progress().percent()), l.lastSessionDate(),
            l.lastNew() == null ? null : new LastNewDto(l.lastNew().date(), l.lastNew().label()),
            rate(l.attendance30d()), l.nextClass() == null ? null : OccurrenceDto.from(l.nextClass()));
    }

    private static TeacherHome teacher(TeacherPart t) {
        return new TeacherHome(t.classes().size(), Math.toIntExact(t.recordedTodayCount()),
            t.expectedTodayCount(), rate(t.week()),
            rate(t.previousWeek()), oneDecimal(t.newHizbThisMonth()), t.followUp().size(),
            t.classes().stream().map(c -> new HomeClassDto(c.classId(), c.name(), Math.toIntExact(c.studentCount()),
                c.recordedToday(), c.lastSessionDate(),
                c.today().stream().map(OccurrenceDto::from).toList(),
                c.next() == null ? null : OccurrenceDto.from(c.next()))).toList(),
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
