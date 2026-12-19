package org.schoolfollowup.roster.domain;

import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeParseException;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranReference;
import org.schoolfollowup.roster.infra.EnrollmentRepository;
import org.schoolfollowup.roster.infra.StudentRepository;
import org.schoolfollowup.tenancy.domain.Institution;
import org.schoolfollowup.tenancy.infra.InstitutionRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Students and their class enrollments. Every method is scoped by the caller's institution id.
 *
 * <p>A change of the effective riwaya is refused once the student has Quran entries (their ranges are numbered in
 * that riwaya). A target range is validated against the effective riwaya when it is written, and the institution
 * refuses a default-riwaya change while a student using the default has a target, so stored targets stay in range.
 */
@Service
public class StudentService {

    static final int MAX_TEXT = 200;
    private static final String INVALID_TARGET = "Invalid target range";

    /** Raw input; enum-like fields and dates arrive as text so bad values are 400s, never 500s. */
    public record Draft(String firstName, String lastName, String gender, String birthDate, String riwaya,
                        String direction, String trackingUnit, Integer targetFromIdx, Integer targetToIdx) {}

    public record StudentView(Student student, Riwaya effectiveRiwaya, UUID classId) {}

    private final StudentRepository students;
    private final EnrollmentRepository enrollments;
    private final ClassService classService;
    private final InstitutionRepository institutions;
    private final QuranReference quran;
    private final Clock clock;

