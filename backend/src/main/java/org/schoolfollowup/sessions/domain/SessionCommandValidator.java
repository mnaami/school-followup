package org.schoolfollowup.sessions.domain;

import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.ConflictException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.progress.domain.EntryKind;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranReference;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.roster.infra.EnrollmentRepository;
import org.schoolfollowup.roster.infra.StudentRepository;
import org.schoolfollowup.sessions.domain.SessionCommand.EntryLine;
import org.schoolfollowup.sessions.domain.SessionCommand.StudentLine;
import org.schoolfollowup.sessions.infra.QuranEntryRepository;
import org.schoolfollowup.sessions.infra.RatingLevelRepository;
import org.schoolfollowup.tenancy.domain.Institution;
import org.schoolfollowup.tenancy.infra.InstitutionRepository;
import org.springframework.stereotype.Component;

/**
 * Turns a raw {@link SessionCommand} into a {@link Checked} session, or throws before anything is written:
 * 400 for a malformed body, 404 for a foreign reference, 409 for an entry id owned by another session or student.
 * Authorisation is not checked here.
 */
@Component
public class SessionCommandValidator {

    static final int MAX_NOTE = 2000;
    static final int MAX_STUDENTS = 200;
    static final int MAX_ENTRIES = 20;

    public record Checked(UUID classId, UUID subjectId, LocalDate date, String note, List<CheckedStudent> students,
                          Map<UUID, QuranEntry> keptEntries) {
        public List<UUID> studentIds() {
            return students.stream().map(CheckedStudent::studentId).toList();
        }
    }

    public record CheckedStudent(UUID studentId, Attendance attendance, String teacherNote, String privateNote,
                                 Riwaya riwaya, List<CheckedEntry> entries) {}

    public record CheckedEntry(UUID id, EntryKind kind, int fromIdx, int toIdx, UUID ratingLevelId,
                               String mistakesNote, String privateNote) {}

    private final InstitutionRepository institutions;
    private final SubjectService subjects;
    private final StudentRepository students;
    private final EnrollmentRepository enrollments;
    private final RatingLevelRepository levels;
    private final QuranEntryRepository entries;
    private final QuranReference quran;
    private final Clock clock;

    public SessionCommandValidator(InstitutionRepository institutions, SubjectService subjects,
                                   StudentRepository students, EnrollmentRepository enrollments,
                                   RatingLevelRepository levels, QuranEntryRepository entries, QuranReference quran,
                                   Clock clock) {
        this.institutions = institutions;
        this.subjects = subjects;
        this.students = students;
        this.enrollments = enrollments;
        this.levels = levels;
        this.entries = entries;
        this.quran = quran;
        this.clock = clock;
    }

    /** {@code cmd.classId()} must already be known to exist in the institution. */
    public Checked validate(UUID iid, UUID sessionId, SessionCommand cmd) {
        Institution inst = institutions.findById(iid).orElseThrow(() -> new NotFoundException("Institution not found"));
        LocalDate date = parseDate(cmd.date());
        if (date.isAfter(LocalDate.now(clock.withZone(ZoneId.of(inst.getTimezone()))))) {
            throw new BadRequestException("date must not be in the future");
        }
        String note = note(cmd.note(), "note");
        if (cmd.subjectId() == null) {
            throw new BadRequestException("subjectId is required");
        }
        if (cmd.students() == null) {
            throw new BadRequestException("students is required");
        }
        if (cmd.students().size() > MAX_STUDENTS) {
            throw new BadRequestException("A session has at most " + MAX_STUDENTS + " students");
        }

        // Shape of every line (400), before any lookup.
        List<StudentDraft> drafts = new ArrayList<>();
        Set<UUID> studentIds = new LinkedHashSet<>();
        Set<UUID> entryIds = new HashSet<>();
        Set<UUID> levelIds = new HashSet<>();
        for (StudentLine line : cmd.students()) {
            StudentDraft d = shape(line, studentIds, entryIds);
            d.entries().forEach(e -> levelIds.add(e.ratingLevelId()));
            drafts.add(d);
        }

        boolean hasEntries = !entryIds.isEmpty();
        if (subjects.requireSubject(iid, cmd.subjectId()).getKind() != SubjectKind.QURAN && hasEntries) {
            throw new BadRequestException("Quran entries are only allowed for a Quran subject");
        }

        // References (404), then enrollment on the date (400).
        Map<UUID, Student> found = new HashMap<>();
        if (!studentIds.isEmpty()) {
            students.findByInstitutionIdAndIdIn(iid, studentIds).forEach(s -> found.put(s.getId(), s));
            if (found.size() != studentIds.size()) {
                throw new NotFoundException("Student not found");
            }
            if (new HashSet<>(enrollments.enrolledOn(cmd.classId(), studentIds, date)).size() != studentIds.size()) {
                throw new BadRequestException("Student is not enrolled in this class on that date");
            }
        }
        if (!levelIds.isEmpty() && levels.findByInstitutionIdAndIdIn(iid, levelIds).size() != levelIds.size()) {
            throw new NotFoundException("Rating level not found");
        }

        // Ranges in each student's own riwaya (400).
        Riwaya fallback = Riwaya.parse(inst.getDefaultRiwaya()).orElse(Riwaya.WARSH);
        List<CheckedStudent> checked = new ArrayList<>();
        for (StudentDraft d : drafts) {
            Student s = found.get(d.studentId());
            Riwaya riwaya = s.getRiwaya() == null ? fallback : Riwaya.parse(s.getRiwaya()).orElse(fallback);
            int ayahCount = quran.structure(riwaya).ayahCount();
            for (CheckedEntry e : d.entries()) {
                if (e.fromIdx() < 1 || e.fromIdx() > e.toIdx() || e.toIdx() > ayahCount) {
                    throw new BadRequestException("Entry range must be within 1.." + ayahCount + " with from <= to");
                }
            }
            checked.add(new CheckedStudent(d.studentId(), d.attendance(), d.teacherNote(), d.privateNote(), riwaya,
                d.entries()));
        }

        return new Checked(cmd.classId(), cmd.subjectId(), date, note, checked, keptEntries(sessionId, drafts));
    }

