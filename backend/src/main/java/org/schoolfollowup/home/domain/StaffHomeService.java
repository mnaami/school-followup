package org.schoolfollowup.home.domain;

import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Comparator;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.schoolfollowup.home.domain.StaffHome.AdminPart;
import org.schoolfollowup.home.domain.StaffHome.ClassLine;
import org.schoolfollowup.home.domain.StaffHome.FollowUpLine;
import org.schoolfollowup.home.domain.StaffHome.StaleClass;
import org.schoolfollowup.home.domain.StaffHome.TeacherPart;
import org.schoolfollowup.notifications.domain.NotificationService;
import org.schoolfollowup.progress.domain.AttendanceTally;
import org.schoolfollowup.progress.domain.EffectiveRiwaya;
import org.schoolfollowup.progress.domain.FollowUpReason;
import org.schoolfollowup.progress.domain.FollowUpService;
import org.schoolfollowup.progress.domain.NewHizbCounter;
import org.schoolfollowup.progress.domain.Progress;
import org.schoolfollowup.progress.domain.ProgressService;
import org.schoolfollowup.progress.domain.StudentQuranSegment;
import org.schoolfollowup.progress.infra.SegmentRepository;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranReference;
import org.schoolfollowup.roster.domain.ClassService;
import org.schoolfollowup.roster.domain.ClassService.ClassView;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.schedule.domain.Occurrences;
import org.schoolfollowup.schedule.domain.PrayerCalendar;
import org.schoolfollowup.schedule.domain.PrayerSettingsService;
import org.schoolfollowup.schedule.domain.ScheduleService;
import org.schoolfollowup.schedule.domain.Slot;
import org.schoolfollowup.roster.infra.StudentRepository;
import org.schoolfollowup.sessions.infra.QuranEntryRepository;
import org.schoolfollowup.sessions.infra.QuranEntryRepository.NewSlice;
import org.schoolfollowup.sessions.infra.SessionRepository;
import org.schoolfollowup.sessions.infra.SessionRepository.ClassDate;
import org.schoolfollowup.sessions.infra.SessionStudentRepository;
import org.schoolfollowup.tenancy.domain.Caller;
import org.schoolfollowup.tenancy.domain.Institution;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.InvitationRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * The teacher and admin home. Every window is keyed on the session or entry date in the institution's today. The
 * number of statements grows with the teacher's class count (one roster read each), never with the student count.
 */
@Service
public class StaffHomeService {

    /** Days in "the last 7 days", today included. */
    static final int WEEK = 7;

    private final ProgressService progress;
    private final FollowUpService followUps;
    private final ClassService classes;
    private final StudentRepository students;
    private final SessionRepository sessions;
    private final SessionStudentRepository sessionStudents;
    private final QuranEntryRepository entries;
    private final SegmentRepository segments;
    private final InvitationRepository invitations;
    private final NotificationService notifications;
    private final QuranReference quran;
    private final Clock clock;
    private final ScheduleService schedule;

    public StaffHomeService(ProgressService progress, FollowUpService followUps, ClassService classes,
                            StudentRepository students, SessionRepository sessions,
                            SessionStudentRepository sessionStudents, QuranEntryRepository entries,
                            SegmentRepository segments, InvitationRepository invitations,
                            NotificationService notifications, QuranReference quran, Clock clock, ScheduleService schedule) {
        this.progress = progress;
        this.followUps = followUps;
        this.classes = classes;
        this.students = students;
        this.sessions = sessions;
        this.sessionStudents = sessionStudents;
        this.entries = entries;
        this.segments = segments;
        this.invitations = invitations;
        this.notifications = notifications;
        this.quran = quran;
        this.clock = clock;
        this.schedule = schedule;
    }

