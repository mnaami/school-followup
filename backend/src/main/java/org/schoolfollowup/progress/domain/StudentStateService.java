package org.schoolfollowup.progress.domain;

import jakarta.persistence.EntityManager;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.schoolfollowup.common.domain.UuidV7;
import org.schoolfollowup.progress.infra.SegmentRepository;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranReference;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.roster.infra.StudentRepository;
import org.schoolfollowup.sessions.domain.QuranEntry;
import org.schoolfollowup.sessions.domain.RatingLevel;
import org.schoolfollowup.sessions.infra.QuranEntryRepository;
import org.schoolfollowup.sessions.infra.RatingLevelRepository;
import org.schoolfollowup.tenancy.domain.Institution;
import org.schoolfollowup.tenancy.infra.InstitutionRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

/**
 * Keeps {@code student_quran_segment} equal to a replay of each student's entries. Runs inside the writer's
 * transaction, after the writer's entries are flushed, so the segments always match the committed entries.
 */
@Service
public class StudentStateService {

    private final StudentRepository students;
    private final InstitutionRepository institutions;
    private final QuranEntryRepository entries;
    private final RatingLevelRepository levels;
    private final SegmentRepository segments;
    private final QuranReference quran;
    private final EntityManager em;

    public StudentStateService(StudentRepository students, InstitutionRepository institutions,
                               QuranEntryRepository entries, RatingLevelRepository levels, SegmentRepository segments,
                               QuranReference quran, EntityManager em) {
        this.students = students;
        this.institutions = institutions;
        this.entries = entries;
        this.levels = levels;
        this.segments = segments;
        this.quran = quran;
        this.em = em;
    }

    /**
     * Locks the institution's students among {@code studentIds} ({@code FOR UPDATE}, ascending id). Writers that
     * insert entries call this before inserting, so two writers sharing students queue up instead of deadlocking.
     */
    @Transactional(propagation = Propagation.MANDATORY)
    public List<Student> lockStudents(UUID iid, Collection<UUID> studentIds) {
        Set<UUID> ids = new LinkedHashSet<>(studentIds);
        ids.remove(null);
        return ids.isEmpty() ? List.of() : students.lockAll(iid, ids);
    }

    /** Re-derives the segments of the institution's students among {@code studentIds} from all their entries. */
    @Transactional(propagation = Propagation.MANDATORY)
    public void rebuild(UUID iid, Collection<UUID> studentIds) {
        List<Student> locked = lockStudents(iid, studentIds);
        if (locked.isEmpty()) {
            return;
        }
        Institution inst = institutions.findById(iid).orElseThrow();
        Riwaya fallback = Riwaya.parse(inst.getDefaultRiwaya()).orElse(Riwaya.WARSH);
        List<UUID> ids = locked.stream().map(Student::getId).toList();

        em.flush();
        Map<UUID, List<QuranEntry>> byStudent = entries.findByStudentIdIn(ids).stream()
            .collect(Collectors.groupingBy(QuranEntry::getStudentId));
        Set<UUID> levelIds = byStudent.values().stream().flatMap(List::stream)
            .map(QuranEntry::getRatingLevelId).filter(Objects::nonNull).collect(Collectors.toSet());
        Map<UUID, RatingLevel> levelById = levelIds.isEmpty() ? new HashMap<>()
            : levels.findByInstitutionIdAndIdIn(iid, levelIds).stream().collect(Collectors.toMap(RatingLevel::getId, Function.identity()));

        segments.deleteForStudents(ids);
        for (Student s : locked) {
            Riwaya riwaya = s.getRiwaya() == null ? fallback : Riwaya.parse(s.getRiwaya()).orElse(fallback);
            List<EntryEvent> events = new ArrayList<>();
            for (QuranEntry e : byStudent.getOrDefault(s.getId(), List.of())) {
                if (riwaya.name().equals(e.getRiwaya())) {
                    events.add(event(e, levelById));
                }
            }
            for (SegmentState st : StateBuilder.build(quran.structure(riwaya), events)) {
                em.persist(new StudentQuranSegment(UuidV7.next(), s.getId(), riwaya.name(), st.fromIdx(), st.toIdx(),
                    st.memorizedOn(), st.lastRevisedOn(), st.lastRatingLevelId(), st.lastFlagsRevision(),
                    st.lastEntryId()));
            }
        }
        em.flush();
    }

    private static EntryEvent event(QuranEntry e, Map<UUID, RatingLevel> levelById) {
        if (e.getKind() == EntryKind.BASELINE) {
            return new EntryEvent(e.getId(), e.getKind(), e.getFromIdx(), e.getToIdx(), e.getEntryDate(),
                e.getRecordedAt(), null, true, false);
        }
        RatingLevel level = levelById.get(e.getRatingLevelId());
        if (level == null) {
            throw new IllegalStateException("Entry " + e.getId() + " references a missing rating level");
        }
        return new EntryEvent(e.getId(), e.getKind(), e.getFromIdx(), e.getToIdx(), e.getEntryDate(),
            e.getRecordedAt(), level.getId(), level.isCountsAsMemorized(), level.isFlagsRevision());
    }
}
