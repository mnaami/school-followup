package org.schoolfollowup.progress.domain;

import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.i18n.RequestLanguage;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.roster.domain.ClassService;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.roster.infra.StudentRepository;
import org.schoolfollowup.sessions.domain.Attendance;
import org.schoolfollowup.sessions.domain.QuranEntry;
import org.schoolfollowup.sessions.domain.RatingLevel;
import org.schoolfollowup.sessions.domain.Session;
import org.schoolfollowup.sessions.domain.SessionService;
import org.schoolfollowup.sessions.domain.SessionStudent;
import org.schoolfollowup.sessions.domain.Subject;
import org.schoolfollowup.sessions.domain.SubjectKind;
import org.schoolfollowup.sessions.domain.SubjectService;
import org.schoolfollowup.sessions.infra.QuranEntryRepository;
import org.schoolfollowup.sessions.infra.RatingLevelRepository;
import org.schoolfollowup.sessions.infra.SessionRepository;
import org.schoolfollowup.sessions.infra.SessionStudentRepository;
import org.schoolfollowup.tenancy.domain.Caller;
import org.schoolfollowup.tenancy.domain.Institution;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * The teacher's recording template and the class overview. Both load the whole roster's data with a fixed number
 * of queries, so a 40-student class costs the same number of statements as a 5-student one.
 */
@Service
public class ClassProgressService {

    /** Only the newest sessions can matter for a streak. */
    static final int STREAK_SESSIONS = 60;

    private final SessionService sessionService;
    private final SubjectService subjects;
    private final ProgressService progress;
    private final ClassService classes;
    private final StudentRepository students;
    private final SessionRepository sessions;
    private final SessionStudentRepository sessionStudents;
    private final QuranEntryRepository entries;
    private final RatingLevelRepository levels;
    private final FollowUpService followUps;
    private final Clock clock;

    public ClassProgressService(SessionService sessionService, SubjectService subjects, ProgressService progress,
                                ClassService classes, StudentRepository students, SessionRepository sessions,
                                SessionStudentRepository sessionStudents, QuranEntryRepository entries,
                                RatingLevelRepository levels, FollowUpService followUps, Clock clock) {
        this.sessionService = sessionService;
        this.subjects = subjects;
        this.progress = progress;
        this.classes = classes;
        this.students = students;
        this.sessions = sessions;
        this.sessionStudents = sessionStudents;
        this.entries = entries;
        this.levels = levels;
        this.followUps = followUps;
        this.clock = clock;
    }

    /** A suggested range with its label in the student's unit and riwaya. */
    public record Suggestion(AyahRange range, String label) {}

    public record TemplateRow(Student student, String riwaya, Suggestion suggestedNew, Suggestion suggestedRevision) {}

    public record Template(UUID classId, UUID subjectId, LocalDate date, List<UUID> existingSessionIds,
                           List<TemplateRow> students) {}

    public record LastResult(LocalDate date, String ratingLabel, EntryKind kind) {}

    public record OverviewRow(Student student, String riwaya, Progress progress, String reachedLabel,
                              LastResult lastResult, int attendanceStreak, int absentStreak,
                              int presentLast30, int absentLast30, FollowUpReason followUp) {}

    @Transactional(readOnly = true)
    public Template template(Caller caller, UUID classId, UUID subjectId, LocalDate requestedDate) {
        UUID iid = caller.institutionId();
        sessionService.requireCanRecord(caller, classId);
        if (subjectId == null) {
            throw new BadRequestException("subject is required");
        }
        Subject subject = subjects.requireSubject(iid, subjectId);
        Institution inst = progress.institution(iid);
        LocalDate today = today(inst);
        LocalDate date = requestedDate == null ? today : requestedDate;
        if (date.isAfter(today)) {
            throw new BadRequestException("The date cannot be in the future");
        }
        List<Student> roster = students.findEnrolledOn(iid, classId, date);
        List<UUID> existing = sessions
            .findByInstitutionIdAndClassIdAndSubjectIdAndDateOrderByCreatedAtAscIdAsc(iid, classId, subjectId, date)
            .stream().map(Session::getId).toList();
        boolean quran = subject.getKind() == SubjectKind.QURAN;
        Map<UUID, Progress> byStudent = quran ? progress.forStudents(inst, roster) : Map.of();
        List<TemplateRow> rows = roster.stream().map(s -> {
            String riwaya = EffectiveRiwaya.of(inst, s).name();
            Progress p = byStudent.get(s.getId());
            if (p == null) {
                return new TemplateRow(s, riwaya, null, null);
            }
            Suggestion revision = p.needsRevision().isEmpty() ? null : suggestion(inst, s, p.needsRevision().get(0).range());
            return new TemplateRow(s, riwaya, suggestion(inst, s, p.nextNew()), revision);
        }).toList();
        return new Template(classId, subjectId, date, existing, rows);
    }

