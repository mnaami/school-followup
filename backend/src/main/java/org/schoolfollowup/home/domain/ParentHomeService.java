package org.schoolfollowup.home.domain;

import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.schoolfollowup.home.domain.ParentHome.ChildLine;
import org.schoolfollowup.home.domain.ParentHome.LastNew;
import org.schoolfollowup.notifications.domain.NotificationService;
import org.schoolfollowup.parents.domain.MyChildrenService;
import org.schoolfollowup.parents.domain.MyChildrenService.ChildOverview;
import org.schoolfollowup.progress.domain.AttendanceTally;
import org.schoolfollowup.progress.domain.ProgressService;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.quran.domain.DivisionKind;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranReference;
import org.schoolfollowup.schedule.domain.Occurrence;
import org.schoolfollowup.schedule.domain.Occurrences;
import org.schoolfollowup.schedule.domain.PrayerCalendar;
import org.schoolfollowup.schedule.domain.PrayerSettingsService;
import org.schoolfollowup.schedule.domain.ScheduleService;
import org.schoolfollowup.schedule.domain.Slot;
import org.schoolfollowup.sessions.domain.QuranEntry;
import org.schoolfollowup.sessions.infra.QuranEntryRepository;
import org.schoolfollowup.sessions.infra.SessionStudentRepository;
import org.schoolfollowup.sessions.infra.SessionStudentRepository.StudentDate;
import org.schoolfollowup.sessions.infra.SessionStudentRepository.StudentTally;
import org.schoolfollowup.tenancy.domain.Institution;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * The parent home. Starts from the caller's {@code parent_student} links (through {@link MyChildrenService}); every
 * extra read runs once per institution, so the statement count grows with the institutions, not the children. Each
 * child's 30-day window ends on its own institution's today.
 */
@Service
public class ParentHomeService {

    /** Days in "the last 30 days", today included. */
    static final int WINDOW = 30;
    static final int LATEST_NOTIFICATIONS = 3;

    private final MyChildrenService children;
    private final NotificationService notifications;
    private final ProgressService progress;
    private final SessionStudentRepository sessionStudents;
    private final QuranEntryRepository entries;
    private final QuranReference quran;
    private final Clock clock;
    private final ScheduleService schedule;

    public ParentHomeService(MyChildrenService children, NotificationService notifications, ProgressService progress,
                             SessionStudentRepository sessionStudents, QuranEntryRepository entries,
                             QuranReference quran, Clock clock, ScheduleService schedule) {
        this.children = children;
        this.notifications = notifications;
        this.progress = progress;
        this.sessionStudents = sessionStudents;
        this.entries = entries;
        this.quran = quran;
        this.clock = clock;
        this.schedule = schedule;
    }

    @Transactional(readOnly = true)
    public ParentHome home(UUID parentUserId) {
        List<ChildOverview> overview = children.overview(parentUserId);
        Map<UUID, List<ChildOverview>> byInstitution = overview.stream()
            .collect(Collectors.groupingBy(c -> c.institution().getId(), LinkedHashMap::new, Collectors.toList()));
        Map<UUID, ChildLine> lineOf = new HashMap<>();
        byInstitution.forEach((iid, group) -> lineOf.putAll(lines(iid, group)));
        List<ChildLine> lines = new ArrayList<>();
        for (ChildOverview c : overview) {
            lines.add(lineOf.get(c.student().getId()));
        }
        return new ParentHome(lines, notifications.list(parentUserId, null, LATEST_NOTIFICATIONS));
    }

    private Map<UUID, ChildLine> lines(UUID iid, List<ChildOverview> group) {
        Institution inst = group.get(0).institution();
        List<UUID> ids = group.stream().map(c -> c.student().getId()).toList();
        LocalDate today = LocalDate.now(clock.withZone(ZoneId.of(inst.getTimezone())));
        Map<UUID, LocalDate> lastSession = sessionStudents.lastSessionDates(iid, ids).stream()
            .collect(Collectors.toMap(StudentDate::getStudentId, StudentDate::getDate));
        Map<UUID, AttendanceTally> tally = sessionStudents.tallyByStudent(iid, ids, today.minusDays(WINDOW - 1L), today)
            .stream().collect(Collectors.toMap(StudentTally::getStudentId, StudentTally::tally));
        Map<UUID, QuranEntry> lastNew = entries.latestNew(ids).stream()
            .collect(Collectors.toMap(QuranEntry::getStudentId, Function.identity()));

        // One slot read per institution; an archived class gives no next class.
        PrayerCalendar calendar = PrayerSettingsService.calendar(inst);
        Map<UUID, List<Slot>> slotsOf = schedule.slotsOf(group.stream()
            .filter(c -> c.classId() != null && !c.classArchived()).map(ChildOverview::classId).distinct().toList());

        Map<UUID, ChildLine> out = new HashMap<>();
        for (ChildOverview c : group) {
            UUID sid = c.student().getId();
            Riwaya riwaya = progress.effectiveRiwaya(inst, c.student());
            QuranEntry n = lastNew.get(sid);
            LastNew last = n == null ? null : new LastNew(n.getEntryDate(),
                progress.label(inst, c.student(), new AyahRange(n.getFromIdx(), n.getToIdx())));
            Occurrence next = c.classId() == null || c.classArchived() ? null
                : Occurrences.next(slotsOf.getOrDefault(c.classId(), List.of()), calendar, today).orElse(null);
            out.put(sid, new ChildLine(c, riwaya, quran.structure(riwaya).divisions(DivisionKind.HIZB).size(),
                lastSession.get(sid), last, tally.getOrDefault(sid, new AttendanceTally(0, 0)), next));
        }
        return out;
    }
}
