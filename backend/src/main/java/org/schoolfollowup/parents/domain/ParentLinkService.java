package org.schoolfollowup.parents.domain;

import java.time.Clock;
import java.time.Instant;
import java.util.Collection;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.schoolfollowup.auth.domain.AppUser;
import org.schoolfollowup.auth.domain.AuthService;
import org.schoolfollowup.auth.domain.ChildrenCounter;
import org.schoolfollowup.auth.domain.ParentClaimable;
import org.schoolfollowup.auth.domain.TokenHasher;
import org.schoolfollowup.auth.infra.AppUserRepository;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.common.domain.EmailFormat;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.common.infra.MailBucket;
import org.schoolfollowup.common.infra.MailDispatcher;
import org.schoolfollowup.parents.infra.ParentInvitationRepository;
import org.schoolfollowup.parents.infra.ParentLinkRepository;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.roster.infra.StudentRepository;
import org.schoolfollowup.tenancy.domain.Invitation;
import org.schoolfollowup.tenancy.domain.InvitationService;
import org.schoolfollowup.tenancy.domain.ParentInvitationHandler;
import org.schoolfollowup.tenancy.infra.InstitutionRepository;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Links parents to students. A link is only ever created for a verified email; anyone else gets a PARENT
 * invitation. Callers have already passed {@code TenantAccess}; every student lookup here is scoped to the
 * institution, so a foreign student is 404.
 */
@Service
public class ParentLinkService implements ParentInvitationHandler, ChildrenCounter {

    private static final String STUDENT_NOT_FOUND = "Student not found";

    public record LinkedParent(ParentLink link, AppUser user) {}

    /** A pending PARENT invitation as seen from one of its students, with that student's relation. */
    public record PendingParent(Invitation invitation, Relation relation) {}

    public record StudentParents(List<LinkedParent> linked, List<PendingParent> pending) {}