    @Transactional(readOnly = true)
    public StaffHome home(Caller caller) {
        UUID iid = caller.institutionId();
        Institution inst = progress.institution(iid);
        LocalDate today = LocalDate.now(clock.withZone(ZoneId.of(inst.getTimezone())));
        boolean teacher = caller.has(Role.TEACHER);
        boolean admin = caller.has(Role.ADMIN);
        List<ClassView> active = classes.list(iid, false);
        List<ClassView> mine = teacher
            ? active.stream().filter(c -> c.teacherIds().contains(caller.userId())).toList()
            : List.of();
        Map<UUID, LocalDate> lastDates = lastSessionDates(iid, admin ? active : mine);
        return new StaffHome(inst, today,
            teacher ? teacherPart(inst, today, mine, lastDates) : null,
            admin ? adminPart(iid, today, active, lastDates) : null,
            notifications.unreadCount(caller.userId()));
    }

    private Map<UUID, LocalDate> lastSessionDates(UUID iid, List<ClassView> views) {
        Map<UUID, LocalDate> result = new HashMap<>();
        if (!views.isEmpty()) {
            for (ClassDate d : sessions.lastSessionDates(iid, ids(views))) {
                result.put(d.getClassId(), d.getDate());
            }
        }
        return result;
    }

    private TeacherPart teacherPart(Institution inst, LocalDate today, List<ClassView> mine,
                                    Map<UUID, LocalDate> lastDates) {
        PrayerCalendar calendar = PrayerSettingsService.calendar(inst);
        Map<UUID, List<Slot>> slotsOf = schedule.slotsOf(ids(mine));
        List<ClassLine> lines = mine.stream().map(c -> {
            UUID id = c.group().getId();
            LocalDate last = lastDates.get(id);
            List<Slot> slots = slotsOf.getOrDefault(id, List.of());
            return new ClassLine(id, c.group().getName(), c.studentCount(), last != null && !last.isBefore(today), last,
                Occurrences.today(slots, calendar, today), Occurrences.next(slots, calendar, today).orElse(null),
                !slots.isEmpty());
        }).sorted(Comparator.comparing((ClassLine l) -> l.today().isEmpty())
            .thenComparing(l -> l.today().isEmpty() ? LocalTime.MIN : l.today().get(0).sortStart())).toList();
        AttendanceTally none = new AttendanceTally(0, 0);
        if (mine.isEmpty()) {
            return new TeacherPart(lines, none, none, 0, List.of());
        }
        UUID iid = inst.getId();
        List<UUID> classIds = ids(mine);
        AttendanceTally week = sessionStudents.tallyForClasses(iid, classIds, today.minusDays(WEEK - 1), today);
        AttendanceTally previous = sessionStudents.tallyForClasses(iid, classIds, today.minusDays(2L * WEEK - 1),
            today.minusDays(WEEK));

        Map<UUID, UUID> classOf = new LinkedHashMap<>();
        Map<UUID, String> className = new HashMap<>();
        List<Student> roster = new ArrayList<>();
        for (ClassView c : mine) {
            className.put(c.group().getId(), c.group().getName());
            for (Student s : students.findEnrolledOn(iid, c.group().getId(), today)) {
                if (classOf.putIfAbsent(s.getId(), c.group().getId()) == null) {
                    roster.add(s);
                }
            }
        }
        if (roster.isEmpty()) {
            return new TeacherPart(lines, week, previous, 0, List.of());
        }
        Map<UUID, Progress> progressOf = progress.forStudents(inst, roster);
        double newHizb = newHizb(inst, roster, today);
        Map<UUID, FollowUpReason> reasons = followUps.evaluate(iid, today, classOf, progressOf);

        List<FollowUpLine> followUp = roster.stream()
            .filter(s -> reasons.containsKey(s.getId()))
            .map(s -> new FollowUpLine(s, classOf.get(s.getId()), className.get(classOf.get(s.getId())),
                reasons.get(s.getId())))
            .sorted(Comparator.comparing(FollowUpLine::reason)
                .thenComparing(l -> l.student().getLastName())
                .thenComparing(l -> l.student().getFirstName())
                .thenComparing(l -> l.student().getId()))
            .toList();
        return new TeacherPart(lines, week, previous, newHizb, followUp);
    }

