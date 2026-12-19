package org.schoolfollowup.sessions.domain;

import java.util.List;
import java.util.UUID;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.ConflictException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.sessions.infra.SubjectRepository;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

@Service
public class SubjectService {

    static final int MAX_NAME = 100;
    private static final String BUILT_IN = "Built-in subjects cannot be changed";

    private final SubjectRepository subjects;
    private final TransactionTemplate tx;

    public SubjectService(SubjectRepository subjects, TransactionTemplate tx) {
        this.subjects = subjects;
        this.tx = tx;
    }

    @Transactional(readOnly = true)
    public List<Subject> list(UUID iid) {
        return subjects.findVisible(iid);
    }

    /** A built-in or the institution's own subject (archived allowed); 404 if foreign or unknown. */
    @Transactional(readOnly = true)
    public Subject requireSubject(UUID iid, UUID subjectId) {
        return subjects.findVisibleById(subjectId, iid).orElseThrow(() -> new NotFoundException("Subject not found"));
    }

    /** Not transactional itself: a code race rolls back one attempt, and the second attempt starts fresh. */
    public Subject create(UUID iid, String nameAr, String kind) {
        String name = cleanName(nameAr);
        SubjectKind parsed = parseKind(kind);
        try {
            return tx.execute(status -> insert(iid, name, parsed));
        } catch (DataIntegrityViolationException first) {
            try {
                return tx.execute(status -> insert(iid, name, parsed));
            } catch (DataIntegrityViolationException second) {
                throw new ConflictException("Could not create the subject, please retry");
            }
        }
    }

    private Subject insert(UUID iid, String name, SubjectKind kind) {
        String code = "CUSTOM_" + (subjects.countByInstitutionId(iid) + 1);
        return subjects.saveAndFlush(new Subject(iid, code, name, kind));
    }

    @Transactional
    public Subject rename(UUID iid, UUID subjectId, String nameAr) {
        Subject subject = requireSubject(iid, subjectId);
        if (subject.isBuiltIn()) {
            throw new BadRequestException(BUILT_IN);
        }
        subject.rename(cleanName(nameAr));
        return subject;
    }

    @Transactional
    public void archive(UUID iid, UUID subjectId) {
        Subject subject = requireSubject(iid, subjectId);
        if (subject.isBuiltIn()) {
            throw new BadRequestException(BUILT_IN);
        }
        subject.archive();
    }

    private static String cleanName(String nameAr) {
        String clean = nameAr == null ? "" : nameAr.trim();
        if (clean.isEmpty() || clean.length() > MAX_NAME) {
            throw new BadRequestException("nameAr must be 1 to " + MAX_NAME + " characters");
        }
        return clean;
    }

    private static SubjectKind parseKind(String kind) {
        try {
            return SubjectKind.valueOf(kind == null ? "" : kind.trim().toUpperCase(java.util.Locale.ROOT));
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("kind must be one of QURAN, GENERAL");
        }
    }
}