    private final ParentLinkRepository links;
    private final ParentInvitationRepository invitations;
    private final StudentRepository students;
    private final InstitutionRepository institutions;
    private final AppUserRepository users;
    private final MailDispatcher mail;
    private final ParentEmails emails;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public ParentLinkService(ParentLinkRepository links, ParentInvitationRepository invitations,
                             StudentRepository students, InstitutionRepository institutions, AppUserRepository users,
                             MailDispatcher mail, ParentEmails emails, ApplicationEventPublisher events, Clock clock) {
        this.links = links;
        this.invitations = invitations;
        this.students = students;
        this.institutions = institutions;
        this.users = users;
        this.mail = mail;
        this.emails = emails;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public StudentParents list(UUID institutionId, UUID studentId) {
        students.findByIdAndInstitutionId(studentId, institutionId)
            .orElseThrow(() -> new NotFoundException(STUDENT_NOT_FOUND));
        List<ParentLink> studentLinks = links.findByStudentIdOrderByCreatedAtAsc(studentId);
        Map<UUID, AppUser> byId = users.findAllById(studentLinks.stream().map(ParentLink::getParentUserId).toList())
            .stream().collect(Collectors.toMap(AppUser::getId, Function.identity()));
        List<LinkedParent> linked = studentLinks.stream()
            .map(l -> new LinkedParent(l, byId.get(l.getParentUserId())))
            .toList();
        List<PendingParent> pending = invitations.findPendingForStudent(studentId, clock.instant()).stream()
            .map(i -> new PendingParent(i, Relation.valueOf(i.getStudents().get(studentId))))
            .toList();
        return new StudentParents(linked, pending);
    }

    /**
     * Links a verified account at once (re-linking only changes the relation); otherwise adds the student to the
     * pending PARENT invitation for the email, or creates one, and mails a fresh link. Staff invitations for the
     * same email are never touched.
     */
    @Transactional
    public ParentLinkStatus add(UUID institutionId, UUID studentId, UUID addedBy, String rawEmail,
                                Relation relation) {
        String email = parseEmail(rawEmail);
        Student student = students.findForUpdate(studentId, institutionId)
            .orElseThrow(() -> new NotFoundException(STUDENT_NOT_FOUND));
        if (!student.isActive()) {
            throw new BadRequestException("Student is not active");
        }
        String institutionName = institutions.findById(institutionId).orElseThrow().getName();
        Instant now = clock.instant();

        var account = users.findByEmail(email);
        AppLanguage language = account.map(AppUser::getLanguage).orElse(AppLanguage.DEFAULT);
        var verified = account.filter(AppUser::isEmailVerified);
        if (verified.isPresent()) {
            UUID parentId = verified.get().getId();
            if (upsertLink(parentId, studentId, institutionId, relation, addedBy, now)) {
                var content = emails.linked(language, institutionName, student.getFirstName());
                mail.sendAfterCommit(MailBucket.STAFF, email, content.subject(), content.body());
            }
            return ParentLinkStatus.LINKED;
        }

        String token = TokenHasher.newToken();
        Instant expiresAt = now.plus(InvitationService.VALIDITY);
        Invitation invitation = invitations.lockPendingFor(institutionId, email, now).stream().findFirst()
            .orElse(null);
        if (invitation == null) {
            invitation = Invitation.forParent(institutionId, email, TokenHasher.hash(token), expiresAt, addedBy, now);
        } else {
            invitation.renewForParent(TokenHasher.hash(token), expiresAt);
        }
        invitation.putStudent(studentId, relation.name());
        invitations.save(invitation);
        List<String> firstNames = students.findByInstitutionIdAndIdIn(institutionId, invitation.getStudentIds())
            .stream().sorted(Comparator.comparing(Student::getId)).map(Student::getFirstName).toList();
        var content = emails.invitation(language, institutionName, firstNames, token);
        mail.sendAfterCommit(MailBucket.STAFF, email, content.subject(), content.body());
        return ParentLinkStatus.INVITED;
    }

    /**
     * Creates the link, or changes the relation of an existing one; returns true when the link is new. One
     * {@code insert … on conflict do nothing}: a link inserted concurrently (a staff add racing a sign-in claim) is
     * waited for and then updated, never a duplicate-key failure.
     */
    private boolean upsertLink(UUID parentId, UUID studentId, UUID institutionId, Relation relation, UUID createdBy,
                               Instant now) {
        if (links.insertIfAbsent(parentId, studentId, institutionId, relation.name(), createdBy, now) == 1) {
            return true;
        }
        links.changeRelation(parentId, studentId, relation.name());
        return false;
    }

    /** Removes the link and publishes {@link ParentUnlinked} in the same transaction. */
    @Transactional
    public void unlink(UUID institutionId, UUID studentId, UUID parentUserId) {
        students.findForUpdate(studentId, institutionId).orElseThrow(() -> new NotFoundException(STUDENT_NOT_FOUND));
        if (links.unlink(parentUserId, studentId) != 1) {
            throw new NotFoundException("Parent not found");
        }
        events.publishEvent(new ParentUnlinked(parentUserId, studentId));
    }

    /** Takes the student off a pending PARENT invitation; revokes it when no students are left. */
    @Transactional
    public void removePending(UUID institutionId, UUID studentId, UUID invitationId) {
        students.findForUpdate(studentId, institutionId).orElseThrow(() -> new NotFoundException(STUDENT_NOT_FOUND));
        Instant now = clock.instant();
        Invitation invitation = invitations.lockPending(invitationId, institutionId, now)
            .filter(i -> i.removeStudent(studentId))
            .orElseThrow(() -> new NotFoundException("Invitation not found"));
        if (invitation.getStudentIds().isEmpty()) {
            invitation.revoke(now);
        }
        invitations.save(invitation);
    }

    /**
     * Turns every pending PARENT invitation for the verified email (there can be several, across institutions, and
     * even two in one institution after concurrent invites) into links and consumes it. Idempotent: a second claim
     * finds nothing pending. No notice is mailed; the parent was invited and just proved the address.
     */
    @Transactional
    public void claimPending(UUID userId, String verifiedEmail) {
        if (verifiedEmail == null || verifiedEmail.isBlank()) {
            return;
        }
        Instant now = clock.instant();
        for (Invitation invitation : invitations.lockPendingForEmail(AuthService.normalizeEmail(verifiedEmail), now)) {
            linkAll(invitation, userId, now);
        }
    }

    /** Runs in the transaction that verified the email, so a failed claim rolls the verification back with it. */
    @EventListener
    public void on(ParentClaimable event) {
        claimPending(event.userId(), event.email());
    }

    /** The invitation is pending, row-locked and addressed to the user (checked by {@code InvitationService}). */
    @Override
    @Transactional
    public void acceptByToken(Invitation invitation, UUID userId) {
        linkAll(invitation, userId, clock.instant());
    }

    /** Links the user to each student of the invitation with that student's relation, then consumes it. */
    private void linkAll(Invitation invitation, UUID userId, Instant now) {
        invitation.getStudents().forEach((studentId, relation) -> upsertLink(userId, studentId,
            invitation.getInstitutionId(), Relation.valueOf(relation), invitation.getCreatedBy(), now));
        invitation.markAccepted(now);
        invitations.save(invitation);
    }

    /**
     * The caller's link to the student, or 404 for an unlinked or unknown student. Parent reads take the
     * institution from this link, never from the request.
     */
    @Transactional(readOnly = true)
    public ParentLink requireLinked(UUID parentUserId, UUID studentId) {
        return links.findById(new ParentLinkId(parentUserId, studentId))
            .orElseThrow(() -> new NotFoundException(STUDENT_NOT_FOUND));
    }

    @Override
    @Transactional(readOnly = true)
    public int countChildren(UUID userId) {
        return Math.toIntExact(links.countActiveChildren(userId));
    }

    @Transactional(readOnly = true)
    public boolean isLinked(UUID parentUserId, UUID studentId) {
        return links.existsByParentUserIdAndStudentId(parentUserId, studentId);
    }

    @Transactional(readOnly = true)
    public List<ParentLink> linksOf(UUID parentUserId) {
        return links.findByParentUserIdOrderByCreatedAtAsc(parentUserId);
    }

    @Transactional(readOnly = true)
    public List<UUID> parentsOf(UUID studentId) {
        return links.findParentIds(studentId);
    }

    /** {@link #parentsOf(UUID)} for many students in one query; students without parents are absent. */
    @Transactional(readOnly = true)
    public Map<UUID, List<UUID>> parentsOf(Collection<UUID> studentIds) {
        if (studentIds.isEmpty()) {
            return Map.of();
        }
        return links.findByStudentIdInOrderByCreatedAtAsc(studentIds).stream().collect(Collectors.groupingBy(
            ParentLink::getStudentId, Collectors.mapping(ParentLink::getParentUserId, Collectors.toList())));
    }

    private static String parseEmail(String raw) {
        String email = raw == null ? "" : AuthService.normalizeEmail(raw);
        if (!EmailFormat.isValid(email)) {
            throw new BadRequestException("email is not a valid address");
        }
        return email;
    }
}
