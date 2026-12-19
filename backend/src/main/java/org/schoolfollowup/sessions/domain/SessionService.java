package org.schoolfollowup.sessions.domain;

import jakarta.persistence.EntityManager;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.time.temporal.ChronoUnit;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.progress.domain.StudentStateService;
import org.schoolfollowup.roster.domain.ClassService;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.roster.infra.StudentRepository;
import org.schoolfollowup.sessions.domain.SessionCommandValidator.Checked;
import org.schoolfollowup.sessions.domain.SessionCommandValidator.CheckedEntry;
import org.schoolfollowup.sessions.domain.SessionCommandValidator.CheckedStudent;
import org.schoolfollowup.sessions.infra.QuranEntryRepository;
import org.schoolfollowup.sessions.infra.SessionRepository;
import org.schoolfollowup.sessions.infra.SessionRepository.Summary;
import org.schoolfollowup.sessions.infra.SessionStudentRepository;
import org.schoolfollowup.tenancy.domain.Caller;
import org.schoolfollowup.tenancy.domain.Role;
import org.springframework.data.domain.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Sessions are written as a whole ({@code PUT} upsert, retried by the mobile outbox) and every write rebuilds the
 * affected students' memorization state in the same transaction.
 *
 * <p>Lock order, everywhere: the session's advisory lock, then student rows by ascending id.
 */
@Service
public class SessionService {

    static final int LIST_LIMIT = 200;
    private static final Set<Attendance> ATTENDED = Set.of(Attendance.PRESENT, Attendance.LATE);
    private static final Set<Attendance> MISSED = Set.of(Attendance.ABSENT, Attendance.EXCUSED);

    public record StudentView(SessionStudent row, List<QuranEntry> entries) {}

    public record SessionView(Session session, List<StudentView> students) {}

    private final SessionRepository sessions;
    private final SessionStudentRepository roster;
    private final QuranEntryRepository entries;
    private final StudentRepository students;
    private final SessionCommandValidator validator;
    private final StudentStateService state;
    private final ClassService classService;
    private final JdbcTemplate jdbc;
    private final EntityManager em;
    private final Clock clock;

    public SessionService(SessionRepository sessions, SessionStudentRepository roster, QuranEntryRepository entries,
                          StudentRepository students, SessionCommandValidator validator, StudentStateService state,
                          ClassService classService, JdbcTemplate jdbc, EntityManager em, Clock clock) {
        this.sessions = sessions;
        this.roster = roster;
        this.entries = entries;
        this.students = students;
        this.validator = validator;
        this.state = state;
        this.classService = classService;
        this.jdbc = jdbc;
        this.em = em;
        this.clock = clock;
    }

    /**
     * ADMIN records anywhere; an ACTIVE TEACHER only in classes they are assigned to. A stale {@code class_teacher}
     * row of a user without the TEACHER role grants nothing. 404 if the class is foreign.
     */
    @Transactional(readOnly = true)
    public void requireCanRecord(Caller caller, UUID classId) {
        if (caller.has(Role.ADMIN)) {
            classService.get(caller.institutionId(), classId);
            return;
        }
        boolean assigned = classService.get(caller.institutionId(), classId).group().getTeacherIds()
            .contains(caller.userId());
        if (!caller.has(Role.TEACHER) || !assigned) {
            throw new AccessDeniedException("You do not have permission to record in this class");
        }
    }

    @Transactional
    public SessionView save(Caller caller, UUID sessionId, SessionCommand cmd) {
        UUID iid = caller.institutionId();
        lock(sessionId);
        Session existing = sessions.findById(sessionId).orElse(null);
        if (existing != null && !existing.getInstitutionId().equals(iid)) {
            throw notFound();
        }
        if (cmd.classId() == null) {
            throw new BadRequestException("classId is required");
        }
        requireCanRecord(caller, cmd.classId());
        if (existing != null && !existing.getClassId().equals(cmd.classId())) {
            requireCanRecord(caller, existing.getClassId());
        }
        Checked checked = validator.validate(iid, sessionId, cmd);

        Set<UUID> affected = new HashSet<>(checked.studentIds());
        if (existing != null) {
            affected.addAll(roster.studentIdsOf(sessionId));
            affected.addAll(entries.studentIdsOf(sessionId));
        }
        state.lockStudents(iid, affected);

        Instant now = clock.instant().truncatedTo(ChronoUnit.MICROS); // what timestamptz stores
        if (existing != null) {
            entries.deleteBySession(sessionId);
            roster.deleteBySession(sessionId);
            sessions.findById(sessionId).orElseThrow()
                .update(checked.classId(), checked.subjectId(), checked.date(), checked.note(), now);
        } else {
            em.persist(new Session(sessionId, iid, checked.classId(), checked.subjectId(), caller.userId(),
                checked.date(), checked.note(), now));
        }
        for (CheckedStudent s : checked.students()) {
            em.persist(new SessionStudent(sessionId, s.studentId(), s.attendance(), s.teacherNote(), s.privateNote()));
            for (CheckedEntry e : s.entries()) {
                QuranEntry kept = checked.keptEntries().get(e.id());
                em.persist(new QuranEntry(e.id(), iid, s.studentId(), sessionId, e.kind(), s.riwaya().name(),
                    e.fromIdx(), e.toIdx(), e.ratingLevelId(), checked.date(), e.mistakesNote(), e.privateNote(),
                    kept == null ? caller.userId() : kept.getRecordedBy(),
                    kept == null ? now : kept.getRecordedAt()));
            }
        }
        em.flush();
        state.rebuild(iid, affected);
        em.clear();
        return load(iid, sessionId);
    }

