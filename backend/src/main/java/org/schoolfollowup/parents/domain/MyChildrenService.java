package org.schoolfollowup.parents.domain;

import java.util.ArrayList;
import java.util.Collection;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.common.i18n.RequestLanguage;
import org.schoolfollowup.progress.domain.Progress;
import org.schoolfollowup.progress.domain.ProgressService;
import org.schoolfollowup.roster.domain.ClassGroup;
import org.schoolfollowup.roster.domain.Enrollment;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.roster.infra.ClassGroupRepository;
import org.schoolfollowup.roster.infra.EnrollmentRepository;
import org.schoolfollowup.roster.infra.StudentRepository;
import org.schoolfollowup.sessions.domain.Subject;
import org.schoolfollowup.sessions.infra.SubjectRepository;
import org.schoolfollowup.tenancy.domain.Institution;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * What a parent reads about their linked children. Everything starts from the caller's {@code parent_student}
 * links; an unlinked, unknown or inactive student is 404.
 */
@Service
public class MyChildrenService {

    private static final String STUDENT_NOT_FOUND = "Student not found";

    /** One linked, active student with what the parent's home shows. */
    public record ChildOverview(Student student, Institution institution, @Nullable String className, Relation relation,
                                Progress progress) {}

    /** A linked, active student, resolved through the link. */
    public record Child(Student student, Institution institution) {}

    private final ParentLinkService links;
    private final ProgressService progress;
    private final StudentRepository students;
    private final EnrollmentRepository enrollments;
    private final ClassGroupRepository classes;
    private final SubjectRepository subjects;

    public MyChildrenService(ParentLinkService links, ProgressService progress, StudentRepository students,
                             EnrollmentRepository enrollments, ClassGroupRepository classes,
                             SubjectRepository subjects) {
        this.links = links;
        this.progress = progress;
        this.students = students;
        this.enrollments = enrollments;
        this.classes = classes;
        this.subjects = subjects;
    }

    /** The caller's active linked students, ordered by first name, with one progress read per institution. */
    @Transactional(readOnly = true)
    public List<ChildOverview> overview(UUID parentUserId) {
        Map<UUID, List<ParentLink>> byInstitution = links.linksOf(parentUserId).stream()
            .collect(Collectors.groupingBy(ParentLink::getInstitutionId));
        List<ChildOverview> out = new ArrayList<>();
        byInstitution.forEach((iid, instLinks) -> {
            Map<UUID, Relation> relationOf = instLinks.stream()
                .collect(Collectors.toMap(ParentLink::getStudentId, ParentLink::getRelation));
            List<Student> active = students.findByInstitutionIdAndIdIn(iid, relationOf.keySet()).stream()
                .filter(Student::isActive).toList();
            if (active.isEmpty()) {
                return;
            }
            Institution inst = progress.institution(iid);
            Map<UUID, Progress> progressOf = progress.forStudents(inst, active);
            Map<UUID, String> classNameOf = classNames(active.stream().map(Student::getId).toList());
            for (Student s : active) {
                out.add(new ChildOverview(s, inst, classNameOf.get(s.getId()), relationOf.get(s.getId()),
                    progressOf.get(s.getId())));
            }
        });
        out.sort(Comparator.comparing((ChildOverview c) -> c.student().getFirstName())
            .thenComparing(c -> c.student().getLastName())
            .thenComparing(c -> c.student().getId()));
        return out;
    }

    /** The linked, active student; the institution comes from the link, never from the request. */
    @Transactional(readOnly = true)
    public Child child(UUID parentUserId, UUID studentId) {
        UUID iid = links.requireLinked(parentUserId, studentId).getInstitutionId();
        Student s = students.findByIdAndInstitutionId(studentId, iid)
            .filter(Student::isActive)
            .orElseThrow(() -> new NotFoundException(STUDENT_NOT_FOUND));
        return new Child(s, progress.institution(iid));
    }

    /** Names of the subjects in the request's language, by ID. */
    @Transactional(readOnly = true)
    public Map<UUID, String> subjectNames(Collection<UUID> subjectIds) {
        return subjects.findAllById(subjectIds).stream()
            .collect(Collectors.toMap(Subject::getId, s -> s.name(RequestLanguage.current())));
    }

    /** The name of each student's current class (open enrolment); students without one are absent. */
    private Map<UUID, String> classNames(List<UUID> studentIds) {
        List<Enrollment> open = enrollments.findByStudentIdInAndEndDateIsNull(studentIds);
        Map<UUID, String> nameOfClass = classes.findAllById(open.stream().map(Enrollment::getClassId).toList())
            .stream().collect(Collectors.toMap(ClassGroup::getId, ClassGroup::getName));
        return open.stream().filter(e -> nameOfClass.containsKey(e.getClassId()))
            .collect(Collectors.toMap(Enrollment::getStudentId, e -> nameOfClass.get(e.getClassId()),
                (a, b) -> a));
    }
}
