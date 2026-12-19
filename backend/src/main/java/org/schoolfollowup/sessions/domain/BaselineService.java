package org.schoolfollowup.sessions.domain;

import jakarta.persistence.EntityManager;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeParseException;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.common.domain.UuidV7;
import org.schoolfollowup.progress.domain.EntryKind;
import org.schoolfollowup.progress.domain.StudentStateService;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranReference;
import org.schoolfollowup.roster.domain.Enrollment;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.roster.infra.EnrollmentRepository;
import org.schoolfollowup.roster.infra.StudentRepository;
import org.schoolfollowup.sessions.infra.QuranEntryRepository;
import org.schoolfollowup.tenancy.domain.Caller;
import org.schoolfollowup.tenancy.domain.Institution;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.InstitutionRepository;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * What a student already knew when joining: BASELINE entries (no session, no rating). A call replaces the whole set
 * and rebuilds the student's state in the same transaction. Editable by an ADMIN, or by a teacher of the student's
 * current class.
 */
@Service
public class BaselineService {

    static final int MAX_RANGES = 100;

    public record Range(Integer fromIdx, Integer toIdx) {}

    public record Result(UUID studentId, LocalDate date, List<Range> ranges) {}

    private final StudentRepository students;
    private final EnrollmentRepository enrollments;
    private final SessionService sessions;
    private final InstitutionRepository institutions;
    private final QuranEntryRepository entries;
    private final StudentStateService state;
    private final QuranReference quran;
    private final EntityManager em;
    private final Clock clock;

    public BaselineService(StudentRepository students, EnrollmentRepository enrollments, SessionService sessions,
                           InstitutionRepository institutions,
                           QuranEntryRepository entries, StudentStateService state, QuranReference quran,
                           EntityManager em, Clock clock) {
        this.students = students;
        this.enrollments = enrollments;
        this.sessions = sessions;
        this.institutions = institutions;
        this.entries = entries;
        this.state = state;
        this.quran = quran;
        this.em = em;
        this.clock = clock;
    }

    @Transactional
    public Result replace(Caller caller, UUID studentId, String dateText, List<Range> ranges) {
        UUID iid = caller.institutionId();
        // Lock order of SessionService: the institution FOR SHARE, then the student FOR UPDATE, then validation.
        institutions.lockForShare(iid).orElseThrow(() -> new NotFoundException("Institution not found"));
        Student student = students.findForUpdate(studentId, iid)
            .orElseThrow(() -> new NotFoundException("Student not found"));
        requireCanEdit(caller, studentId);
        Institution inst = institutions.findById(iid).orElseThrow(() -> new NotFoundException("Institution not found"));
        if (!student.isActive()) {
            throw new BadRequestException("Student is inactive");
        }
        if (ranges == null) {
            throw new BadRequestException("ranges is required");
        }
        if (ranges.size() > MAX_RANGES) {
            throw new BadRequestException("At most " + MAX_RANGES + " ranges are allowed");
        }
        LocalDate today = LocalDate.now(clock.withZone(ZoneId.of(inst.getTimezone())));
        LocalDate date = parseDate(dateText, today);
        Riwaya riwaya = student.getRiwaya() == null
            ? Riwaya.parse(inst.getDefaultRiwaya()).orElse(Riwaya.WARSH)
            : Riwaya.parse(student.getRiwaya()).orElse(Riwaya.WARSH);
        int ayahCount = quran.structure(riwaya).ayahCount();
        List<Range> sorted = new ArrayList<>();
        for (Range r : ranges) {
            if (r == null || r.fromIdx() == null || r.toIdx() == null || r.fromIdx() < 1 || r.fromIdx() > r.toIdx()
                || r.toIdx() > ayahCount) {
                throw new BadRequestException("Range must be within 1.." + ayahCount + " with from <= to");
            }
            sorted.add(r);
        }
        sorted.sort(Comparator.comparing(Range::fromIdx).thenComparing(Range::toIdx));

        entries.deleteBaselineFor(studentId);
        Instant now = clock.instant().truncatedTo(ChronoUnit.MICROS); // what timestamptz stores
        for (Range r : sorted) {
            em.persist(new QuranEntry(UuidV7.next(), iid, studentId, null, EntryKind.BASELINE, riwaya.name(),
                r.fromIdx(), r.toIdx(), null, date, null, null, caller.userId(), now));
        }
        em.flush();
        state.rebuild(iid, List.of(studentId));
        return new Result(studentId, date, sorted);
    }

    /**
     * ADMIN, or a teacher who may record in the student's current class ({@link SessionService#requireCanRecord}).
     * A student without an open class is the admins' alone.
     */
    private void requireCanEdit(Caller caller, UUID studentId) {
        if (caller.has(Role.ADMIN)) {
            return;
        }
        UUID classId = enrollments.findByStudentIdAndEndDateIsNull(studentId).map(Enrollment::getClassId)
            .orElseThrow(() -> new AccessDeniedException("Only an admin can edit the baseline of a student without a class"));
        sessions.requireCanRecord(caller, classId);
    }

    private static LocalDate parseDate(String text, LocalDate today) {
        if (text == null || text.isBlank()) {
            return today;
        }
        LocalDate date;
        try {
            date = LocalDate.parse(text.trim());
        } catch (DateTimeParseException e) {
            throw new BadRequestException("date must be an ISO date (yyyy-MM-dd)");
        }
        if (date.isAfter(today)) {
            throw new BadRequestException("date must not be in the future");
        }
        return date;
    }
}