    @Transactional(readOnly = true)
    public SessionView get(UUID iid, UUID sessionId) {
        return load(iid, sessionId);
    }

    /** Newest first, at most {@value #LIST_LIMIT}; {@code from}/{@code to} are inclusive ISO dates. */
    @Transactional(readOnly = true)
    public List<Summary> list(UUID iid, UUID classId, String from, String to) {
        LocalDate fromDate = parseOptionalDate(from, "from");
        LocalDate toDate = parseOptionalDate(to, "to");
        if (classId != null) {
            classService.get(iid, classId); // 404 when unknown or foreign
        }
        return sessions.summaries(iid, classId, fromDate, toDate, ATTENDED, MISSED, PageRequest.of(0, LIST_LIMIT));
    }

    @Transactional
    public void delete(Caller caller, UUID sessionId) {
        UUID iid = caller.institutionId();
        lock(sessionId);
        Session session = sessions.findByIdAndInstitutionId(sessionId, iid).orElseThrow(SessionService::notFound);
        requireCanRecord(caller, session.getClassId());
        Set<UUID> affected = new HashSet<>(roster.studentIdsOf(sessionId));
        affected.addAll(entries.studentIdsOf(sessionId));
        state.lockStudents(iid, affected);
        entries.deleteBySession(sessionId);
        roster.deleteBySession(sessionId);
        sessions.deleteSession(sessionId);
        state.rebuild(iid, affected);
    }

    /** Serialises concurrent writes of one session id (retries from the outbox) until the transaction ends. */
    private void lock(UUID sessionId) {
        long key = sessionId.getMostSignificantBits() ^ sessionId.getLeastSignificantBits();
        jdbc.queryForObject("select 1 from pg_advisory_xact_lock(?)", Integer.class, key);
    }

    /** Students by (last name, first name); entries by (recordedAt, id). */
    private SessionView load(UUID iid, UUID sessionId) {
        Session session = sessions.findByIdAndInstitutionId(sessionId, iid).orElseThrow(SessionService::notFound);
        List<SessionStudent> rows = roster.findBySessionId(sessionId);
        Map<UUID, List<QuranEntry>> byStudent = entries.findBySessionIdOrderByRecordedAtAscIdAsc(sessionId).stream()
            .collect(Collectors.groupingBy(QuranEntry::getStudentId));
        Map<UUID, Student> names = new HashMap<>();
        if (!rows.isEmpty()) {
            students.findByInstitutionIdAndIdIn(iid, rows.stream().map(SessionStudent::getStudentId).toList())
                .forEach(s -> names.put(s.getId(), s));
        }
        Comparator<SessionStudent> order = Comparator
            .comparing((SessionStudent r) -> names.get(r.getStudentId()).getLastName())
            .thenComparing(r -> names.get(r.getStudentId()).getFirstName())
            .thenComparing(SessionStudent::getStudentId);
        List<StudentView> views = rows.stream().sorted(order)
            .map(r -> new StudentView(r, byStudent.getOrDefault(r.getStudentId(), List.of())))
            .toList();
        return new SessionView(session, views);
    }

    private static LocalDate parseOptionalDate(String text, String field) {
        if (text == null || text.isBlank()) {
            return null;
        }
        try {
            return LocalDate.parse(text.trim());
        } catch (DateTimeParseException e) {
            throw new BadRequestException(field + " must be an ISO date (yyyy-MM-dd)");
        }
    }

    private static NotFoundException notFound() {
        return new NotFoundException("Session not found");
    }
}
