package org.schoolfollowup.progress.domain;

import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.progress.infra.SegmentRepository;
import org.schoolfollowup.common.i18n.RequestLanguage;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranReference;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.roster.infra.StudentRepository;
import org.schoolfollowup.sessions.domain.QuranEntry;
import org.schoolfollowup.sessions.domain.RatingLevel;
import org.schoolfollowup.sessions.infra.QuranEntryRepository;
import org.schoolfollowup.sessions.infra.RatingLevelRepository;
import org.schoolfollowup.sessions.infra.SessionStudentRepository;
import org.schoolfollowup.tenancy.domain.Institution;
import org.schoolfollowup.tenancy.infra.InstitutionRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Reads progress and history from the stored segments and entries; never replays history on read. */
@Service
public class ProgressService {

    private static final Logger log = LoggerFactory.getLogger(ProgressService.class);

    static final int HISTORY_CAP = 500;
    private static final LocalDate MIN_DATE = LocalDate.of(1900, 1, 1);
    private static final LocalDate MAX_DATE = LocalDate.of(9999, 12, 31);

    private final StudentRepository students;
    private final InstitutionRepository institutions;
    private final SegmentRepository segments;
    private final QuranEntryRepository entries;
    private final RatingLevelRepository levels;
    private final SessionStudentRepository sessionStudents;
    private final QuranReference quran;
    private final Clock clock;

    public ProgressService(StudentRepository students, InstitutionRepository institutions, SegmentRepository segments,
                           QuranEntryRepository entries, RatingLevelRepository levels,
                           SessionStudentRepository sessionStudents, QuranReference quran, Clock clock) {
        this.students = students;
        this.institutions = institutions;
        this.segments = segments;
        this.entries = entries;
        this.levels = levels;
        this.sessionStudents = sessionStudents;
        this.quran = quran;
        this.clock = clock;
    }

    /** A student's history entry with its level label resolved. */
    public record HistoryEntry(QuranEntry entry, String ratingLabel) {}

    public record History(List<HistoryEntry> entries, List<AttendanceRow> attendance) {}

    public Institution institution(UUID iid) {
        return institutions.findById(iid).orElseThrow(() -> new NotFoundException("Institution not found"));
    }

    public Student student(UUID iid, UUID sid) {
        return students.findByIdAndInstitutionId(sid, iid).orElseThrow(() -> new NotFoundException("Student not found"));
    }

    public Riwaya effectiveRiwaya(Institution inst, Student s) {
        return EffectiveRiwaya.of(inst, s);
    }

    /** The label of {@code range} in the student's tracking unit and effective riwaya, in the request's language. */
    public String label(Institution inst, Student s, AyahRange range) {
        return RangeFormatter.format(quran.structure(effectiveRiwaya(inst, s)), s.getTrackingUnit(), range,
            RequestLanguage.current());
    }

    /** Progress of every student; one query each for segments, NEW entries and levels, whatever the count. */
    @Transactional(readOnly = true)
    public Map<UUID, Progress> forStudents(Institution inst, List<Student> roster) {
        Map<UUID, Progress> result = new HashMap<>();
        if (roster.isEmpty()) {
            return result;
        }
        List<UUID> ids = roster.stream().map(Student::getId).toList();
        Map<UUID, List<StudentQuranSegment>> segsByStudent = segments.findByStudentIdIn(ids).stream()
            .collect(Collectors.groupingBy(StudentQuranSegment::getStudentId));
        Map<UUID, List<QuranEntry>> newByStudent = entries.findNewNewestFirst(ids).stream()
            .collect(Collectors.groupingBy(QuranEntry::getStudentId));
        Map<UUID, RatingLevel> levelById = levelsOf(inst.getId(),
            newByStudent.values().stream().flatMap(List::stream).map(QuranEntry::getRatingLevelId).toList());
        LocalDate today = LocalDate.now(clock.withZone(ZoneId.of(inst.getTimezone())));

        for (Student s : roster) {
            Riwaya riwaya = effectiveRiwaya(inst, s);
            List<SegmentState> segs = new ArrayList<>();
            for (StudentQuranSegment g : segsByStudent.getOrDefault(s.getId(), List.of())) {
                if (!riwaya.name().equals(g.getRiwaya())) {
                    continue;
                }
                segs.add(new SegmentState(g.getFromIdx(), g.getToIdx(), g.getMemorizedOn(), g.getLastRevisedOn(),
                    g.getLastRatingLevelId(), g.isLastFlagsRevision(), g.getLastEntryId()));
            }
            List<EntryEvent> events = new ArrayList<>();
            for (QuranEntry e : newByStudent.getOrDefault(s.getId(), List.of())) {
                if (!riwaya.name().equals(e.getRiwaya())) {
                    continue;
                }
                RatingLevel level = levelById.get(e.getRatingLevelId());
                events.add(new EntryEvent(e.getId(), e.getKind(), e.getFromIdx(), e.getToIdx(), e.getEntryDate(),
                    e.getRecordedAt(), e.getRatingLevelId(), level != null && level.isCountsAsMemorized(),
                    level != null && level.isFlagsRevision()));
            }
            QuranStructure q = quran.structure(riwaya);
            result.put(s.getId(), ProgressCalculator.compute(q, segs, events, s.getDirection(),
                s.getTrackingUnit(), target(s, q), today, inst.getRevisionIntervalDays()));
        }
        return result;
    }

    /**
     * The student's target, or null when unset or outside {@code 1..ayahCount} of the effective riwaya. Writes keep
     * targets in range; this only stops one stray row from failing a whole class read.
     */
    private static AyahRange target(Student s, QuranStructure q) {
        Integer from = s.getTargetFromIdx();
        Integer to = s.getTargetToIdx();
        if (from == null || to == null) {
            return null;
        }
        if (from < 1 || from > to || to > q.ayahCount()) {
            log.warn("Ignoring target {}..{} of student {}: outside 1..{} of {}", from, to, s.getId(), q.ayahCount(),
                q.riwaya());
            return null;
        }
        return new AyahRange(from, to);
    }

    @Transactional(readOnly = true)
    public History history(UUID iid, Student s, String from, String to) {
        LocalDate f = parse(from, "from", MIN_DATE);
        LocalDate t = parse(to, "to", MAX_DATE);
        List<QuranEntry> rows = entries.history(iid, s.getId(), f, t, PageRequest.of(0, HISTORY_CAP));
        Map<UUID, RatingLevel> levelById = levelsOf(iid, rows.stream().map(QuranEntry::getRatingLevelId).toList());
        List<HistoryEntry> out = rows.stream().map(e -> {
            RatingLevel l = levelById.get(e.getRatingLevelId());
            return new HistoryEntry(e, l == null ? null : l.label(RequestLanguage.current()));
        }).toList();
        return new History(out, sessionStudents.attendanceOf(iid, s.getId(), f, t, PageRequest.of(0, HISTORY_CAP)));
    }

    private Map<UUID, RatingLevel> levelsOf(UUID iid, Collection<UUID> ids) {
        Set<UUID> wanted = new HashSet<>(ids);
        wanted.remove(null);
        if (wanted.isEmpty()) {
            return Map.of();
        }
        return levels.findByInstitutionIdAndIdIn(iid, wanted).stream()
            .collect(Collectors.toMap(RatingLevel::getId, Function.identity()));
    }

    private static LocalDate parse(String value, String name, LocalDate fallback) {
        if (value == null || value.isBlank()) {
            return fallback;
        }
        try {
            return LocalDate.parse(value.trim());
        } catch (DateTimeParseException e) {
            throw new BadRequestException("Invalid " + name + " date");
        }
    }
}