    /** One student's segments and entries of one day: the counter only matches entries dated like the segment. */
    private record StudentDay(UUID studentId, LocalDate date) {}

    /** Σ of {@link NewHizbCounter#hizb} this month, in each student's effective riwaya only; unrounded. */
    private double newHizb(Institution inst, List<Student> roster, LocalDate today) {
        LocalDate monthStart = today.withDayOfMonth(1);
        List<UUID> ids = roster.stream().map(Student::getId).toList();
        Map<UUID, Riwaya> riwayaOf = new HashMap<>();
        roster.forEach(s -> riwayaOf.put(s.getId(), EffectiveRiwaya.of(inst, s)));

        Map<StudentDay, List<NewHizbCounter.Segment>> segs = new HashMap<>();
        for (StudentQuranSegment g : segments.findByStudentIdInAndMemorizedOnGreaterThanEqual(ids, monthStart)) {
            if (riwayaOf.get(g.getStudentId()).name().equals(g.getRiwaya())) {
                segs.computeIfAbsent(new StudentDay(g.getStudentId(), g.getMemorizedOn()), k -> new ArrayList<>())
                    .add(new NewHizbCounter.Segment(g.getFromIdx(), g.getToIdx(), g.getMemorizedOn()));
            }
        }
        if (segs.isEmpty()) {
            return 0;
        }
        Map<StudentDay, List<NewHizbCounter.NewEntry>> news = new HashMap<>();
        for (NewSlice e : entries.newMemorizedSince(ids, monthStart)) {
            if (riwayaOf.get(e.getStudentId()).name().equals(e.getRiwaya())) {
                news.computeIfAbsent(new StudentDay(e.getStudentId(), e.getEntryDate()), k -> new ArrayList<>())
                    .add(new NewHizbCounter.NewEntry(e.getFromIdx(), e.getToIdx(), e.getEntryDate()));
            }
        }
        double total = 0;
        for (var day : segs.entrySet()) {
            List<NewHizbCounter.NewEntry> dayEntries = news.get(day.getKey());
            if (dayEntries != null) {
                total += NewHizbCounter.hizb(quran.structure(riwayaOf.get(day.getKey().studentId())), day.getValue(),
                    dayEntries, monthStart, today);
            }
        }
        return total;
    }

    private AdminPart adminPart(UUID iid, LocalDate today, List<ClassView> active, Map<UUID, LocalDate> lastDates) {
        LocalDate staleOn = today.minusDays(WEEK);
        // list() is ordered by name and the sort is stable: nulls first, then oldest, then name
        List<StaleClass> stale = active.stream()
            .map(c -> new StaleClass(c.group().getId(), c.group().getName(), lastDates.get(c.group().getId())))
            .filter(c -> c.lastSessionDate() == null || !c.lastSessionDate().isAfter(staleOn))
            .sorted(Comparator.comparing(StaleClass::lastSessionDate, Comparator.nullsFirst(Comparator.naturalOrder())))
            .toList();
        // The week's sessions and attendance, like the class total, leave archived classes out.
        LocalDate weekStart = today.minusDays(WEEK - 1);
        List<UUID> classIds = ids(active);
        long weekSessions = classIds.isEmpty() ? 0
            : sessions.countByInstitutionIdAndClassIdInAndDateBetween(iid, classIds, weekStart, today);
        AttendanceTally week = classIds.isEmpty() ? new AttendanceTally(0, 0)
            : sessionStudents.tallyForClasses(iid, classIds, weekStart, today);
        return new AdminPart(
            students.countByInstitutionIdAndActive(iid, true),
            active.size(),
            weekSessions,
            week,
            stale,
            invitations.findPending(iid, clock.instant()).size());
    }

    private static List<UUID> ids(Collection<ClassView> views) {
        return views.stream().map(c -> c.group().getId()).toList();
    }
}
