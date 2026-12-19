package org.schoolfollowup.roster.domain;

import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.ConflictException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.roster.infra.ClassGroupRepository;
import org.schoolfollowup.roster.infra.ClassGroupRepository.OpenCount;
import org.schoolfollowup.tenancy.domain.MembershipStatus;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ClassService {

    static final int MAX_TEXT = 200;
    private static final String DUPLICATE = "A class with this name already exists";

    public record ClassView(ClassGroup group, long studentCount) {}

    private final ClassGroupRepository classes;
    private final MembershipRepository memberships;

    public ClassService(ClassGroupRepository classes, MembershipRepository memberships) {
        this.classes = classes;
        this.memberships = memberships;
    }

    @Transactional(readOnly = true)
    public List<ClassView> list(UUID iid, boolean archived) {
        List<ClassGroup> groups = classes.findByInstitutionIdAndArchivedOrderByNameAsc(iid, archived);
        Map<UUID, Long> counts = new HashMap<>();
        if (!groups.isEmpty()) {
            for (OpenCount c : classes.openEnrollmentCounts(groups.stream().map(ClassGroup::getId).toList())) {
                counts.put(c.getClassId(), c.getTotal());
            }
        }
        return groups.stream().map(g -> new ClassView(g, counts.getOrDefault(g.getId(), 0L))).toList();
    }

    @Transactional(readOnly = true)
    public ClassView get(UUID iid, UUID classId) {
        ClassGroup group = find(iid, classId);
        return new ClassView(group, classes.openEnrollmentCount(classId));
    }

    @Transactional
    public ClassView create(UUID iid, String name, String subjectHint) {
        String clean = cleanName(name);
        String hint = cleanHint(subjectHint);
        if (classes.activeNameTaken(iid, lower(clean), null)) {
            throw new ConflictException(DUPLICATE);
        }
        return new ClassView(saveChecked(new ClassGroup(iid, clean, hint)), 0);
    }

    @Transactional
    public ClassView update(UUID iid, UUID classId, String name, String subjectHint) {
        ClassGroup group = find(iid, classId);
        String clean = cleanName(name);
        String hint = cleanHint(subjectHint);
        if (!group.isArchived() && classes.activeNameTaken(iid, lower(clean), classId)) {
            throw new ConflictException(DUPLICATE);
        }
        group.rename(clean, hint);
        saveChecked(group);
        return new ClassView(group, classes.openEnrollmentCount(classId));
    }

    @Transactional
    public void archive(UUID iid, UUID classId) {
        ClassGroup group = findForUpdate(iid, classId);
        if (group.isArchived()) {
            return;
        }
        if (classes.openEnrollmentCount(classId) > 0) {
            throw new BadRequestException("Class still has students");
        }
        group.archive();
    }

    @Transactional
    public ClassView setTeachers(UUID iid, UUID classId, List<UUID> userIds) {
        ClassGroup group = find(iid, classId);
        if (group.isArchived()) {
            throw new BadRequestException("Class is archived");
        }
        if (userIds == null) {
            throw new BadRequestException("userIds is required");
        }
        Set<UUID> unique = new LinkedHashSet<>();
        for (UUID id : userIds) {
            if (id == null) {
                throw new BadRequestException("userIds must not contain null");
            }
            unique.add(id);
        }
        for (UUID userId : unique) {
            boolean teacher = memberships
                .findByInstitutionIdAndUserIdAndStatus(iid, userId, MembershipStatus.ACTIVE)
                .map(m -> m.getRoles().contains(Role.TEACHER))
                .orElse(false);
            if (!teacher) {
                throw new BadRequestException("User is not a teacher of this institution");
            }
        }
        group.setTeachers(unique);
        classes.save(group);
        return new ClassView(group, classes.openEnrollmentCount(classId));
    }

    /**
     * The class if it belongs to the institution and is not archived (404 / 400 otherwise).
     * Locks the class row until the caller's transaction ends, so enrolling cannot interleave with archiving.
     */
    @Transactional
    public ClassGroup requireActiveClass(UUID iid, UUID classId) {
        ClassGroup group = findForUpdate(iid, classId);
        if (group.isArchived()) {
            throw new BadRequestException("Class is archived");
        }
        return group;
    }

    private ClassGroup find(UUID iid, UUID classId) {
        return classes.findByIdAndInstitutionId(classId, iid).orElseThrow(() -> new NotFoundException("Class not found"));
    }

    private ClassGroup findForUpdate(UUID iid, UUID classId) {
        return classes.findForUpdate(classId, iid).orElseThrow(() -> new NotFoundException("Class not found"));
    }

    private ClassGroup saveChecked(ClassGroup group) {
        try {
            return classes.saveAndFlush(group);
        } catch (DataIntegrityViolationException e) {
            throw new ConflictException(DUPLICATE);
        }
    }

    private static String cleanName(String name) {
        String clean = name == null ? "" : name.trim();
        if (clean.isEmpty()) {
            throw new BadRequestException("name is required");
        }
        if (clean.length() > MAX_TEXT) {
            throw new BadRequestException("name must be at most " + MAX_TEXT + " characters");
        }
        return clean;
    }

    private static String cleanHint(String hint) {
        if (hint == null) {
            return null;
        }
        String clean = hint.trim();
        if (clean.length() > MAX_TEXT) {
            throw new BadRequestException("subjectHint must be at most " + MAX_TEXT + " characters");
        }
        return clean.isEmpty() ? null : clean;
    }

    private static String lower(String s) {
        return s.toLowerCase(Locale.ROOT);
    }
}
