package org.schoolfollowup.progress.api;

import java.util.List;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.progress.api.ProgressDtos.AttendanceDto;
import org.schoolfollowup.progress.api.ProgressDtos.EntryDto;
import org.schoolfollowup.progress.api.ProgressDtos.HistoryResponse;
import org.schoolfollowup.progress.api.ProgressDtos.HizbDto;
import org.schoolfollowup.progress.api.ProgressDtos.LabeledRange;
import org.schoolfollowup.progress.api.ProgressDtos.ProgressResponse;
import org.schoolfollowup.progress.api.ProgressDtos.RangeDto;
import org.schoolfollowup.progress.api.ProgressDtos.RevisionDto;
import org.schoolfollowup.progress.domain.AttendanceRow;
import org.schoolfollowup.progress.domain.Progress;
import org.schoolfollowup.progress.domain.ProgressService;
import org.schoolfollowup.progress.domain.ProgressService.HistoryEntry;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.sessions.domain.QuranEntry;
import org.schoolfollowup.tenancy.domain.Institution;
import org.springframework.stereotype.Component;

/**
 * Builds the progress and history DTOs of one student, for the staff and the parent controllers alike: callers
 * have already checked access and loaded the student from the right institution.
 */
@Component
public class ProgressMapper {

    private final ProgressService service;

    public ProgressMapper(ProgressService service) {
        this.service = service;
    }

    public ProgressResponse progress(Institution inst, Student s) {
        return progress(inst, s, service.forStudents(inst, List.of(s)).get(s.getId()));
    }

    public ProgressResponse progress(Institution inst, Student s, Progress p) {
        return new ProgressResponse(s.getId(), service.effectiveRiwaya(inst, s), s.getDirection(),
            s.getTrackingUnit(), ProgressDtos.round(p.percent()),
            p.targetPercent() == null ? null : ProgressDtos.round(p.targetPercent()),
            labeled(inst, s, p.reached()), labeled(inst, s, p.nextNew()),
            p.needsRevision().stream().map(r -> new RevisionDto(r.range().from(), r.range().to(),
                service.label(inst, s, r.range()), r.since(), r.weak())).toList(),
            p.hizbs().stream().map(h -> new HizbDto(h.number(), h.memorizedFraction(), h.needsRevision())).toList(),
            p.memorized().ranges().stream().map(r -> new RangeDto(r.from(), r.to())).toList());
    }

    public HistoryResponse history(Institution inst, Student s, ProgressService.History h) {
        return new HistoryResponse(h.entries().stream().map(he -> entry(inst, s, he)).toList(),
            h.attendance().stream().map(ProgressMapper::attendance).toList());
    }

    public EntryDto entry(Institution inst, Student s, HistoryEntry he) {
        QuranEntry e = he.entry();
        return new EntryDto(e.getId(), e.getKind(), e.getFromIdx(), e.getToIdx(),
            service.label(inst, s, new AyahRange(e.getFromIdx(), e.getToIdx())), e.getEntryDate(),
            e.getRatingLevelId(), he.ratingLabel(), e.getMistakesNote(), e.getPrivateNote(), e.getSessionId());
    }

    public static AttendanceDto attendance(AttendanceRow a) {
        return new AttendanceDto(a.sessionId(), a.date(), a.classId(), a.subjectId(), a.attendance(), a.teacherNote(),
            a.privateNote());
    }

    public @Nullable LabeledRange labeled(Institution inst, Student s, @Nullable AyahRange r) {
        return r == null ? null : new LabeledRange(r.from(), r.to(), service.label(inst, s, r));
    }

    /** The percent as the progress DTOs round it (4 dp). */
    public static double percent(double value) {
        return ProgressDtos.round(value).doubleValue();
    }
}