    private record StudentDraft(UUID studentId, Attendance attendance, String teacherNote, String privateNote,
                                List<CheckedEntry> entries) {}

    private static StudentDraft shape(StudentLine line, Set<UUID> studentIds, Set<UUID> entryIds) {
        if (line == null || line.studentId() == null) {
            throw new BadRequestException("studentId is required");
        }
        if (!studentIds.add(line.studentId())) {
            throw new BadRequestException("A student appears twice in the session");
        }
        Attendance attendance = parseAttendance(line.attendance());
        List<EntryLine> lines = line.entries() == null ? List.of() : line.entries();
        if (lines.size() > MAX_ENTRIES) {
            throw new BadRequestException("A student has at most " + MAX_ENTRIES + " entries per session");
        }
        if (!lines.isEmpty() && attendance != Attendance.PRESENT && attendance != Attendance.LATE) {
            throw new BadRequestException("Entries are only allowed for present or late students");
        }
        List<CheckedEntry> checked = new ArrayList<>();
        for (EntryLine e : lines) {
            if (e == null || e.id() == null) {
                throw new BadRequestException("Entry id is required");
            }
            if (!entryIds.add(e.id())) {
                throw new BadRequestException("An entry id appears twice in the session");
            }
            if (e.fromIdx() == null || e.toIdx() == null) {
                throw new BadRequestException("fromIdx and toIdx are required");
            }
            if (e.ratingLevelId() == null) {
                throw new BadRequestException("ratingLevelId is required");
            }
            checked.add(new CheckedEntry(e.id(), parseKind(e.kind()), e.fromIdx(), e.toIdx(), e.ratingLevelId(),
                note(e.mistakesNote(), "mistakesNote"), note(e.privateNote(), "privateNote")));
        }
        return new StudentDraft(line.studentId(), attendance, note(line.teacherNote(), "teacherNote"),
            note(line.privateNote(), "privateNote"), List.copyOf(checked));
    }

    /** Body entry ids that already exist: each must belong to this session and the same student, else 409. */
    private Map<UUID, QuranEntry> keptEntries(UUID sessionId, List<StudentDraft> drafts) {
        Map<UUID, UUID> studentOfEntry = new HashMap<>();
        drafts.forEach(d -> d.entries().forEach(e -> studentOfEntry.put(e.id(), d.studentId())));
        Map<UUID, QuranEntry> kept = new HashMap<>();
        if (studentOfEntry.isEmpty()) {
            return kept;
        }
        for (QuranEntry existing : entries.findByIdIn(studentOfEntry.keySet())) {
            if (!sessionId.equals(existing.getSessionId())
                || !existing.getStudentId().equals(studentOfEntry.get(existing.getId()))) {
                throw new ConflictException("Entry id already used");
            }
            kept.put(existing.getId(), existing);
        }
        return kept;
    }

    private static LocalDate parseDate(String text) {
        if (text == null || text.isBlank()) {
            throw new BadRequestException("date is required");
        }
        try {
            return LocalDate.parse(text.trim());
        } catch (DateTimeParseException e) {
            throw new BadRequestException("date must be an ISO date (yyyy-MM-dd)");
        }
    }

    private static Attendance parseAttendance(String text) {
        try {
            return Attendance.valueOf(text == null ? "" : text.trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("attendance must be one of PRESENT, ABSENT, LATE, EXCUSED");
        }
    }

    private static EntryKind parseKind(String text) {
        String kind = text == null ? "" : text.trim().toUpperCase(Locale.ROOT);
        if (kind.equals(EntryKind.NEW.name())) {
            return EntryKind.NEW;
        }
        if (kind.equals(EntryKind.REVISION.name())) {
            return EntryKind.REVISION;
        }
        throw new BadRequestException("kind must be NEW or REVISION");
    }

    /** Trimmed, blank as null, at most {@link #MAX_NOTE} characters. */
    private static String note(String text, String field) {
        if (text == null || text.isBlank()) {
            return null;
        }
        String clean = text.trim();
        if (clean.length() > MAX_NOTE) {
            throw new BadRequestException(field + " must be at most " + MAX_NOTE + " characters");
        }
        return clean;
    }
}