    public StudentService(StudentRepository students, EnrollmentRepository enrollments, ClassService classService,
                          InstitutionRepository institutions, QuranReference quran, Clock clock) {
        this.students = students;
        this.enrollments = enrollments;
        this.classService = classService;
        this.institutions = institutions;
        this.quran = quran;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public List<StudentView> list(UUID iid, UUID classId, boolean active) {
        Institution inst = institution(iid);
        List<Student> found;
        if (classId != null) {
            classService.get(iid, classId); // 404 when unknown or foreign
            found = students.findInClass(iid, active, classId);
        } else {
            found = students.findByInstitutionIdAndActiveOrderByLastNameAscFirstNameAscIdAsc(iid, active);
        }
        Map<UUID, UUID> open = new HashMap<>();
        if (!found.isEmpty()) {
            enrollments.findByStudentIdInAndEndDateIsNull(found.stream().map(Student::getId).toList())
                .forEach(e -> open.put(e.getStudentId(), e.getClassId()));
        }
        return found.stream().map(s -> view(s, inst, open.get(s.getId()))).toList();
    }

    @Transactional(readOnly = true)
    public StudentView get(UUID iid, UUID studentId) {
        Student s = find(iid, studentId);
        return view(s, institution(iid), openClassId(studentId));
    }

    @Transactional
    public StudentView create(UUID iid, Draft draft, String classIdText) {
        Institution inst = institution(iid);
        UUID classId = parseClassId(classIdText);
        Parsed p = parse(draft, inst, iid);
        if (classId != null) {
            classService.requireActiveClass(iid, classId); // locks the class row
        }
        Student s = new Student(iid, clock.instant());
        p.applyTo(s);
        students.save(s);
        if (classId != null) {
            enrollments.save(new Enrollment(s.getId(), classId, today(inst)));
        }
        return view(s, inst, classId);
    }

    @Transactional
    public StudentView update(UUID iid, UUID studentId, Draft draft) {
        Institution inst = institution(iid);
        Student s = students.findForUpdate(studentId, iid).orElseThrow(StudentService::notFound);
        Parsed p = parse(draft, inst, iid);
        Riwaya before = view(s, inst, null).effectiveRiwaya();
        if (before != effective(p.riwaya(), inst) && students.hasQuranEntries(studentId)) {
            throw new BadRequestException("Riwaya cannot change after Quran entries are recorded");
        }
        p.applyTo(s);
        return view(s, inst, openClassId(studentId));
    }

    @Transactional
    public void deactivate(UUID iid, UUID studentId) {
        Institution inst = institution(iid);
        Student s = students.findForUpdate(studentId, iid).orElseThrow(StudentService::notFound);
        if (!s.isActive()) {
            return;
        }
        s.deactivate();
        enrollments.findByStudentIdAndEndDateIsNull(studentId).ifPresent(e -> {
            LocalDate today = today(inst);
            e.close(today.isBefore(e.getStartDate()) ? e.getStartDate() : today);
        });
    }

    @Transactional
    public StudentView moveClass(UUID iid, UUID studentId, String classIdText, String dateText) {
        Institution inst = institution(iid);
        UUID classId = parseClassId(classIdText);
        if (classId == null) {
            throw new BadRequestException("classId is required");
        }
        LocalDate date = dateText == null || dateText.isBlank() ? today(inst) : parseDate(dateText, "date");
        if (date.isAfter(today(inst))) {
            throw new BadRequestException("date must not be in the future");
        }
        Student s = students.findForUpdate(studentId, iid).orElseThrow(StudentService::notFound);
        if (!s.isActive()) {
            throw new BadRequestException("Student is inactive");
        }
        classService.requireActiveClass(iid, classId); // 404 if foreign, 400 if archived, locks the class row
        Enrollment open = enrollments.findByStudentIdAndEndDateIsNull(studentId).orElse(null);
        if (open != null) {
            if (open.getClassId().equals(classId)) {
                throw new BadRequestException("Student is already in this class");
            }
            if (date.isBefore(open.getStartDate())) {
                throw new BadRequestException("date is before the current enrollment start");
            }
            open.close(date);
            enrollments.saveAndFlush(open); // the partial unique index allows only one open row
        }
        enrollments.save(new Enrollment(studentId, classId, date));
        return view(s, inst, classId);
    }

    @Transactional(readOnly = true)
    public List<Enrollment> history(UUID iid, UUID studentId) {
        find(iid, studentId);
        return enrollments.history(studentId);
    }

    /** Both bounds or neither; {@code 1 <= from <= to <= ayahCount}. */
    static void validateTarget(Integer from, Integer to, int ayahCount) {
        if (from == null && to == null) {
            return;
        }
        if (from == null || to == null || from < 1 || from > to || to > ayahCount) {
            throw new BadRequestException(INVALID_TARGET);
        }
    }

    private record Parsed(String firstName, String lastName, Gender gender, LocalDate birthDate, Riwaya riwaya,
                          Direction direction, TrackingUnit trackingUnit, Integer from, Integer to) {
        void applyTo(Student s) {
            s.apply(firstName, lastName, gender, birthDate, riwaya == null ? null : riwaya.name(), direction,
                trackingUnit, from, to);
        }
    }

    private Parsed parse(Draft d, Institution inst, UUID iid) {
        String first = cleanName(d.firstName(), "firstName");
        String last = cleanName(d.lastName(), "lastName");
        Gender gender = parseEnum(Gender.class, d.gender(), "gender", true, null);
        Direction direction = parseEnum(Direction.class, d.direction(), "direction", false, Direction.BACKWARD);
        TrackingUnit unit = parseEnum(TrackingUnit.class, d.trackingUnit(), "trackingUnit", false, TrackingUnit.SMALL);
        Riwaya riwaya = null;
        if (d.riwaya() != null && !d.riwaya().isBlank()) {
            riwaya = Riwaya.parse(d.riwaya()).orElseThrow(() -> new BadRequestException("riwaya is not a known riwaya"));
        }
        LocalDate birth = null;
        if (d.birthDate() != null && !d.birthDate().isBlank()) {
            birth = parseDate(d.birthDate(), "birthDate");
            if (birth.isAfter(today(inst))) {
                throw new BadRequestException("birthDate must not be in the future");
            }
        }
        validateTarget(d.targetFromIdx(), d.targetToIdx(), quran.structure(effective(riwaya, inst)).ayahCount());
        return new Parsed(first, last, gender, birth, riwaya, direction, unit, d.targetFromIdx(), d.targetToIdx());
    }

    private StudentView view(Student s, Institution inst, UUID classId) {
        Riwaya stored = s.getRiwaya() == null ? null : Riwaya.parse(s.getRiwaya()).orElse(null);
        return new StudentView(s, effective(stored, inst), classId);
    }

    private static Riwaya effective(Riwaya studentRiwaya, Institution inst) {
        return studentRiwaya != null ? studentRiwaya : Riwaya.parse(inst.getDefaultRiwaya()).orElse(Riwaya.WARSH);
    }

    private UUID openClassId(UUID studentId) {
        return enrollments.findByStudentIdAndEndDateIsNull(studentId).map(Enrollment::getClassId).orElse(null);
    }

    private Student find(UUID iid, UUID studentId) {
        return students.findByIdAndInstitutionId(studentId, iid).orElseThrow(StudentService::notFound);
    }

    private Institution institution(UUID iid) {
        return institutions.findById(iid).orElseThrow(() -> new NotFoundException("Institution not found"));
    }

    private LocalDate today(Institution inst) {
        return LocalDate.now(clock.withZone(ZoneId.of(inst.getTimezone())));
    }

    private static NotFoundException notFound() {
        return new NotFoundException("Student not found");
    }

    private static UUID parseClassId(String text) {
        if (text == null || text.isBlank()) {
            return null;
        }
        try {
            return UUID.fromString(text.trim());
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("classId is not a valid id");
        }
    }

    private static LocalDate parseDate(String text, String field) {
        try {
            return LocalDate.parse(text.trim());
        } catch (DateTimeParseException e) {
            throw new BadRequestException(field + " must be an ISO date (yyyy-MM-dd)");
        }
    }

    private static String cleanName(String value, String field) {
        String clean = value == null ? "" : value.trim();
        if (clean.isEmpty()) {
            throw new BadRequestException(field + " is required");
        }
        if (clean.length() > MAX_TEXT) {
            throw new BadRequestException(field + " must be at most " + MAX_TEXT + " characters");
        }
        return clean;
    }

    private static <E extends Enum<E>> E parseEnum(Class<E> type, String value, String field, boolean required,
                                                   E fallback) {
        if (value == null || value.isBlank()) {
            if (required) {
                throw new BadRequestException(field + " is required");
            }
            return fallback;
        }
        try {
            return Enum.valueOf(type, value.trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException e) {
            throw new BadRequestException(field + " is not a valid value");
        }
    }
}