    @Transactional(readOnly = true)
    public List<OverviewRow> overview(UUID iid, UUID classId) {
        classes.get(iid, classId);
        Institution inst = progress.institution(iid);
        List<Student> roster = students.findEnrolledOn(iid, classId, today(inst));
        if (roster.isEmpty()) {
            return List.of();
        }
        List<UUID> ids = roster.stream().map(Student::getId).toList();
        Map<UUID, Progress> byStudent = progress.forStudents(inst, roster);
        LocalDate today = today(inst);
        Map<UUID, AttendanceTally> tallies = new HashMap<>();
        for (var t : sessionStudents.tallyByStudentInClass(iid, classId, today.minusDays(29), today)) {
            tallies.put(t.getStudentId(), t.tally());
        }
        Map<UUID, UUID> classOf = new HashMap<>();
        ids.forEach(id -> classOf.put(id, classId));
        Map<UUID, FollowUpReason> reasons = followUps.evaluate(iid, today, classOf, byStudent);

        Map<UUID, QuranEntry> last = entries.findLastResults(ids).stream()
            .collect(Collectors.toMap(QuranEntry::getStudentId, Function.identity(), (a, b) -> a));
        Map<UUID, RatingLevel> levelById = last.values().isEmpty() ? Map.of()
            : levels.findByInstitutionIdAndIdIn(iid, last.values().stream().map(QuranEntry::getRatingLevelId).filter(Objects::nonNull).distinct().toList())
                .stream().collect(Collectors.toMap(RatingLevel::getId, Function.identity()));

        List<Session> recent = sessions.newestOfClass(iid, classId, PageRequest.of(0, STREAK_SESSIONS));
        Map<UUID, Map<UUID, Attendance>> attendance = new HashMap<>(); // session -> student -> attendance
        if (!recent.isEmpty()) {
            for (SessionStudent r : sessionStudents.findBySessionIdIn(recent.stream().map(Session::getId).toList())) {
                attendance.computeIfAbsent(r.getSessionId(), k -> new HashMap<>()).put(r.getStudentId(), r.getAttendance());
            }
        }

        return roster.stream().map(s -> {
            Progress p = byStudent.get(s.getId());
            QuranEntry e = last.get(s.getId());
            RatingLevel level = e == null ? null : levelById.get(e.getRatingLevelId());
            LastResult lr = e == null ? null
                : new LastResult(e.getEntryDate(), level == null ? null : level.label(RequestLanguage.current()), e.getKind());
            int present = 0;
            int absent = 0;
            Attendance first = null;
            for (Session session : recent) {
                Attendance a = attendance.getOrDefault(session.getId(), Map.of()).get(s.getId());
                if (a == null) {
                    break;
                }
                if (first == null) {
                    first = a;
                }
                boolean counts = switch (first) {
                    case PRESENT, LATE -> a == Attendance.PRESENT || a == Attendance.LATE;
                    case ABSENT -> a == Attendance.ABSENT;
                    case EXCUSED -> false;
                };
                if (!counts) {
                    break;
                }
                if (first == Attendance.ABSENT) {
                    absent++;
                } else {
                    present++;
                }
            }
            AttendanceTally tally = tallies.getOrDefault(s.getId(), new AttendanceTally(0, 0));
            return new OverviewRow(s, EffectiveRiwaya.of(inst, s).name(), p,
                p.reached() == null ? null : progress.label(inst, s, p.reached()), lr, present, absent,
                (int) tally.present(), (int) tally.absent(), reasons.get(s.getId()));
        }).toList();
    }

    private Suggestion suggestion(Institution inst, Student s, AyahRange range) {
        return range == null ? null : new Suggestion(range, progress.label(inst, s, range));
    }

    private LocalDate today(Institution inst) {
        return LocalDate.now(clock.withZone(ZoneId.of(inst.getTimezone())));
    }
}
